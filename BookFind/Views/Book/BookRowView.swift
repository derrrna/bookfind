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

    //DYNAMIC TYPING
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {

        //DYNAMIC TYPING
        // At accessibility sizes the cover and the icons stop sharing a line
        // with the title, which otherwise gets squeezed to one letter wide.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))

        return layout {

            // BOOK COVER
            BookCoverView(
                urlString: book.coverImage,
                width: min(coverWidth, 72),
                height: min(coverWidth, 72) * 1.5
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
            //DYNAMIC TYPING
            // Takes the leftover width instead of a Spacer, so the same
            // children work in a row and in a column.
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {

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
}
