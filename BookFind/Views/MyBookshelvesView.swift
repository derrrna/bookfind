//
//  MyBookshelvesView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI
import SwiftData

struct MyBookshelvesView: View {
    
    @State private var searchText = ""
    @State private var sortOption = "Date Created"
    
    // DATABASE
    @Environment(\.modelContext) private var modelContext
    
    // BOOKSHELVES QUERY
    @Query(sort: \Bookshelf.name) private var shelves: [Bookshelf]
    
    // ERROR HANDLING
    
    // PLACEHOLDERS
    private let sortOptions = ["Date Created", "Name", "Book Count"]
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 0) {

        
            HStack {
                Spacer()
                
                // FILTER FOR SORTING
                Picker("Sort", selection: $sortOption) {
                    ForEach(sortOptions, id: \.self) { option in
                        Text(option)
                    }
                }

            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            
            // BOOKSHELVES
            List {
                ForEach(filteredShelves) { shelf in
                    
                    NavigationLink {
                        BookshelfView(shelf: shelf)
                    } label: {
                        BookshelfCard(shelf: shelf)
                    }
                    .listRowInsets(.init(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    
                }
                // DELETE BOOKSHELF
                .onDelete(perform: deleteShelves)
            }
            .listStyle(.plain)
            .listRowInsets(.init(top: 6, leading: 24, bottom: 6, trailing: 24))
        }
        .background(Color.pageBackground)
        
        // TITLES
        .navigationTitle("My Bookshelves")
        .navigationSubtitle("\(shelves.count) Bookshelves")
        .navigationBarTitleDisplayMode(.large)
        
        // TOOLBAR
        .toolbar {
            
            // ADD BOOKSHELF
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    BookshelfEditorView(shelf: nil)
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search all bookshelves"
        )
    }
    
    /**
     SEARCHBAR SHELVES
     Variable that stores the filtered shelves when the searchbar is used.
     */
    private var filteredShelves: [Bookshelf] {
        
        guard !searchText.isEmpty else { return shelves }
        return shelves.filter { shelf in
            shelf.name.localizedCaseInsensitiveContains(searchText)
        }
        
    }
    
    /**
     DELETE SHELF
     Note: Books that only belong to the shelf that will be deleted, will be removed completely.
     */
    private func deleteShelves(at offsets: IndexSet) {
        for index in offsets {
            
            let shelf = shelves[index]
            
            // Books only on this shelf + user doesn't want to buy get deleted with it
            let redundantBooks = shelf.books.filter { book in
                book.wantToBuy == false && book.shelves.allSatisfy { $0 === shelf }
            }
            
            modelContext.delete(shelf)
            
            for book in redundantBooks {
                modelContext.delete(book)
            }
        }
    }
}


struct BookshelfCard: View {
    
    let shelf: Bookshelf
    
    var body: some View {
        
        HStack(spacing: 12) {
            HStack(spacing: 12) {
                
                // Placeholder for the cover image
                RoundedRectangle(cornerRadius: 4)
                    .fill(.gray.opacity(0.35))
                    .frame(width: 70, height: 100)
                
                VStack(alignment: .leading, spacing: 4) {
                    
                    Text(shelf.name)
                        .font(.headline)
                    Text("Created \(shelf.createdAt.formatted(date: .abbreviated, time: .omitted))")
                    Text("\(shelf.books.count) books")
                        .padding(.top, 4)
                }
                
                Spacer()
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                .gray.opacity(0.15),
                in: RoundedRectangle(cornerRadius: 12)
            )
        }
    }
}

#Preview {
    NavigationStack {
        MyBookshelvesView()
            .modelContainer(for: [Bookshelf.self, Book.self], inMemory: true)
    }
}
