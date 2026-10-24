//
//  RecommendationProvider.swift
//  BookFind
//
//  Created by Danna Pabayo on 18/10/2026.
//

import FirebaseAILogic
import Foundation

/**
 RECOMMENDATION PROVIDER
 Asks Gemini for recommendations for a shelf and matches each one to a real book on Google Books.
 */
struct RecommendationProvider {
    
    // 1. TYPES
    
    /**
     RECOMMENDATION ERROR
     What can go wrong, with a message the user can read.
     */
    enum RecommendationError: LocalizedError {
        
        case emptyResponse
        case unavailable
        case noMatches
        
        var errorDescription: String? {
            
            switch self {
            case .emptyResponse:
                "No recommendations came back. Please try again."
            case .unavailable:
                "Recommendations are unavailable right now. Please try again later."
            case .noMatches:
                "None of the recommended books could be found. Please try again."
            }
        }
    }
    
    // 2. CONSTANTS
    
    // Prompt
    // The fixed instructions sent before the shelf.
    private static let prompt = """
        You are a book recommendation engine. You will be given a bookshelf of books, title and author only. Do the following:
        - For each book, reduce it to the human situation it is about. Not plot, not genre.
        - Find what repeats across ALL the books, not just two or three. Discard anything that only matches a subset.
        - Name that repeat as an axis with two poles, not a topic word. "Self-deception" is a topic and is not acceptable. "What a person wants vs. what they will admit to wanting" is an axis. Write the axis as "X vs. Y", one short sentence at most.
        - Recommend 5 books that sit on the same axis but occupy positions the shelf does not already have, with a secondary match on form and register.
        - Reject any recommendation that connects to only one book on the shelf.
        - Do not recommend any book already on the shelf.
        Output: for each recommended book, the title, the author(s), its position on the axis, and one sentence naming at least two books from the shelf that it connects to.
        Write the axis, each position and each connection sentence in plain, everyday language that any reader would understand. No literary or academic terms.
        """
    
    // 3. PROPERTIES
    
    // Matches each recommended book to a real one on Google Books
    private let bookSearch = BookSearch()
    
    /**
     Generates a list of book recommendations based on a bookshelf.
     Sends the shelf to Gemini, then keeps only the books Google Books can find.
     */
    func generate(for shelf: Bookshelf) async throws -> (axis: String, recommendations: [Recommendation]) {
        
        // PROMPTING
        // Create the prompt based on the bookshelf
        let shelfPrompt = prompt(for: shelf)
        
        let recommendations: RecommendationData

        // TEMP: timer start for the Gemini call
        let geminiStart = ContinuousClock.now

        // GEMINI: any failure (e.g. rate limit reached) shows the "unavailable" message
        do {
            recommendations = try await geminiRecommendations(prompt: shelfPrompt)
        } catch {
            throw RecommendationError.unavailable
        }

        // TEMP: how long Gemini took
        print("TEMP TIME GEMINI:", ContinuousClock.now - geminiStart)

        // TEMP: raw Gemini result, before Google Books matching
        print("RECOMMENDATIONS:", recommendations)
        
        // GETTING BOOKS FROM GOOGLE BOOKS
        // Each match becomes a Book + Recommendation (not saved yet, the view saves them)
        var matched: [Recommendation] = []

        // TEMP: timer start for the Google Books matching
        let matchingStart = ContinuousClock.now

        for recommended in recommendations.recommendedBooks {
            
            // MATCH: skip books Google can't find, or that are already on the shelf
            
            let lookup: GoogleBookData?

            do {
                lookup = try await bookSearch.requestBook(named: recommended.title, author: recommended.authors.first)
            } catch {
                // TEMP: a failed request, not a missing book
                print("TEMP LOOKUP ERROR:", recommended.title, "→", error)
                lookup = nil
            }

            // TEMP: what each lookup returned
            print("TEMP MATCH:", recommended.title, "→", lookup?.title ?? "NO MATCH")
            
            guard let googleBook = lookup,
                  shelf.books.contains(where: { $0.represents(googleBook) }) == false,
                  disliked(in: shelf).contains(where: { $0.represents(googleBook) }) == false
            else { continue }
            
            matched.append(
                Recommendation(
                    book: Book(googleBookData: googleBook),
                    axisPosition: recommended.axisPosition,
                    reasonConnections: recommended.reasonConnections,
                    swipeState: .unswiped
                )
            )
        }

        // TEMP: how long all the Google Books lookups took
        print("TEMP TIME GOOGLE BOOKS:", ContinuousClock.now - matchingStart)

        // NOTHING MATCHED: nothing to hand back
        guard matched.isEmpty == false else {
            throw RecommendationError.noMatches
        }
        
        return (recommendations.axis, matched)
    }
    
