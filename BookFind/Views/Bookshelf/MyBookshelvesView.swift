//
//  MyBookshelvesView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftData
import SwiftUI

// ENUMS

/**
 The sort options for bookshelves.
 */
enum SortOptions: String, CaseIterable, Identifiable {
    
    case date
    case name
    case bookCount
    
    var id: Self {self}
    
    var title: String {
        switch self {
        case .date:      return "Date Created"
        case .name:      return "Name"
        case .bookCount: return "Book Count"
        }
    }
}

/**
 MyBookshelvesView (homepage).
 */
struct MyBookshelvesView: View {
    
    // 1. STATE VARIABLES
    
    // Filter & Sort
    @State private var searchText: String = ""
    @State private var isSearchPresented: Bool = false
    @State private var sortOption: SortOptions = .date
    
    // Creating shelf
    @State private var isCreatingShelf: Bool = false
    
    // Deleting shelf
    @State private var shelfToDelete: Bookshelf?
    
    // Alert
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var isShowingAlert: Bool = false

    // 2. DATABASE
    // Bookshelves query
    @Query private var shelves: [Bookshelf]

    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    // 4. VIEW
    var body: some View {
        
        List {
                
            // --- FILTER FOR SORTING
            Picker("Sort", selection: $sortOption) {
                ForEach(SortOptions.allCases) { option in
                    Text(option.title)
                        .tag(option)
                        .foregroundStyle(Color.accentColor)
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .labelsHidden()
            .listRowBackground(Color.clear)
            // LANDSCAPE: less space above the picker
            .listRowInsets(.init(top: verticalSizeClass == .compact ? 4 : 16, leading: 24, bottom: verticalSizeClass == .compact ? 4 : 8, trailing: 24))
            .listRowSeparator(.hidden)
            .pickerStyle(.menu)
            .tint(Color.accentColor)
        
            // --- ACTUAL BOOKSHELVES
            Section {
                ForEach(filteredShelves) { shelf in
                
                    NavigationLink {
                        BookshelfView(shelf: shelf)
                    } label: {
                        BookshelfRowView(shelf: shelf)
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(.init(top: 6, leading: 24, bottom: 6, trailing: 24))
                    .listRowSeparator(.hidden)
                
                    // deleting bookshelf (opens the alert, nothing is deleted yet)
                    // A plain swipe button, not onDelete, so the row is not removed before the user confirms.
                    .swipeActions(edge: .trailing) {
                        Button {
                            shelfToDelete = shelf
                            alertTitle = "Delete this bookshelf?"
                            alertMessage = "You cannot reverse this action."
                            isShowingAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .tint(Color.red)
                    }
                }
            }

        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        
        // animation for searching
        .animation(.default, value: filteredShelves.map(\.id))
        
        // -- SEARCH RESULTS OVERLAY: no shelves at all, or no search results
        .overlay {
            if filteredShelves.isEmpty {
                if searchText.isEmpty {
                    ContentUnavailableView(
                        "No Bookshelves",
                        systemImage: "books.vertical",
                        description: Text("Tap + to create your first bookshelf.")
                    )
                } else {
                    ContentUnavailableView.search(text: searchText)
                }
            }
        }
        
        // TITLE, PANEL AND BACKGROUND: shared layout from ListStyles (also used by Wishlist and Bookshops)
        .brandScreenLayout(title: Text("Your \(Text("Bookshelves").bold())"))
        
        // --- TOOLBAR
        .toolbar {
            
            // --- ADD BOOKSHELF BUTTON
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    isCreatingShelf = true
                } label: {
                    Image(systemName: "plus")
                        .foregroundStyle(.white)
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.borderedProminent)
            }
            
            // --- SEARCH TOOL (placement)
            DefaultToolbarItem(kind: .search, placement: .topBarTrailing)
        }
        
        // SEARCHBAR
        // short prompt at accessibility sizes so it does not fill the whole field
        // isPresented: the screen owns whether search is open, so the X can close it
        .searchable(
            text: $searchText,
            isPresented: $isSearchPresented,
            prompt: dynamicTypeSize.isAccessibilitySize ? "Search" : "Search all bookshelves"
        )
        .searchToolbarBehavior(.minimize)
        
        // ACTION SHEET FOR ADDING SHELF
        .sheet(isPresented: $isCreatingShelf) {
            NavigationStack {
                BookshelfEditorView(shelf: nil)
            }
            .presentationDetents([.fraction(0.3)])
        }
        
        // DELETE CONFIRMATION ALERT
        .alert(alertTitle, isPresented: $isShowingAlert) {
            Button("Delete", role: .destructive) {
                if let shelfToDelete {
                    deleteShelf(shelfToDelete)
                }
            }
            Button("Cancel", role: .cancel) {
                shelfToDelete = nil
            }
        } message: {
            Text(alertMessage)
        }
        
    }
    
    /**
     SEARCHBAR SHELVES
     Variable that stores the filtered shelves when the searchbar is used.
     */
    private var filteredShelves: [Bookshelf] {
        
        // sort first and then filter for the search
        let sortedShelves = sortShelves(shelves)
        
        guard !searchText.isEmpty else { return sortedShelves }
        return sortedShelves.filter { shelf in
            shelf.name.localizedCaseInsensitiveContains(searchText)
        }
        
    }
    
    /**
     SORT SHELVES
     Function that sorts the shelves based on the selected sort.
     */
    private func sortShelves(_ list: [Bookshelf]) -> [Bookshelf] {
        switch sortOption {
        case .date:
            return list.sorted { $0.createdAt > $1.createdAt }
        case .name:
            return list.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .bookCount:
            return list.sorted { $0.books.count > $1.books.count }
        }
    }
    
    /**
     DELETE SHELF
     Note: Books that only belong to the shelf that will be deleted will also be removed completely.
     */
    private func deleteShelf(_ shelf: Bookshelf) {
        
        // Books only on this shelf + user doesn't want to buy get deleted with it
        // (removeBook uses the same rule as deleting one book, copied first so the list isn't changed while looping over it)
        let booksOnShelf = shelf.books
        
        for book in booksOnShelf {
            shelf.removeBook(book: book)
        }
        
        modelContext.delete(shelf)
        
        shelfToDelete = nil
    }
}


