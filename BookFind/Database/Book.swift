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
    
    
    //TODO: change to match GoogleBooks
    @Attribute(.unique) var id: UUID
    
    var title: String?
    var authors: String?
    var isbn13: String?
    var coverImage: String?
    
    var publishDate: String?
    var pageCount: String?
    var synposis: String?
    var genres: String?
    var wantToBuy: Bool = false
    
    init(id: UUID, title: String? = nil, authors: String? = nil, isbn13: String? = nil, coverImage: String? = nil, publishDate: String? = nil, pageCount: String? = nil, synposis: String? = nil, genres: String? = nil, wantToBuy: Bool) {
        self.id = id
        self.title = title
        self.authors = authors
        self.isbn13 = isbn13
        self.coverImage = coverImage
        self.publishDate = publishDate
        self.pageCount = pageCount
        self.synposis = synposis
        self.genres = genres
        self.wantToBuy = wantToBuy
    }
    
    
    
}
