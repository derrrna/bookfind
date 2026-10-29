//
//  BookshelfRowView.swift
//  BookFind
//
//  Created by Danna Pabayo on 28/10/2026.
//

import SwiftUI

/**
 Represents what a single bookshelf looks like on the list.
 
 */
struct BookshelfRowView: View {

    let shelf: Bookshelf
    
    // Dynamic Typing
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .headline) private var coverWidth: CGFloat = 70

    var body: some View {

        // Change to VStack if accessibility size
        let layout = AnyLayout.adaptive(isVertical: dynamicTypeSize.isAccessibilitySize)

        return layout {

            // --- BOOK COVER
            BookCoverView(
                urlString: shelf.books.first?.coverImage,
                aspectRatio: 70.0 / 100.0
            )
            .frame(width: min(coverWidth, 110))

            // --- BOOKSHELF INFORMATION
            VStack(alignment: .leading, spacing: 4) {
                Text(shelf.name)
                    .font(.title3.bold())
                    .foregroundStyle(Color.brandOnSurface)
                
                Text("Created \(shelf.createdAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(Color.brandOnSurface)
                
                // inflect makes the noun match the count (1 book, 2 books)
                Text("^[\(shelf.books.count) book](inflect: true)")
                    .padding(.top, 4)
                    .font(.subheadline)
                    .foregroundStyle(Color.brandOnSurface)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        
        // BLURRED BACKGROUND
        .background {
            if let coverURL {
                
                AsyncImage(url: coverURL) { image in
                    image.resizable().scaledToFill()
                        // CONTRAST: 54% black keeps white text at 4.5:1 or more, even on a pure white cover
                        .overlay(Color.black.opacity(0.54))
                } placeholder: {
                    noCoverBackground
                }
                .scaleEffect(1.4)
                .blur(radius: 25)
                .shadow(radius: 4, y: 3)
                
            } else {
                noCoverBackground
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    /**
     If there is currently no book image.
     */
    private var noCoverBackground: Color {
        Color.shelfCardBackground
    }
    
    /**
     Grabs the cover image of the first book in the bookshelf.
     */
    private var coverURL: URL? {
        guard let cover = shelf.books.first?.coverImage else { return nil }
        return URL(string: cover)
    }
}
