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
    // Books query
    @Query(sort: \Book.title) private var books: [Book]
    
    // 2. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    
    // 3. VIEW
    var body: some View {
        
        VStack(spacing: 0) {
            
            // --- HEADER
            BrandHeader(title: "Wishlist", subtitle: "\(wishlist.count) Books")
                // drawn above the list so the shadow is not covered
                .zIndex(1)
            
            // --- BOOKS
            Group {
                
                if wishlist.isEmpty {
                    
                    // --- EMPTY WISHLIST
                    ContentUnavailableView(
                        "No Books in Wishlist",
                        systemImage: "star",
                        description: Text("Tap the star on a book in your bookshelves to add it here.")
                    )
                    
                } else {
                    
                    List {

                        Section {

                            ForEach(wishlist) { book in

                                HStack(spacing: 12) {

                                    // --- BOOK ROW
                                    NavigationLink {
                                        BookView(book: book)
                                    } label: {
                                        BookRowView(book: book)
                                    }

                                    // --- WANT TO BUY BUTTON
                                    // Visible equivalent of the swipe action. Shape changes as
                                    // well as colour, so colour is not the only indicator.
                                    Button {
                                        // animated, so an unstarred book slides out of the wishlist
                                        withAnimation {
                                            book.wantToBuy.toggle()
                                        }
                                    } label: {
                                        Image(systemName: book.wantToBuy ? "star.fill" : "star")
                                            .foregroundStyle(Color.accentColor)
                                            .frame(width: 44, height: 44)
                                    }
                                    .accessibilityLabel(book.wantToBuy ? "Remove from wishlist" : "Add to wishlist")
                                    .buttonStyle(.borderless)
                                }

                            }

                        }
                        .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
                    }
                    // VERTICAL: gap above the first section
                    .contentMargins(.top, ListLayout.topSpacing, for: .scrollContent)
                    .scrollContentBackground(.hidden)
                    .background(Color.brandBackground)
                }
            }
        }

        // BACKGROUND
        // Also fills behind the header and status bar, since the header has no background in dark mode.
        .background(Color.brandBackground.ignoresSafeArea())
    }
    
    /**
     WISHLIST
     Filters books by whether they have been marked "want to buy."
     */
    private var wishlist: [Book] {
        books.filter { $0.wantToBuy }
    }
}
