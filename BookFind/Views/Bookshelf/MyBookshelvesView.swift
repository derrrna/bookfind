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
    
    // Deleting shelf
    @State private var isConfirmingDelete: Bool = false
    @State private var shelfToDelete: Bookshelf?
    
    // List panel: where the title ends on screen, so the white panel starts under it
    @State private var titleBottom: CGFloat = 0
    
    // 2. DATABASE
    // Bookshelves query
    @Query private var shelves: [Bookshelf]
    
    // 3. ENVIRONMENT
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    
    // 4. VIEW
    var body: some View {
        
        VStack(alignment: .leading, spacing: 0) {
        
            List {
            
                // --- TITLE
                Section {
                    VStack(spacing: 4) {
                        Text("Your \(Text("Bookshelves").bold())")
                            .font(.largeTitle)
                            .foregroundStyle(Color.brandOnSurface)
                        
                        // inflect makes the noun match the count (1 Bookshelf, 2 Bookshelves)
                        Text("^[\(shelves.count) Total Bookshelf](inflect: true)")
                            .font(.subheadline)
                            .foregroundStyle(Color.brandOnSurface.opacity(0.9))
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
                    // gap between the title and the white panel
                    .padding(.bottom, 16)
                    // TITLE BOTTOM: measured in the list's own space, so it already moves with the scroll
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.frame(in: .named("shelfList")).maxY
                    } action: { newBottom in
                        titleBottom = newBottom
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                    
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
                .listRowInsets(.init(top: 16, leading: 24, bottom: 8, trailing: 24))
                .listRowSeparator(.hidden)
                .pickerStyle(.menu)
                .tint(Color.accentColor)
            
                // --- ACTUAL BOOKSHELVES
                Section {
                    ForEach(filteredShelves) { shelf in
                    
                        NavigationLink {
                            BookshelfView(shelf: shelf)
                        } label: {
                            BookshelfCard(shelf: shelf)
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(.init(top: 6, leading: 24, bottom: 6, trailing: 24))
                        .listRowSeparator(.hidden)
                    
                        // deleting bookshelf (opens the alert, nothing is deleted yet)
                        // A plain swipe button, not onDelete, so the row is not removed before the user confirms.
                        .swipeActions(edge: .trailing) {
                            Button {
                                shelfToDelete = shelf
                                isConfirmingDelete = true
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
            
            // LIST PANEL
            // White sheet with rounded top corners that starts under the title and scrolls with it.
            .background(alignment: .top) {
                UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                    // Light: white sheet with a shadow. Dark: same colour as the screen, no shadow.
                    .fill(colorScheme == .dark ? Color.brandBackground : Color(.systemBackground))
                    .shadow(color: .black.opacity(colorScheme == .dark ? 0 : 0.1), radius: 8, y: -2)
                    .padding(.top, max(titleBottom + 12, 0))
                    .ignoresSafeArea(edges: [.top, .bottom])
            }
            .coordinateSpace(.named("shelfList"))
            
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
        }

        // BACKGROUND
        // Also fills behind the navigation bar and status bar, since the bar is transparent.
        // Dark red behind the title in light mode, plain background in dark mode (same as BrandHeader).
        .background(
            (colorScheme == .dark ? Color.brandBackground : Color.brandSurface)
                .ignoresSafeArea()
        )
        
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
        
        // DELETE CONFIRMATION ALERT
        .alert(
            "Delete this bookshelf?",
            isPresented: $isConfirmingDelete,
            presenting: shelfToDelete
        ) { shelf in
            Button("Delete", role: .destructive) {
                deleteShelf(shelf)
            }
            Button("Cancel", role: .cancel) {}
        } message: { _ in
            Text("You cannot reverse this action.")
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
        let redundantBooks = shelf.books.filter { book in
            book.wantToBuy == false && book.shelves.allSatisfy { $0 === shelf }
        }
        
        modelContext.delete(shelf)
        
        for book in redundantBooks {
            modelContext.delete(book)
        }
        
        shelfToDelete = nil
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

        // Dynamic typing - change to VStack if accessibility size
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 12))

        return layout {

            // --- BOOK COVER
            BookCoverView(
                urlString: shelf.books.first?.coverImage,
                aspectRatio: 70.0 / 100.0
            )
            .frame(width: min(coverWidth, 110))

            // --- BOOKSHELF INFORMATION
            //TODO: check text sizing .font(?)
            VStack(alignment: .leading, spacing: 4) {
                Text(shelf.name)
                    .font(.title3.bold())
                    .foregroundStyle(Color.brandOnSurface)
                
                Text("Created \(shelf.createdAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundStyle(Color.brandOnSurface)
                
                // inflect makes the noun match the count (1 book, 2 books)
                Text("^[\(shelf.books.count) book](inflect: true)")
                    .padding(.top, 4)
                    .font(.subheadline)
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
                        // CONTRAST: 54% black keeps white text at 4.5:1 or more, even on a pure white cover
                        .overlay(Color.black.opacity(0.54))
                } placeholder: {
                    // same as the no-cover background, so the cream text stays readable while loading
                    Color.brandSurface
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
