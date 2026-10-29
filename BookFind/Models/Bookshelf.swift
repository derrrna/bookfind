//
//  Bookshelf.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import Foundation
import SwiftData

/**
Specifies Bookshelf naming errors.
 */
enum BookshelfNameError: LocalizedError {
    
    case empty
    case tooLong
    case invalidCharacters
    
    var errorDescription: String? {
        switch self {
        case .empty:             "Bookshelf name cannot be empty."
        case .tooLong:           "Bookshelf name too long. Limit to \(Bookshelf.nameLimit) characters."
        case .invalidCharacters: "Bookshelf name can only use letters, numbers, spaces, hyphens and apostrophes."
        }
    }
}

/**
 Represents Bookshelf entity, composed of books and recommendations.
 */
@Model
final class Bookshelf {

    // Primary Key
    @Attribute(.unique) var id: UUID

    // Naming
    static let nameLimit = 30
    var name: String
    
    // Books
    static let shelfCapacity = 10
    var books: [Book] = []
    
    // Recommendations
    // CASCADE: deleting the shelf deletes its recommendations too
    @Relationship(deleteRule: .cascade, inverse: \Recommendation.bookshelf)
    var recommendations: [Recommendation] = []
    var recommendationAxis: String = ""
    
    var createdAt: Date = Date()

    /**
     Creates Bookshelf.
     */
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
     Checks whether the bookshelf is already full.
     */
    var isFull: Bool {
        books.count >= Self.shelfCapacity
    }
    
    /**
     How many more books the bookshelf can hold.
     */
    var capacityLeft: Int {
        Self.shelfCapacity - books.count
    }
    
    /**
     Checks whether a Google Books result is already on the bookshelf.
     */
    func containsBook(matching googleBookData: GoogleBookData) -> Bool {
        books.contains { $0.isSameBook(as: googleBookData) }
    }
    
    /**
     Recommendations shown on the shelf: liked and unswiped. Disliked ones stay saved but hidden.
     */
    var visibleRecommendations: [Recommendation] {
        recommendations.filter { $0.swipeState != .dislike }
    }
    
    /**
     Recommendations the user liked.
     */
    var likedRecommendations: [Recommendation] {
        recommendations.filter { $0.swipeState == .liked }
    }
    
    /**
     Recommendations the user disliked.
     */
    var dislikedRecommendations: [Recommendation] {
        recommendations.filter { $0.swipeState == .dislike }
    }
    
    /**
     Adds a book to the bookshelf.
     Returns true if the book has been added.
     */
    func addBook(book: Book) -> Bool {
        
        // Make sure that the bookshelf has less than 10 books
        guard !isFull else { return false }
        
        books.append(book)
        return true
    
    }
    
    /**
     Removes a book from the bookshelf.
     Deletes the book completely if no other shelf and not the wishlist still has it.
     */
    func removeBook(book: Book) {
        
        books.removeAll { $0.id == book.id }
        
        // If the book is not in the wishlist or on any other shelf, just delete
        if book.isUnused {
            modelContext?.delete(book)
        }
    }
    
    /**
     Moves a recommended book onto the bookshelf and deletes the recommendation.
     Returns false (and changes nothing) if the bookshelf is full.
     */
    func addRecommendedBook(recommendation: Recommendation) -> Bool {
        
        guard addBook(book: recommendation.book) else { return false }
        
        // The book stays (it is on the shelf now), only the recommendation goes
        modelContext?.delete(recommendation)
        return true
    }
    
    /**
     Replaces the shelf's old recommendations and axis completely.
     */
    func replaceRecommendations(recommendations newRecommendations: [Recommendation], axis: String) {
        
        // Delete old recommendations
        let oldRecommendations = recommendations
        for old in oldRecommendations {
            modelContext?.delete(old)
        }
        
        // Replace axis
        recommendationAxis = axis
        
        // Add new recommendations
        for recommendation in newRecommendations {
            modelContext?.insert(recommendation.book)
            modelContext?.insert(recommendation)
            recommendation.bookshelf = self
        }
    }
    
    /**
     Checks a name against bookshelf name rules and returns it trimmed.
     Static so it also works while bookshelf is still being created.
     Throws a BookshelfNameError if a rule is broken.
     */
    static func validateName(_ name: String) throws -> String {
        
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Check if empty
        guard !trimmedName.isEmpty else { throw BookshelfNameError.empty }
        
        // Check if name is not past certain characters
        guard trimmedName.count <= nameLimit else { throw BookshelfNameError.tooLong }
        
        // Check that name only has letters (any language), digits, spaces, hyphens or apostrophes
        // ’ is included because the iOS keyboard turns ' into ’ by default
        let allowedCharacters = CharacterSet.alphanumerics
            .union(.whitespaces)
            .union(CharacterSet(charactersIn: "-'’"))
        
        guard trimmedName.unicodeScalars.allSatisfy({ allowedCharacters.contains($0) }) else {
            throw BookshelfNameError.invalidCharacters
        }
        
        return trimmedName
    }
    
    /**
     Changes the name of the bookshelf.
     Throws a BookshelfNameError if the new name breaks a rule (the name stays the same).
     */
    func changeName(newName: String) throws {
        name = try Self.validateName(newName)
    }
    
}
