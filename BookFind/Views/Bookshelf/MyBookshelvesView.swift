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
    @State private var sortOption: SortOptions = .date
    
    // Creating shelf
    @State private var isCreatingShelf: Bool = false
    
    // 2. DATABASE
    // Bookshelves query
    @Query(sort: \Bookshelf.name) private var shelves: [Bookshelf]
    
    
    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    init() {
        NavigationBarTheme.apply()
    }
    
    // 4. VIEW
    var body: some View {
        
        VStack(alignment: .leading, spacing: 0) {
            
            // --- HEADER
            BrandHeader(
                title: "My Bookshelves",
                subtitle: "\(shelves.count) Total Bookshelves"
            )
        
            List {
                    
                // --- FILTER FOR SORTING
                Menu {
                    Picker("Sort", selection: $sortOption) {
                        ForEach(SortOptions.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(sortOption.title)
                            .fontWeight(.semibold)
                        Image(systemName: "chevron.up.chevron.down")
                    }
                    .foregroundStyle(Color.accentColor)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(.init(top: 16, leading: 24, bottom: 8, trailing: 24))
                .listRowSeparator(.hidden)
            
                // --- ACTUAL BOOKSHELVES
                if filteredShelves.isEmpty {
                
                    Text("No bookshelves named \(searchText)")
                    
                } else {
                    
                    ForEach(filteredShelves) { shelf in
                        
                        NavigationLink {
                            BookshelfView(shelf: shelf)
                        } label: {
                            BookshelfCard(shelf: shelf)
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(.init(top: 6, leading: 24, bottom: 6, trailing: 24))
                        .listRowSeparator(.hidden)
                        
                        // animation for searching
                        .transition(.opacity.combined(with: .move(edge: .leading)))
                        
                    }
                    // deleting bookshelf
                    .onDelete(perform: deleteShelves)
                }

            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.brandBackground)
            
            // animation for searching
            .animation(.default, value: filteredShelves.map(\.id))
        }
        
        // --- TOOLBAR
        .toolbar {
            
            // --- ADD BOOKSHELF BUTTON
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    isCreatingShelf = true
                } label: {
                    Image(systemName: "plus")
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.borderedProminent)
                .foregroundStyle(.white)
            }
            
            // --- SEARCH TOOL (placement)
            DefaultToolbarItem(kind: .search, placement: .topBarTrailing)
        }
        
        // SEARCHBAR
        .searchable(
            text: $searchText,
            prompt: "Search all bookshelves"
        )
        .searchToolbarBehavior(.minimize)
        
        // ACTION SHEET FOR ADDING SHELF
        .sheet(isPresented: $isCreatingShelf) {
            NavigationStack {
                BookshelfEditorView(shelf: nil)
            }
            .presentationDetents([.fraction(0.3)])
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
    private func deleteShelves(at offsets: IndexSet) {
        for index in offsets {
            
            let shelf = filteredShelves[index]
            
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

// ADDITIONAL

/**
 BOOKSHELF CARD
 Represents what a single bookshelf looks like on the list.
 */
struct BookshelfCard: View {

    // INPUT
    let shelf: Bookshelf
    
    // ENVIRONMENT
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    // DYNAMIC TYPE
    // Cover resizes relative to headline size.
    @ScaledMetric(relativeTo: .headline) private var coverWidth: CGFloat = 70

    var body: some View {

        //DYNAMIC TYPING
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))

        return layout {

            // --- BOOK COVER
            BookCoverView(
                urlString: shelf.books.first?.coverImage,
                width: min(coverWidth, 110),
                height: min(coverWidth, 110) * 100 / 70
            )

            // --- BOOKSHELF INFORMATION
            VStack(alignment: .leading, spacing: 4) {
                Text(shelf.name.capitalized)
                    .font(.headline)
                    .foregroundStyle(Color.brandOnSurface)
                
                Text("Created \(shelf.createdAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(Color.brandOnSurface)
                
                Text("\(shelf.books.count) books")
                    .padding(.top, 4)
                    .font(.caption2)
                    .foregroundStyle(Color.brandOnSurface)
            }
            //DYNAMIC TYPING
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        
        // THE BLURRED BACKGROUND
        .background {
            if let coverURL {
                AsyncImage(url: coverURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.15)
                }
                .scaleEffect(1.4)
                .blur(radius: 25)
                .shadow(radius: 4, y: 3)
            } else {
                Color.brandSurface
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    /**
     COVER URL
     This grabs the cover image of the first book in the bookshelf.
     */
    private var coverURL: URL? {
        guard let cover = shelf.books.first?.coverImage else { return nil }
        return URL(string: cover)
    }
}
