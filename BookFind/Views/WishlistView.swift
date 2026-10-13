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

                Section {

                ForEach(wishlist) { book in

                    HStack(spacing: 12) {

                        NavigationLink {
                            BookView(book: book)
                        } label: {
                            BookRowView(book: book)
                        }

                        // WANT TO BUY, visible equivalent of the swipe action.
                        // Shape changes as well as colour, so colour is not
                        // the only indicator.
                        Button {
                            book.wantToBuy.toggle()
                        } label: {
                            Image(systemName: book.wantToBuy ? "star.fill" : "star")
                                .foregroundStyle(Color.accentColor)
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel(book.wantToBuy ? "Remove from wishlist" : "Add to wishlist")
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

                } header: {

                    Text("Books")
                        .foregroundStyle(Color.brandPrimary)
                }
                .headerProminence(.increased)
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
