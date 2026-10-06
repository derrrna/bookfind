//
//  BookshelfView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI
import SwiftData

struct BookshelfView: View {

    let shelf: Bookshelf

    // DATABASE
    @Environment(\.modelContext) private var modelContext
    
    // EDITING SHELF
    @State private var isEditingShelf: Bool = false
    
    // ERROR HANDLING

    var body: some View {
        
        List {
            
            // NAME
            Section {
                Text(shelf.name)
                    .font(.largeTitle.bold())
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .foregroundStyle(Color.brandPrimary)
            }
            
            // BOOKS
            Section {
                
                ForEach(shelf.books) { book in
                    NavigationLink {
                        BookView(book: book)
                    } label: {
                        
                        HStack(spacing: 12) {
                            
                            // BOOK COVER
                            BookCover(
                                urlString: book.coverImage,
                                width: 40,
                                height: 60
                            )
                            
                            // BOOK TITLE + AUTHOR
                            VStack(alignment: .leading, spacing: 4) {
                                Text(book.title.capitalized)
                                    .font(.headline)
                                if let authors = book.authors, authors.isEmpty == false {
                                    Text(authors.joined(separator: ", ").capitalized)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    
                                }
                            }
                            
                            // (i) ICON
                            Spacer()
                            Image(systemName: "info.circle")
                                .foregroundStyle(Color.accentColor)
                        }
                    
                        
                    }
            
                }
                // REMOVE BOOK
                .onDelete(perform: removeBooks)
                
            } header: {
                HStack {
                    
                    Text("Books")
                        .foregroundStyle(Color.brandPrimary)
                    
                    Spacer()
                    
                    // ADD BOOKS
                    NavigationLink {
                        SearchBooksView(shelf: shelf)
                    } label: {
                        Image(systemName: "plus")
                            .frame(width: 22, height: 22)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle)
                    
                    
                }
            }
            .headerProminence(.increased)
            
            //TODO: RECCOMMENDATIONS
            Section {
                
            } header: {
                HStack {
                    
                    Text("Reccommendations")
                        .foregroundStyle(Color.brandPrimary)
                    
                    Spacer()
                    
                    // GENERATE RECCOMENDATIONS
                    NavigationLink{
                        //TODO: Add the reccomendations page
                    } label: {
                        Image(systemName: "sparkles")
                            .frame(width: 22, height: 22)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle)
                
                }
            }
            .headerProminence(.increased)
            
        }
        .listSectionSeparator(.hidden)
        
        .background(Color.brandBackground)
        .scrollContentBackground(.hidden)
        
        // TITLES
        .navigationTitle("View Bookshelf")
        .navigationBarTitleDisplayMode(.inline)
        
        // TOOLBAR
        .toolbar {
            
            // Edit Button
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isEditingShelf = true
                } label: {
                    Image(systemName: "square.and.pencil")
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.circle)
                
            }
        }
        
        // ACTION SHEET - EDIT BOOKSHELF
        .sheet(isPresented: $isEditingShelf) {
            NavigationStack {
                BookshelfEditorView(bookshelfName: shelf.name, shelf: shelf)
            }
            .presentationDetents([.fraction(0.3)])
        }
        
    }
    
    /**
     REMOVE BOOKSHELF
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
