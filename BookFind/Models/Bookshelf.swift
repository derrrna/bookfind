//
//  Bookshelf.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import Foundation
import SwiftData

@Model
final class Bookshelf {

    @Attribute(.unique) var id: UUID

    var name: String
    var createdAt: Date = Date()
    
    // BOOKS + RECS
    var books: [Book] = []
    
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
    
}
