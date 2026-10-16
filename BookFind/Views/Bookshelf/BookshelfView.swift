//
//  BookshelfView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftData
import SwiftUI

/**
 BookshelfView (a single bookshelf and its books).
 */
struct BookshelfView: View {
    
    // 1. INPUT
    let shelf: Bookshelf
    
    // 2. STATE VARIABLES
    
    // Editing shelf
    @State private var isEditingShelf: Bool = false
    
    // Error handling
    
    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    
    // 4. DYNAMIC TYPE
    // Header button icons resize relative to headline size.
    @ScaledMetric(relativeTo: .headline) private var headerButtonSize: CGFloat = 22
    
    // 5. VIEW
    var body: some View {
        
        List {
            
            // --- NAME
            Section {
                Text(shelf.name)
                    .font(.largeTitle.bold())
                    .frame(maxWidth: .infinity, alignment: .center)
                    .foregroundStyle(Color.brandPrimary)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            
            // --- BOOKS
            Section {
                
                // if there are books on the shelf
                if !shelf.books.isEmpty {
                    
                    ForEach(shelf.books) { book in
                        
                        HStack(spacing: 12) {
                            
                            // --- REMOVE BOOK BUTTON
                            Button(role: .destructive) {
                                removeBook(book)
                            } label: {
                                Image(systemName: "minus.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(.red)
                            }
                            .buttonStyle(.borderless)
                            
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
                                book.wantToBuy.toggle()
                            } label: {
                                Image(systemName: book.wantToBuy ? "star.fill" : "star")
                                    .foregroundStyle(Color.accentColor)
                                    .frame(width: 44, height: 44)
                            }
                            .accessibilityLabel(book.wantToBuy ? "Remove from wishlist" : "Add to wishlist")
                            .buttonStyle(.borderless)
                        }
                        
                        // adding book to wishlist
                        .swipeActions(edge: .leading) {
                            Button {
                                book.wantToBuy.toggle()
                            } label: {
                                Label(
                                    book.wantToBuy ? "Remove" : "Want to Buy",
                                    systemImage: book.wantToBuy ? "star.slash" : "star"
                                )
                            }
                            .tint(Color.accentColor)
                        }
                        
                    }
                    // removing book by swiping
                    .onDelete(perform: removeBooks)
                    
                // if there are no books on the shelf
                } else {
                    
                    Text("This bookshelf has no books. Add + books to your shelf.")
                        .foregroundStyle(Color.brandSecondaryText)
                }
                
            } header: {
                
                HStack {
                    
                    Text("Books")
                        .foregroundStyle(Color.brandPrimary)
                    
                    Spacer()
                    
                    // --- ADD BOOKS BUTTON
                    NavigationLink {
                        SearchBooksView(shelf: shelf)
                    } label: {
                        Image(systemName: "plus")
                            .frame(width: headerButtonSize, height: headerButtonSize)
                    }
                    .buttonBorderShape(.circle)
                    .buttonStyle(.borderedProminent)
                }
            }
            .headerProminence(.increased)
            
            // --- RECOMMENDATIONS
            Section {
                
                Text("This bookshelf has no recommendations. Click to generate recommendations.")
                    .foregroundStyle(Color.brandSecondaryText)
                
            } header: {
                
                HStack {
                    
                    Text("Recommendations")
                        .foregroundStyle(Color.brandPrimary)
                    
                    Spacer()
                    
                    // --- GENERATE RECOMMENDATIONS BUTTON
                    NavigationLink {
                        //TODO: Add the recommendations page
                    } label: {
                        Image(systemName: "sparkles")
                            .frame(width: headerButtonSize, height: headerButtonSize)
                    }
                    .buttonBorderShape(.circle)
                    .buttonStyle(.borderedProminent)
                }
            }
            .headerProminence(.increased)
            
        }
        .listSectionSeparator(.hidden)
        
        // BACKGROUND
        .background(Color.brandBackground)
        .scrollContentBackground(.hidden)
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("View Bookshelf")
        
        // --- TOOLBAR
        .toolbar {
            
            // --- EDIT BOOKSHELF BUTTON
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isEditingShelf = true
                } label: {
                    Image(systemName: "square.and.pencil")
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.borderedProminent)
            }
        }
        
        // ACTION SHEET FOR EDITING SHELF
        .sheet(isPresented: $isEditingShelf) {
            NavigationStack {
                BookshelfEditorView(shelf: shelf, bookshelfName: shelf.name)
            }
            .presentationDetents([.fraction(0.3)])
        }
        
    }
    
    //TODO: why is there two
    /**
     REMOVE BOOK
     Removes one book from this shelf, and from the store if nothing else points at it.
     */
    func removeBook(_ book: Book) {
        
        guard let index = shelf.books.firstIndex(where: { $0.id == book.id }) else { return }
        removeBooks(at: IndexSet(integer: index))
    }
    
    /**
     REMOVE BOOKS
     Removes books at the given offsets, and from the store if nothing else points at them.
     */
    func removeBooks(at offsets: IndexSet) {
        
        for index in offsets {
            
            let book = shelf.books[index]
            shelf.books.remove(at: index)
            
            // Not on any other shelf and not wanted, so nothing points at it
            if book.shelves.isEmpty && book.wantToBuy == false {
                modelContext.delete(book)
            }
        }
    }
}
