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
            }
            
            // BOOKS
            Section {
                
                ForEach(shelf.books) { book in
                    NavigationLink {
                        BookView(book: book)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(book.title)
                                .font(.headline)
                            if let authors = book.authors, authors.isEmpty == false {
                                Text(authors.joined(separator: ", "))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                // REMOVE BOOK
                .onDelete(perform: removeBooks)
                
            } header: {
                HStack {
                    
                    Text("Books")
                    Spacer()
                    NavigationLink {
                        SearchBooksView(shelf: shelf)
                    } label: {
                        Image(systemName: "plus")
                    }
                    
                }
            }
            .headerProminence(.increased)
            
            //TODO: RECCOMENDATIONS
            Section {
                
            } header: {
                HStack {
                    
                    Text("Reccommendations")
                    Spacer()
                    Button("", systemImage: "wand.and.stars"){}
                    
                }
            }
            .headerProminence(.increased)
            
        }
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
                
            }
        }
        
        // ACTION SHEET - EDIT BOOKSHELF
        .sheet(isPresented: $isEditingShelf) {
            NavigationStack {
                BookshelfEditorView(shelf: shelf, bookshelfName: shelf.name)
            }
            .presentationDetents([.medium])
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
