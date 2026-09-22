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
    
    var name: String?
    
    init(id: UUID, name: String? = nil) {
        self.id = id
        self.name = name
    }
    
}
