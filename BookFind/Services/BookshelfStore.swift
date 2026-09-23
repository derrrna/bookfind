//
//  BookshelfStore.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//
//  All writes to Bookshelf go through here. Reads stay in the views as
//  @Query, because @Query only works inside a View and already re-runs
//  itself when the data changes.
//

import Foundation
import SwiftData

final class BookshelfStore {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }


    // MARK: - Create

    @discardableResult
    func create(name: String) -> Bookshelf? {

        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return nil }

        let shelf = Bookshelf(name: trimmed)
        context.insert(shelf)
        return shelf
    }


    // MARK: - Rename

    func rename(_ shelf: Bookshelf, to newName: String) {

        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }

        // No context call. SwiftData tracks property changes on objects that
        // are already in the store, so assigning is the whole operation.
        shelf.name = trimmed
    }


    // MARK: - Delete

    func delete(_ shelf: Bookshelf) {

        // Work out the orphans BEFORE deleting, so this doesn't depend on
        // when SwiftData gets around to nullifying the relationship.
        // A book is an orphan if this is the only shelf holding it and the
        // user hasn't marked it want-to-buy.
        let orphans = shelf.books.filter { book in
            book.wantToBuy == false && book.shelves.allSatisfy { $0 === shelf }
        }

        context.delete(shelf)

        for book in orphans {
            context.delete(book)
        }
    }

}
