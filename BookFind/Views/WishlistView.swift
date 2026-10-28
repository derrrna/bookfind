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
    // Books in database and sort by title.
    @Query(sort: \Book.title) private var books: [Book]
    
    // 2. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    // 3. VIEW
    var body: some View {
        
        List {
            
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
                        Button {
                            // animated, so an unstarred book slides out of the wishlist
                            withAnimation {
                                book.wantToBuy.toggle()
                            }
                        } label: {
                            // ACCESSIBILITY SIZES: icon with a word, in a rectangle
                            if dynamicTypeSize.isAccessibilitySize {
                                Label("Wishlist", systemImage: book.wantToBuy ? "star.fill" : "star")
                                    .foregroundStyle(.white)
                            } else {
                                Image(systemName: book.wantToBuy ? "star.fill" : "star")
                                    .foregroundStyle(.white)
                            }
                        }
                        .accessibilityLabel(book.wantToBuy ? "Remove from wishlist" : "Add to wishlist")
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(dynamicTypeSize.isAccessibilitySize ? .roundedRectangle : .circle)
                        // MAGIC REPLACE: outline and filled star swap with the SF Symbols replace animation
                        .contentTransition(.symbolEffect(.replace.magic(fallback: .replace)))
                    }
                    // CARD: shared list card style from AppTheme
                    .listCard()
                }
            } header: {
                
                // --- BOOK COUNT
                if wishlist.isEmpty == false {
                    // inflect makes the noun match the count (1 Book, 2 Books)
                    Text("^[\(wishlist.count) Book](inflect: true)")
                        .font(.caption)
                        .foregroundStyle(Color.brandSecondaryText)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        // keeps the normal capitalisation (grouped list headers default to uppercase)
                        .textCase(nil)
                        // lines up with the card edges
                        .listRowInsets(.horizontal, 6)
                }
            }
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
        }
        .listSectionSeparator(.hidden)
        // VERTICAL: gap above the first section (same as BookshelfView)
        .contentMargins(.top, ListLayout.topSpacing, for: .scrollContent)
        // gap between rows, so each row reads as its own card (same as BookshelfView)
        .listRowSpacing(12)
        .scrollContentBackground(.hidden)
        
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
        
        // TITLE, PANEL AND BACKGROUND: shared layout from AppTheme (same as MyBookshelvesView)
        .brandListScreen(title: Text("Wishlist").bold())
    }
    
    /**
     ROW LAYOUT
     Book row and its button side by side, or stacked with the button underneath at accessibility text sizes.
     */
    private var rowLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(spacing: 12))
    }
    
    /**
     WISHLIST
     Filters books by whether they have been marked "want to buy."
     */
    private var wishlist: [Book] {
        books.filter { $0.wantToBuy }
    }
}
