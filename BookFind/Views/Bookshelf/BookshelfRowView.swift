//
//  BookshelfCard.swift
//  BookFind
//
//  Created by Danna Pabayo on 28/10/2026.
//

import SwiftUI


/**
 BOOKSHELF CARD
 Represents what a single bookshelf looks like on the list.
 */
struct BookshelfRowView: View {

    // INPUT
    let shelf: Bookshelf
    
    // ENVIRONMENT
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.colorScheme) private var colorScheme
    
    // DYNAMIC TYPE
    // Cover resizes relative to headline size.
    @ScaledMetric(relativeTo: .headline) private var coverWidth: CGFloat = 70

    var body: some View {

        // Dynamic typing - change to VStack if accessibility size
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))

        return layout {

            // --- BOOK COVER
            BookCoverView(
                urlString: shelf.books.first?.coverImage,
                aspectRatio: 70.0 / 100.0
            )
            .frame(width: min(coverWidth, 110))

            // --- BOOKSHELF INFORMATION
            //TODO: check text sizing .font(?)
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
            //DYNAMIC TYPING
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        
        // THE BLURRED BACKGROUND
        .background {
            if let coverURL {
                AsyncImage(url: coverURL) { image in
                    image.resizable().scaledToFill()
                        // CONTRAST: 54% black keeps white text at 4.5:1 or more, even on a pure white cover
                        .overlay(Color.black.opacity(0.54))
                } placeholder: {
                    // same as the no-cover background, so the cream text stays readable while loading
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
     NO COVER BACKGROUND
     Light: brand maroon. Dark: the shared elevated colour, same as the cards in BookshelfView.
     */
    private var noCoverBackground: Color {
        colorScheme == .dark ? Color.brandElevated : Color.brandSurface
    }
    
    /**
     COVER URL
     This grabs the cover image of the first book in the bookshelf.
     */
    private var coverURL: URL? {
        guard let cover = shelf.books.first?.coverImage else { return nil }
        return URL(string: cover)
    }
}
