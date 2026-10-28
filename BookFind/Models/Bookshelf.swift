//
//  Bookshelf.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import Foundation
import SwiftData

/**
 Represents Bookshelf entity, composed of books and recommendations.
 */
@Model
final class Bookshelf {

    // Primary Key
    @Attribute(.unique) var id: UUID

    // Fields
    var name: String
    var createdAt: Date = Date()
    
    // Books
    var books: [Book] = []
    
    // Recommendations
    // CASCADE: deleting the shelf deletes its recommendations too
    @Relationship(deleteRule: .cascade, inverse: \Recommendation.bookshelf)
    var recommendations: [Recommendation] = []
    var recommendationAxis: String = ""

    init(
        id: UUID = UUID(),
        name: String,
        createdAt: Date = Date()
    ){
        self.id = id
        self.name = name
        self.createdAt = createdAt
    }
    
    /**
     Adds a book to the bookshelf.
     */
    func addBook() {
        
    }
    
    /**
     Removes a book from the bookshelf.
     */
    func removeBook() {
        
    }
    
    /**
     Adds a recommendation to the bookshelf.
     */
    func addRecommendation() {
        
    }
    
    /**
     Removes a recommendation from the bookshelf.
     */
    func removeRecommendation() {
        
    }
    
}
