//
//  Recommendation.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import Foundation
import SwiftData

/**
 Represents the swipe state of a recommendation.
 */
enum SwipeState: String, CaseIterable, Identifiable, Codable {
    
    case liked
    case dislike
    case unswiped
    
    var id: Self {self}
    
    var title: String {
        switch self {
        case .liked:     return "Liked"
        case .dislike:   return "Disliked"
        case .unswiped:  return "Unswiped"
        }
    }
    
}

/**
 Represents a single book recommendation entity.
 */
@Model
final class Recommendation {

    // Primary Key
    @Attribute(.unique) var id: UUID
    var createdAt: Date = Date()
    
    // The book recommendation. One rec -> one book
    var book: Book
    
    // The bookshelf the recommendation belongs to.
    // Rel: Many recs -> one bookshelf
    var bookshelf: Bookshelf?

    // Why it was recommended
    var reason: String?
    
    // Whether it has been liked/disliked/unswiped.
    var swipeState: SwipeState

    /**
     Creates the recommendation.
     */
    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        book: Book,
        bookshelf: Bookshelf? = nil,
        reason: String? = nil,
        swipeState: SwipeState
    ) {
        self.id = id
        self.createdAt = createdAt
        self.book = book
        self.bookshelf = bookshelf
        self.reason = reason
        self.swipeState = swipeState
    }

}
