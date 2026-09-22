//
//  Reccomendation.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import Foundation
import SwiftData

@Model
final class Reccomendation {
    
    @Attribute(.unique) var id: UUID
    
    //TODO: change type?
    var creationDate: String?
    var book: Book
    
    var reasonAxis: String?
    var reasonConnections: String?
    var swipeState: Bool = true
    
    init(id: UUID, creationDate: String? = nil, book: Book, reasonAxis: String? = nil, reasonConnections: String? = nil, swipeState: Bool) {
        self.id = id
        self.creationDate = creationDate
        self.book = book
        self.reasonAxis = reasonAxis
        self.reasonConnections = reasonConnections
        self.swipeState = swipeState
    }
    
}
