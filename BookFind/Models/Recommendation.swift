//
//  Reccomendation.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import Foundation
import SwiftData

// ENUMS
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
 RECOMMENDATION
 Represents a single book recommendation made by an AI
 */
@Model
final class Recommendation {

    @Attribute(.unique) var id: UUID

    var createdAt: Date = Date()
    
    // BOOK - The Google Book (converted to a Book). One recc = one book
    var book: Book
    
    // BOOKSHELF - The bookshelf the recc belongs to. Many recc -> one bookshelf
    var bookshelf: Bookshelf?

    var axisPosition: String?
    var reasonConnections: String?
    var swipeState: SwipeState

    /**
     Initialiser
     */
    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        book: Book,
        bookshelf: Bookshelf? = nil,
        axisPosition: String? = nil,
        reasonConnections: String? = nil,
        swipeState: SwipeState
    ) {
        self.id = id
        self.createdAt = createdAt
        self.book = book
        self.bookshelf = bookshelf
        self.axisPosition = axisPosition
        self.reasonConnections = reasonConnections
        self.swipeState = swipeState
    }

}
