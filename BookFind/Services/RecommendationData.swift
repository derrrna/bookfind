//
//  Recommendation.swift
//  BookFind
//
//  Created by Danna Pabayo on 18/10/2026.
//

import Foundation

// Gemini's reply (through Firebase). Keys match the Schema in RecommendationProvider.
 
/**
 RECOMMENDATION DATA
 The list of recommended books with an axis generated from its bookshelf.
 */
struct RecommendationData: Decodable {
    
    var axis: String
    var recommendedBooks: [RecommendationBook]
}

/**
 RECOMMENDATION BOOK
 A single book recommendation.
 */
struct RecommendationBook: Decodable {
    
    var title: String
    var authors: [String]
    var axisPosition: String
    var reasonConnections: String
}
