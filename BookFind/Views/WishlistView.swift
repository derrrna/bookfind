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
    
    // Books marked "want to buy", filtered and sorted by title in the database.
    @Query(filter: #Predicate<Book> { $0.wantToBuy == true }, sort: \Book.title) private var wishlist: [Book]
    
    // Dynamic typing
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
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
                        
                        // --- WANT TO BUY BUTTON
                        ToggleIconButton(
                            title: "Wishlist",
                            systemImage: "star",
                            isOn: book.wantToBuy,
                            accessibilityLabel: book.wantToBuy ? "Remove from wishlist" : "Add to wishlist"
                        ) {
                            withAnimation {
                                book.wantToBuy.toggle()
                            }
                        }
                    }
                    .cardRowStyle()
                }
            } header: {
                
                // --- BOOK COUNT
                if wishlist.isEmpty == false {
                    Text("^[\(wishlist.count) Book](inflect: true)")
                        .cardSectionCaption()
                }
            }
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
        }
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
        .brandScreenLayout(title: Text("Wishlist").bold())
    }
}
