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

    // DYNAMIC TYPE: The book cover will resize based on user's preferred text size.
    // Starts off at 40 then scales relative to headline size
    @ScaledMetric(relativeTo: .headline) private var coverWidth: CGFloat = 40

    var body: some View {

        HStack(spacing: 12) {

            // BOOK COVER
            BookCoverView(
                urlString: book.coverImage,
                width: coverWidth,
                height: coverWidth * 1.5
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