    /**
     PROMPT
     Builds the full prompt: the fixed instructions, one line per book on the shelf,
     then any earlier recommendations the user liked (read before they are replaced).
     */
    private func prompt(for shelf: Bookshelf) -> String {
        
        // SHELF: one line per book on the shelf
        let shelfList = shelf.books
            .map { bookLine(for: $0) }
            .joined(separator: "\n")
        
        var fullPrompt = Self.prompt + "\n\nBookshelf:\n" + shelfList
        
        // LIKED: earlier recommendations the user liked, used as extra taste, never re-recommended
        let likedList = shelf.recommendations
            .filter { $0.swipeState == .liked }
            .map { bookLine(for: $0.book) }
            .joined(separator: "\n")
        
        if likedList.isEmpty == false {
            fullPrompt += "\n\nThe reader liked these earlier recommendations. Treat them as part of their taste, but do not recommend them again:\n" + likedList
        }
        
        // DISLIKED: last in the prompt, since Gemini can drop "do not" rules that come early in a long prompt
        let dislikedList = disliked(in: shelf)
            .map { bookLine(for: $0) }
            .joined(separator: "\n")
        
        if dislikedList.isEmpty == false {
            fullPrompt += "\n\nThe reader disliked these earlier recommendations. Do not recommend them again:\n" + dislikedList
        }
        
        return fullPrompt
    }
    
    /**
     DISLIKED
     Books from the shelf's earlier recommendations that the user disliked (read before they are replaced).
     */
    private func disliked(in shelf: Bookshelf) -> [Book] {
        shelf.recommendations
            .filter { $0.swipeState == .dislike }
            .map { $0.book }
    }
    
    /**
     BOOK LINE
     One book as a prompt line: "Title, Author". Title only if no author is known.
     */
    private func bookLine(for book: Book) -> String {
        let authors = (book.authors ?? []).joined(separator: ", ")
        return authors.isEmpty ? book.title : "\(book.title), \(authors)"
    }
    
    /**
     GEMINI RECOMMENDATIONS
     Sends the prompt to Gemini (through Firebase) and decodes its JSON reply into RecommendationData.
     */
    private func geminiRecommendations(prompt: String) async throws -> RecommendationData {
        
        
        print(ContinuousClock.now)
        
        // SCHEMA: the shape Gemini's JSON must follow.
        // Keys match RecommendationData exactly.
        let book = Schema.object(
            properties: [
                "title": .string(description: "The title of the book."),
                "authors": .array(items: .string(), description: "The author(s) of the book."),
                "axisPosition": .string(description: "One sentence saying where this book sits on the axis."),
                "reasonConnections": .string(description: "One sentence naming at least two books from the shelf that this book connects to, and what links them."),
            ]
        )
        
        let jsonSchema = Schema.object(
            properties: [
                "axis": .string(description: "What every book on the shelf has in common, written as 'X vs. Y' in plain everyday words, one short sentence at most. Never a single topic word."),
                "recommendedBooks": .array(items: book, minItems: 5, maxItems: 5),
            ]
        )
        
        // MODEL: Gemini Developer API (free tier), replying as JSON in the shape above
        let ai = FirebaseAI.firebaseAI(backend: .googleAI())
        let model = ai.generativeModel(
            modelName: "gemini-3.8-flash",
            generationConfig: GenerationConfig(
                responseMIMEType: "application/json",
                responseSchema: jsonSchema
            )
        )
        
        let response = try await model.generateContent(prompt)
        
        // DECODE: JSON text -> RecommendationData (uses its init(from:))
        guard let text = response.text else {
            throw RecommendationError.emptyResponse
        }
        
        print(ContinuousClock.now)
        
        return try JSONDecoder().decode(RecommendationData.self, from: Data(text.utf8))
    }
    
}
