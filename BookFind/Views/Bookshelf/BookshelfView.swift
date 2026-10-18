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
    
    // Removing book
    @State private var isConfirmingRemove: Bool = false
    @State private var bookToRemove: Book?
    
    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    
    // 4. VIEW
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
                        
                            // --- BOOK ROW
                            NavigationLink {
                                BookView(book: book)
                            } label: {
                                BookRowView(book: book)
                            }
                        
                            // --- WANT TO BUY BUTTON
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
                    
                        // removing book (opens the alert, nothing is removed yet)
                        // A plain swipe button, not onDelete, so the row is not removed before the user confirms.
                        .swipeActions(edge: .trailing) {
                            Button {
                                bookToRemove = book
                                isConfirmingRemove = true
                            } label: {
                                Label("Remove", systemImage: "trash")
                            }
                            .tint(Color.red)
                        }
                    
                    }
                    
                // if there are no books on the shelf
                } else {
                    ContentUnavailableView {
                        Label("No Books", systemImage: "tray.fill")
                    } description: {
                        Text("Books you have added will appear here.")
                    }
                }
                
            } header: {
                
                HStack {
                    
                    Text("Books")
                        .foregroundStyle(Color.brandPrimary)
                    
                    Spacer()
                    
                    // --- ADD BOOKS BUTTON
                    NavigationLink {
                        SearchBooksViewModel(shelf: shelf)
                    } label: {
                        // text first, symbol after, in one line
                        Text("Add \(Image(systemName: "plus"))")
                    }
                    .accessibilityLabel("Add books")
                    .buttonBorderShape(.capsule)
                    .buttonStyle(.borderedProminent)
                }
                // header lines up with the card edges instead of the text inside the rows
                .listRowInsets(.horizontal, 0)
                // VERTICAL: gap between the header and the card below it
                .padding(.bottom, ListLayout.headerToListSpacing)
            }
            .headerProminence(.increased)
            // HORIZONTAL: how far the card and header sit from the screen edges
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
            
            // --- RECOMMENDATIONS
            Section {
                
                if shelf.recommendations.isEmpty {
                    ContentUnavailableView {
                        Label("No Recommendations", systemImage: "sparkles")
                    } description: {
                        Text("Generated recommendations will appear here.")
                    }
                }
                else {
                    
                    Text("Recommendation Axis")
                    Text(shelf.recommendationAxis)
                    
                    ForEach(shelf.recommendations) { recommendation in
                        
                        BookRowView(book: recommendation.book)
                        
                    }
                    
                }

            } header: {
                
                HStack {
                    
                    Text("Recommendations")
                        .foregroundStyle(Color.brandPrimary)
                    
                    Spacer()
                    
                    // --- GENERATE RECOMMENDATIONS BUTTON
                    NavigationLink {
                        RecommendationsView(shelf: shelf)
                    } label: {
                        // text first, symbol after, in one line
                        Text("Generate \(Image(systemName: "sparkles"))")
                    }
                    .accessibilityLabel("Generate recommendations")
                    .buttonBorderShape(.capsule)
                    .buttonStyle(.borderedProminent)
                }
                // header lines up with the card edges instead of the text inside the rows
                .listRowInsets(.horizontal, 0)
                // VERTICAL: gap between the header and the card below it
                .padding(.bottom, ListLayout.headerToListSpacing)
            }
            .headerProminence(.increased)
            // HORIZONTAL: how far the card and header sit from the screen edges
            .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
            
        }
        .listSectionSeparator(.hidden)
        
        // VERTICAL: gap above the first section
        .contentMargins(.top, ListLayout.topSpacing, for: .scrollContent)
        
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
                BookshelfEditorView(shelf: shelf)
            }
            .presentationDetents([.fraction(0.3)])
        }
        
        // REMOVE BOOK CONFIRMATION ALERT
        .alert(
            "Remove this book?",
            isPresented: $isConfirmingRemove,
            presenting: bookToRemove
        ) { book in
            Button("Remove", role: .destructive) {
                removeBook(book)
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("If the book is not on another shelf or your wishlist, it will also be deleted.")
        }
        
    }
    
    /**
     REMOVE BOOK
     Removes one book from this shelf, and deletes it if no other shelf or the wishlist still has it.
     */
    private func removeBook(_ book: Book) {
        
        // checked before removing, same as deleting a shelf in MyBookshelvesView
        let isOnlyOnThisShelf = book.shelves.allSatisfy { $0 === shelf }
        
        shelf.books.removeAll { $0.id == book.id }
        
        // Not on any other shelf and not wanted, so nothing points at it
        if isOnlyOnThisShelf && book.wantToBuy == false {
            modelContext.delete(book)
        }
        
        bookToRemove = nil
    }
}
