//
//  Recommendation.swift
//  BookFind
//
//  Created by Danna Pabayo on 18/10/2026.
//

import FoundationModels


// Applicable to both:
// - Gemini (through Firebase)
// - Apple's Foundation Model
 
/**
 RECOMMENDATION DATA
 The list of recommended books with an axis generated from its bookshelf.
 */
@Generable(description: "A list of five personalised book recommendations based on the user's bookshelf.")
struct RecommendationData: Decodable {
    
    @Guide(description: "What every book on the shelf has in common, written as a tension between two opposite poles, e.g. 'what a person wants versus what they will admit to wanting'. Never a single topic word.")
    var axis: String
    
    @Guide(description: "Five real books that are not on the shelf. Each sits on the same axis at a position the shelf does not already cover, and matches the shelf's form and register.", .count(5))
    var recommendedBooks: [RecommendationBook]
    
    enum CodingKeys: CodingKey {
        case axis
        case recommendedBooks
    }
        
    /**
     Decodes the response from Gemini.
     */
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // AXIS
        self.axis = try container.decode(String.self, forKey: .axis)
        
        // RECOMMENDED BOOKS
        self.recommendedBooks = try container.decode([RecommendationBook].self, forKey: .recommendedBooks)
    }
    
}

/**
 RECOMMENDATION BOOK
 A single book recommendation.
 */
@Generable(description: "A single book reccomendation with basic information")
struct RecommendationBook: Decodable {
    
    @Guide(description: "The title of the book.")
    var title: String

    @Guide(description: "The author(s) of the book.")
    var authors: [String]
    
    @Guide(description: "One sentence saying where this book sits on the axis.")
    var axisPosition: String
    
    @Guide(description: "One sentence naming at least two books from the shelf that this book connects to, and what links them.")
    var reasonConnections: String
    
    enum CodingKeys: CodingKey {
        case title
        case authors
        case axisPosition
        case reasonConnections
    }
    
    /**
     Decodes the response from Gemini.
     */
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.title = try container.decode(String.self, forKey: .title)
        self.authors = try container.decode([String].self, forKey: .authors)
        self.axisPosition = try container.decode(String.self, forKey: .axisPosition)
        self.reasonConnections = try container.decode(String.self, forKey: .reasonConnections)
    }
    
}
