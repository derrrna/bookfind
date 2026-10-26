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
    
    // 2. STATE VARIABLES
    // List panel: where the title ends on screen, so the white panel starts under it
    @State private var titleBottom: CGFloat = 0
    
    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    // 4. VIEW
    var body: some View {
        
        List {
            
            // --- TITLE
            Section {
                VStack(spacing: 4) {
                    Text("Wishlist")
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color.brandOnSurface)
                    
                    Text("\(wishlist.count) Books")
                        .font(.subheadline)
                        .foregroundStyle(Color.brandOnSurface.opacity(0.9))
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
                // gap between the title and the white panel
                .padding(.bottom, 16)
                // TITLE BOTTOM: measured in the list's own space, so it already moves with the scroll
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.frame(in: .named("panelList")).maxY
                } action: { newBottom in
                    titleBottom = newBottom
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            
            // --- BOOKS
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
        .scrollContentBackground(.hidden)
        
        // LIST PANEL
        // White sheet with rounded top corners that starts under the title and scrolls with it.
        .background(alignment: .top) {
            UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                // Light: white sheet with a shadow. Dark: same colour as the screen, no shadow.
                .fill(colorScheme == .dark ? Color.brandBackground : Color(.systemBackground))
                .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.1), radius: 8, y: -2)
                .padding(.top, max(titleBottom + 12, 0))
                .ignoresSafeArea(edges: [.top, .bottom])
        }
        .coordinateSpace(.named("panelList"))
        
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
        
        // BACKGROUND
        // Dark red behind the title in light mode, plain background in dark mode (same as MyBookshelvesView).
        .background(
            (colorScheme == .dark ? Color.brandBackground : Color.brandSurface)
                .ignoresSafeArea()
        )
    }
    
    /**
     WISHLIST
     Filters books by whether they have been marked "want to buy."
     */
    private var wishlist: [Book] {
        books.filter { $0.wantToBuy }
    }
}
