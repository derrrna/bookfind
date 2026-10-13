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

    // DYNAMIC TYPE: Header button icons resize with the user's preferred text size.
    @ScaledMetric(relativeTo: .headline) private var headerButtonSize: CGFloat = 22
    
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
                
                // If there are books on the shelf
                if !shelf.books.isEmpty {
                    ForEach(shelf.books) { book in
                        NavigationLink {
                            BookView(book: book)
                        } label: {
                            BookRowView(book: book)
                        }
                        
                        // ADDING BOOK TO WISHLIST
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
                    // REMOVE BOOK
                    .onDelete(perform: removeBooks)
                    
                // If there are no books on the shelf
                } else {
                    Text("This bookshelf has no books. Add + books to your shelf.")
                        .foregroundStyle(.secondary)
                }
                
                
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
                            .frame(width: headerButtonSize, height: headerButtonSize)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle)
                    
                    
                }
            }
            .headerProminence(.increased)
            
            //TODO: RECCOMMENDATIONS
            Section {
                
                Text("This bookshelf has no reccomendations. Click to generate reccomendations.")
                    .foregroundStyle(.secondary)
                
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
                            .frame(width: headerButtonSize, height: headerButtonSize)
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
