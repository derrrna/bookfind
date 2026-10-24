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
    // The fixed instructions sent before the shelf. XML tags follow Google's Gemini 3 prompt template.
    private static let prompt = """
        <role>
        You are a book recommendation engine. You are precise and analytical.
        </role>

        <instructions>
        1. Read: the bookshelf is in <bookshelf>, title and author only.
        2. Reduce: for each book, reduce it to the human situation it is about. Not plot, not genre.
        3. Find the axis: find what repeats across ALL the books, not just two or three. Discard anything that only matches a subset. Name that repeat as an axis with two poles, not a topic word.
        4. Recommend: recommend 5 books that sit on the same axis but occupy positions the shelf does not already have, with a secondary match on form and register.
        </instructions>

        <constraints>
        - "Self-deception" is a topic and is not acceptable. "What a person wants vs. what they will admit to wanting" is an axis.
        - Write the axis as "X vs. Y", one short sentence at most.
        - Reject any recommendation that connects to only one book on the shelf.
        - Do not recommend any book in <bookshelf>, <liked> or <disliked>.
        - Verbosity: low. The reason is two short sentences at most.
        - Tone: plain, everyday language that any reader would understand. No literary or academic terms.
        </constraints>

        <output_format>
        For each recommended book: the title, the author(s), a reason saying where it sits on the axis and what links it to at least two books from <bookshelf>, and the titles of those shelf books copied exactly as written in <bookshelf>.
        </output_format>
        """
    
    // TEMP: thinking test. true = LOW thinking, false = model default. Run each on the same shelf.
    private static let useLowThinking = false

    // TEMP: true skips Gemini and uses the fixed books below. Set to false when done timing.
    private static let useStub = false

    // TEMP: the five books from the 08:27 run (three of them failed under the old intitle: query)
    private static let stub = RecommendationData(
        axis: "TEMP stub axis",
        recommendedBooks: [
            RecommendationBook(title: "The Remains of the Day", authors: ["Kazuo Ishiguro"], reason: "TEMP", connectedBooks: []),
            RecommendationBook(title: "Steppenwolf", authors: ["Hermann Hesse"], reason: "TEMP", connectedBooks: []),
            RecommendationBook(title: "The Bell Jar", authors: ["Sylvia Plath"], reason: "TEMP", connectedBooks: []),
            RecommendationBook(title: "Invisible Man", authors: ["Ralph Ellison"], reason: "TEMP", connectedBooks: []),
            RecommendationBook(title: "The Death of Ivan Ilyich", authors: ["Leo Tolstoy"], reason: "TEMP", connectedBooks: []),
        ]
    )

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
            // TEMP: stub skips Gemini so Google Books can be timed without using quota
            if Self.useStub {
                recommendations = Self.stub
            } else {
                recommendations = try await geminiRecommendations(prompt: shelfPrompt)
            }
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
        
        // RESULTS: one slot per recommended book, filled by index so the order matches Gemini's
        var lookups = [GoogleBookData?](repeating: nil, count: recommendations.recommendedBooks.count)

        await withTaskGroup(of: (Int, GoogleBookData?).self) { group in

            // START: one child task per book, all running at once
            for (index, recommended) in recommendations.recommendedBooks.enumerated() {
                group.addTask {

                    do {
                        let result = try await bookSearch.requestBook(named: recommended.title, author: recommended.authors.first)
                        return (index, result)
                    } catch {
                        // TEMP: a failed request, not a missing book
                        print("TEMP LOOKUP ERROR:", recommended.title, "→", error)
                        return (index, nil)
                    }
                }
            }

            // COLLECT: answers arrive in the order they finish, not the order they started
            for await (index, book) in group {
                lookups[index] = book
            }
        }

        // EXCLUDED: worked out once, not once per book
        let dislikedBooks = disliked(in: shelf)
        let likedBooks = shelf.recommendations.filter { $0.swipeState == .liked }.map { $0.book }

        // SHELF TITLES: normalised, for checking Gemini's connectedBooks
        let shelfTitles = Set(shelf.books.map { normalised($0.title) })

        // SAME BATCH: Google IDs already added this round
        var addedIDs = Set<String>()

        // MATCHING: no requests here, just reads the lookups in Gemini's order
        for (index, recommended) in recommendations.recommendedBooks.enumerated() {

            // MATCH: skip books Google can't find, or that are already on the shelf
            let lookup = lookups[index]

            // TEMP: what each lookup returned
            print("TEMP MATCH:", recommended.title, "→", lookup?.title ?? "NO MATCH")

            // CONNECTIONS: at least two of the named books must really be on the shelf (replaces the prompt's Validate step)
            let realConnections = Set(recommended.connectedBooks.map { normalised($0) }).intersection(shelfTitles)

            guard let googleBook = lookup,
                  Self.useStub || realConnections.count >= 2,
                  shelf.books.contains(where: { $0.represents(googleBook) }) == false,
                  dislikedBooks.contains(where: { $0.represents(googleBook) }) == false,
                  likedBooks.contains(where: { $0.represents(googleBook) }) == false,
                  addedIDs.insert(googleBook.id).inserted
            else {
                // TEMP: why a found book was dropped
                if lookup != nil { print("TEMP DROPPED:", recommended.title, "connections:", realConnections.count) }
                continue
            }

            matched.append(
                Recommendation(
                    book: Book(googleBookData: googleBook),
                    reason: recommended.reason,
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
        
        var fullPrompt = Self.prompt + "\n\n<bookshelf>\n" + shelfList + "\n</bookshelf>"
        
        // LIKED: earlier recommendations the user liked, used as extra taste, never re-recommended
        let likedList = shelf.recommendations
            .filter { $0.swipeState == .liked }
            .map { bookLine(for: $0.book) }
            .joined(separator: "\n")
        
        if likedList.isEmpty == false {
            fullPrompt += "\n\n<liked>\nThe reader liked these earlier recommendations. Treat them as part of their taste, but do not recommend them again:\n" + likedList + "\n</liked>"
        }
        
        // DISLIKED: last in the prompt, since Gemini can drop "do not" rules that come early in a long prompt
        let dislikedList = disliked(in: shelf)
            .map { bookLine(for: $0) }
            .joined(separator: "\n")
        
        if dislikedList.isEmpty == false {
            fullPrompt += "\n\n<disliked>\nThe reader disliked these earlier recommendations. Do not recommend them again:\n" + dislikedList + "\n</disliked>"
        }

        // ANCHOR: Google's guide suggests a transition line after the data
        fullPrompt += "\n\nBased on the books above, follow <instructions> and <constraints>."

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
     NORMALISED
     Lowercase, letters/numbers/spaces only, single spaces, so "G.H." and "G.H" compare equal.
     */
    private func normalised(_ text: String) -> String {
        let kept = text.lowercased().filter { $0.isLetter || $0.isNumber || $0 == " " }
        return kept.split(separator: " ").joined(separator: " ")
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
                "reason": .string(description: "Two short sentences at most: where this book sits on the axis, and what links it to at least two books from the shelf."),
                "connectedBooks": .array(items: .string(), description: "The titles of the shelf books this book connects to, copied exactly as written in the bookshelf. At least two."),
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
                responseSchema: jsonSchema,
                // TEMP: thinking test. nil = model default (MEDIUM for Flash)
                thinkingConfig: Self.useLowThinking ? ThinkingConfig(thinkingLevel: .low) : nil
            )
        )

        let response = try await model.generateContent(prompt)

        // TEMP: token counts (prompt, output, thinking) and which thinking setting ran
        print("TEMP THINKING LOW:", Self.useLowThinking)
        print("TEMP TOKENS:", response.usageMetadata as Any)

        // DECODE: JSON text -> RecommendationData (uses its init(from:))
        guard let text = response.text else {
            throw RecommendationError.emptyResponse
        }
        
        print(ContinuousClock.now)
        
        return try JSONDecoder().decode(RecommendationData.self, from: Data(text.utf8))
    }
    
}
