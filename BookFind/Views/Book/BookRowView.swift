//
//  BookRow.swift
//  BookFind
//
//  Created by Danna Pabayo on 6/10/2026.
//

//
//  BookRow.swift
//  BookFind
//

import SwiftUI

/**
 One book as it appears in a list.
 Used by BookshelfView and WishlistView.
 */
struct BookRowView: View {

    let book: Book

    var body: some View {

        HStack(spacing: 12) {

            // BOOK COVER
            BookCoverView(
                urlString: book.coverImage,
                width: 40,
                height: 60
            )

            // TITLE + AUTHOR
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title.capitalized)
                    .font(.headline)

                if let authors = book.authors, authors.isEmpty == false {
                    Text(authors.joined(separator: ", ").capitalized)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            // WANT TO BUY
            if book.wantToBuy {
                Image(systemName: "star.fill")
                    .foregroundStyle(Color.accentColor)
            }

            // HAS DETAIL
            Image(systemName: "info.circle")
                .foregroundStyle(Color.accentColor)
        }
    }
}
