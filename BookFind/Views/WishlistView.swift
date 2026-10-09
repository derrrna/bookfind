//
//  WishlistView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI
import SwiftData

struct WishlistView: View {
    
    // DATABASE
    @Environment(\.modelContext) private var modelContext
    
    // BOOKS QUERY
    @Query(sort: \Book.title) private var books: [Book]
    
    var body: some View {
        
        VStack(spacing: 0) {
            
            // HEADER
            BrandHeader(title: "Wishlist", subtitle: "\(wishlist.count) Books")
            
            List {
                
                ForEach(wishlist) { book in

                    NavigationLink {
                        BookView(book: book)
                    } label: {
                        BookRowView(book: book)
                    }
                    // ADD/REMOVE TO WISHLIST
                    .swipeActions(edge: .leading) {
                        Button {
                            book.wantToBuy.toggle()
                        } label: {
                            Label("Remove", systemImage: "star.slash")
                        }
                        .tint(Color.accentColor)
                    }
                }
                
            }
            .scrollContentBackground(.hidden)
            .background(Color.brandBackground)
        }
    }
    
    /**
     Filters books by whether they have been marked "want to buy."
     */
    private var wishlist: [Book] {
        books.filter { $0.wantToBuy }
    }
    
}
