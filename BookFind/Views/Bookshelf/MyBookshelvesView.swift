//
//  MyBookshelvesView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI
import SwiftData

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
    
    // FILTER + SORT
    @State private var searchText: String = ""
    @State private var sortOption: SortOptions = .date
    
    // DATABASE
    @Environment(\.modelContext) private var modelContext
    
    // BOOKSHELVES QUERY
    @Query(sort: \Bookshelf.name) private var shelves: [Bookshelf]
    
    // CREATING SHELF
    @State private var isCreatingShelf: Bool = false
    
    // TODO: ERROR HANDLING
    @Environment(\.dismiss) var dismiss
    
    init() {
        NavigationBarTheme.apply()
    }
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 0) {
            
            if searchText.isEmpty {
                HStack {
                    Spacer()
                    
                    // FILTER FOR SORTING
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
                    }
                    
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.white)
            }
            
            // BOOKSHELVES
            List {
                
                ForEach(filteredShelves) { shelf in
                    
                    NavigationLink {
                        BookshelfView(shelf: shelf)
                    } label: {
                        BookshelfCard(shelf: shelf)
                    }
                    .listRowInsets(.init(top: 6, leading: 24, bottom: 6, trailing: 24))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    
                }
                // DELETE BOOKSHELF
                .onDelete(perform: deleteShelves)
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .padding(.vertical, 12)
            .background(Color.brandBackground)
        }
        
        // TITLES
        .navigationTitle("My Bookshelves")
        .navigationSubtitle("\(shelves.count) Total Bookshelves")
        .navigationBarTitleDisplayMode(.large)
        
        // TOOLBAR
        .toolbar {
            
            // ADD BOOKSHELF
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isCreatingShelf = true
                } label: {
                    Image(systemName: "plus")
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.circle)
                
            }
        }
        
        // SEARCHBAR
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search all bookshelves"
        )
        
        // ACTION SHEET FOR ADDING SHELF
        .sheet(isPresented: $isCreatingShelf) {
            NavigationStack {
                BookshelfEditorView(shelf: nil)
            }
            .presentationDetents([.medium])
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
     Note: Books that only belong to the shelf that will be deleted, will be removed completely.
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

/**
 Represents what a single bookshelf looks like on the list.
 */
struct BookshelfCard: View {

    let shelf: Bookshelf

    // Cover image for the bookshelf. Will grab the first book.
    private var coverURL: URL? {
        guard let cover = shelf.books.first?.coverImage else { return nil }
        return URL(string: cover)
    }

    var body: some View {

        HStack(spacing: 12) {

            // TODO: COVER, extract because BookView also uses it.
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(.gray.opacity(0.35))

                if let coverURL {
                    AsyncImage(url: coverURL) { phase in
                        switch phase {
                        case let .success(image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .empty:
                            ProgressView()
                        default:
                            EmptyView()
                        }
                    }
                }
            }
            .frame(width: 70, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 4))

            // BOOKSHELF INFORMATION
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
            } else {
                Color.gray.opacity(0.15)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        MyBookshelvesView()
            .modelContainer(for: [Bookshelf.self, Book.self], inMemory: true)
    }
}
