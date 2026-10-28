//
//  WishlistView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftData
import SwiftUI

/**
 WishlistView (books marked want to buy).
 */
struct WishlistView: View {
    
    // 1. DATABASE
    // Books marked "want to buy", filtered and sorted by title in the database.
    @Query(filter: #Predicate<Book> { $0.wantToBuy == true }, sort: \Book.title) private var wishlist: [Book]
    
    // 2. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    // 3. VIEW
    var body: some View {
        
        // ROW LAYOUT: book row and its button side by side, or stacked with the button underneath at accessibility text sizes
        let rowLayout = AnyLayout.adaptive(
            isVertical: dynamicTypeSize.isAccessibilitySize,
            vertical: VStackLayout(alignment: .leading, spacing: 12)
        )
        
        return List {
            
            // --- BOOKS
            Section {
                
                ForEach(wishlist) { book in
                    
                    // ACCESSIBILITY SIZES: button moves under the title and author
                    rowLayout {
                        
                        // --- BOOK ROW
                        NavigationLink {
                            BookView(book: book)
                        } label: {
                            BookRowView(book: book)
                        }
                        
                        // --- WANT TO BUY BUTTON (same style as the BookshelfView books)
                        ToggleIconButton(
                            title: "Wishlist",
                            systemImage: "star",
                            isOn: book.wantToBuy,
                            accessibilityLabel: book.wantToBuy ? "Remove from wishlist" : "Add to wishlist"
                        ) {
                            // animated, so an unstarred book slides out of the wishlist
                            withAnimation {
                                book.wantToBuy.toggle()
                            }
                        }
                    }
                    // CARD: shared card row style from CardStyles
                    .cardRowStyle()
                }
            } header: {
                
                // --- BOOK COUNT
                if wishlist.isEmpty == false {
                    // inflect makes the noun match the count (1 Book, 2 Books)
                    Text("^[\(wishlist.count) Book](inflect: true)")
                        // CAPTION: shared section caption style from CardStyles
                        .cardSectionCaption()
                }
            }
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
        }
        // LIST LAYOUT: shared card list layout from CardStyles
        .cardListLayout()
        
        // --- EMPTY WISHLIST
        .overlay {
            if wishlist.isEmpty {
                ContentUnavailableView(
                    "No Books in Wishlist",
                    systemImage: "star",
                    description: Text("Tap the star on a book in your bookshelves to add it here.")
                )
            }
        }
        
        // TITLE, PANEL AND BACKGROUND: shared layout from ListStyles (same as MyBookshelvesView)
        .brandScreenLayout(title: Text("Wishlist").bold())
    }
}
