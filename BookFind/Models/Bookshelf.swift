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
    var books: [Book] = []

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
