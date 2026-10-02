//
//  Book.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import Foundation
import SwiftData

@Model
final class Book {

    // My database's ID
    @Attribute(.unique) var id: UUID
    
    // Non-optional
    var title: String
    
    // Google books ID.
    // Nil for books added by hand, before the API exists.
    var googleId: String?
    
    var authors: [String]?
    var isbn13: String?
    var coverImage: String?
    var publishDate: String?
    var pageCount: Int?
    var synopsis: String?
    var genres: [String]?
    var wantToBuy: Bool = false
    
    // RELATIONSHIP TO BOOKSHELF
    @Relationship(inverse: \Bookshelf.books)
    var shelves: [Bookshelf] = []
    
    init(
        id: UUID = UUID(),
        title: String,
        googleId: String? = nil,
        authors: [String]? = nil,
        isbn13: String? = nil,
        coverImage: String? = nil,
        publishDate: String? = nil,
        pageCount: Int? = nil,
        synopsis: String? = nil,
        genres: [String]? = nil,
        wantToBuy: Bool = false
    ) {
        self.id = id
        self.title = title
        self.googleId = googleId
        self.authors = authors
        self.isbn13 = isbn13
        self.coverImage = coverImage
        self.publishDate = publishDate
        self.pageCount = pageCount
        self.synopsis = synopsis
        self.genres = genres
        self.wantToBuy = wantToBuy
    }
    
    // Builds a Book out of a Google Books search result
    convenience init(googleBookData: GoogleBookData) {

        self.init(
            title: googleBookData.title,
            googleId: googleBookData.id,
            authors: googleBookData.authors,
            isbn13: googleBookData.isbn13,
            coverImage: googleBookData.coverImage,
            publishDate: googleBookData.publishDate,
            pageCount: googleBookData.pageCount,
            synopsis: googleBookData.synopsis,
            genres: googleBookData.genres
        )
    }

    // Duplicate check. Google ID first, then ISBN, then title and author
    func represents(_ googleBookData: GoogleBookData) -> Bool {

        if let googleId {
            return googleId == googleBookData.id
        }

        if let isbn13, let resultISBN = googleBookData.isbn13 {
            return isbn13 == resultISBN
        }

        return title == googleBookData.title && authors == googleBookData.authors
    }

}
