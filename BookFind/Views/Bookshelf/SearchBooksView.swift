//
//  SearchBooksView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftData
import SwiftUI

/**
 SearchBooksView (searching Google Books and adding results to a shelf).
 */
struct SearchBooksView: View {
    
    // 1. INPUT
    // The shelf the results get added to
    let shelf: Bookshelf
    
    // 2. STATE VARIABLES
    
    // Search
    @State private var searchText: String = ""
    @State private var searchResults: [GoogleBookData] = []
    @State private var isLoading: Bool = false
    @State private var searchTask: Task<Void, Never>?
    
    // Selection
    // Selected books are stored in full (not just their IDs), so they survive a new search
    @State private var selectedBooks: [GoogleBookData] = []
    @State private var isShowingSelectedSheet: Bool = true
    @State private var sheetDetent: PresentationDetent = Self.collapsedSheetDetent
    
    // Error handling
    @State private var didSearchFail: Bool = false
    
    // Google Books search
    private let bookSearch = BookSearch()
    
    // 3. ENVIRONMENT
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    // 4. CONSTANTS
    
    // Sheet
    // smallest sheet height, the strip that sits at the bottom
    private static let collapsedSheetDetent: PresentationDetent = .height(100)
    
    // 5. VIEW
    var body: some View {
        
        List {
            
            // --- NO RESULTS
            if searchResults.isEmpty && isLoading == false {
                
                Group {
                    // the search itself failed (no connection, API key or Google Books problem)
                    if didSearchFail {
                        ContentUnavailableView(
                            "Couldn't Load Books",
                            systemImage: "exclamationmark.triangle",
                            description: Text("Something went wrong while contacting Google Books. Try searching again.")
                        )
                    // nothing typed yet
                    } else if searchText.isEmpty {
                        ContentUnavailableView(
                            "Start Searching",
                            systemImage: "magnifyingglass",
                            description: Text("Search for a book title to load Google Books results.")
                        )
                    // something typed, but no results
                    } else {
                        ContentUnavailableView.search(text: searchText)
                    }
                }
                // clear row, so the empty state sits on the page background, not a white card
                .listRowBackground(Color.clear)

            }
            
            // --- AVAILABLE BOOKS
            else {
                
                Section {
                    ForEach(availableResults) { result in
                        resultRow(for: result, isSelected: false)
                    }
                } header: {
                    Text("Search Results")
                        .foregroundStyle(Color.brandPrimary)
                        // header lines up with the card edges instead of the text inside the rows
                        .listRowInsets(.horizontal, 0)
                        .padding(.bottom, ListLayout.headerToListSpacing)
                }
                .headerProminence(.increased)
                .listSectionMargins(.horizontal, ListLayout.sectionSideMargin)
            }
            
        }
        
        // animates selected books fading out of Available
        .animation(.default, value: selectedBooks)
        
        // VERTICAL: gap between the navigation bar and the first section
        .contentMargins(.top, ListLayout.topSpacing, for: .scrollContent)
        
        // BACKGROUND
        .background(Color.brandBackground)
        .scrollContentBackground(.hidden)
        
        // PROGRESS INDICATOR WHILE API LOADING
        .overlay {
            if isLoading && searchResults.isEmpty {
                ProgressView("Loading books...")
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Search Books")
        
        // HIDE THE TAB BAR ON THIS PAGE
        .toolbar(.hidden, for: .tabBar)
        
        // --- TOOLBAR
        .toolbar {
            
            // --- SEARCH TOOL (placement)
            // same as MyBookshelvesView: search sits top right as a button
            DefaultToolbarItem(kind: .search, placement: .topBarTrailing)
        }
        
        // SEARCH BAR
        .searchable(
            text: $searchText,
            prompt: "Search for a book"
        )
        .searchToolbarBehavior(.minimize)
        
        // SEARCH SUBMIT
        .onSubmit(of: .search) {
            search()
        }
        
        // SELECTED BOOKS SHEET
        // Stays at the bottom and pulls up (like Apple Maps), the page behind stays usable.
        .sheet(isPresented: $isShowingSelectedSheet) {
            selectedBooksSheet
                .interactiveDismissDisabled()
                .presentationBackgroundInteraction(.enabled(upThrough: .medium))
                .presentationDetents([Self.collapsedSheetDetent, .medium, .large], selection: $sheetDetent)
        }
        
    }
    
    /**
     SELECTED BOOKS SHEET
     The pull-up sheet: the Add button, then the selected books. Tapping a book here unselects it.
     */
    private var selectedBooksSheet: some View {
    
        NavigationStack {
            
            List {
                
                // --- NO SELECTED BOOKS
                if selectedBooks.isEmpty {
                    ContentUnavailableView(
                        "No Books Selected",
                        systemImage: "checkmark.circle",
                        description: Text("Tap a search result to select it.")
                    )
                    .listRowBackground(Color.clear)
                    
                // --- SELECTED BOOKS
                } else {
                    ForEach(selectedBooks) { result in
                        resultRow(for: result, isSelected: true)
                    }
                }
            }
            .animation(.default, value: selectedBooks)
            
            // TITLE
            .navigationBarTitleDisplayMode(.inline)
            
            // TOOLBAR BACKGROUND
            .toolbarBackground(.background, for: .navigationBar)
            
            // --- TOOLBAR
            .toolbar {
                
                // --- TITLE
                // Drawn here so it is not the brand band's cream text.
                ToolbarItem(placement: .principal) {
                    Text("Selected Books")
                        .font(.headline)
                        .foregroundStyle(Color.brandPrimary)
                }
                
                // --- ADD TO SHELF BUTTON
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add (\(selectedBooks.count))") {
                        addSelectedBooks()
                    }
                    .buttonBorderShape(.capsule)
                    .buttonStyle(.borderedProminent)
                    // DISABLED: nothing selected, or more selected than the shelf has room for
                    .disabled(selectedBooks.isEmpty || selectedBooks.count > shelf.capacityLeft)
                }
                
                // --- COLLAPSE BUTTON
                // shrinks the sheet back to the bottom strip, a shortcut for dragging it down
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        sheetDetent = Self.collapsedSheetDetent
                    } label: {
                        Image(systemName: "chevron.down")
                    }
                    .accessibilityLabel("Collapse")
                }
            }
        }
    }
    
    /**
     AVAILABLE RESULTS
     Current results that have not been selected yet.
     */
    private var availableResults: [GoogleBookData] {
        searchResults.filter { result in
            selectedBooks.contains(where: { $0.id == result.id }) == false
        }
    }
    
    /**
     RESULT ROW
     One tappable search result. Tapping selects it, or unselects it if it is already selected.
     */
    private func resultRow(for result: GoogleBookData, isSelected: Bool) -> some View {
        
        let isAlreadyOnShelf = shelf.containsBook(matching: result)
        
        return Button {
            toggleSelection(for: result)
        } label: {
            SearchBookRow(
                result: result,
                isSelected: isSelected,
                isAlreadyOnShelf: isAlreadyOnShelf
            )
        }
        .buttonStyle(.plain)
        .disabled(isAlreadyOnShelf)
    }
    
    /**
     TOGGLE SELECTION
     Selects a book, or unselects it if it is already selected.
     */
    private func toggleSelection(for book: GoogleBookData) {
        if let index = selectedBooks.firstIndex(where: { $0.id == book.id }) {
            selectedBooks.remove(at: index)
        } else {
            selectedBooks.append(book)
        }
    }
    
    /**
     SEARCH
     Cancels any search in progress, then searches Google Books for the typed title.
     Selected books are kept.
     */
    private func search() {
        
        searchTask?.cancel()
        searchResults.removeAll()
        didSearchFail = false
        
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard query.isEmpty == false else {
            isLoading = false
            return
        }
        
        isLoading = true
        
        searchTask = Task {
            defer {
                if Task.isCancelled == false {
                    isLoading = false
                }
            }
            
            do {
                searchResults = try await bookSearch.requestBooks(named: query)
            } catch is CancellationError {
                return
            } catch {
                // shown on screen as the error state, the detail is printed for debugging
                didSearchFail = true
                print("search failed:", error.localizedDescription)
            }
        }
    }
    
    /**
     ADD SELECTED BOOKS
     Adds the selected results to the shelf, skipping any already on it.
     */
    private func addSelectedBooks() {
        
        for result in selectedBooks
        where shelf.containsBook(matching: result) == false {
            
            let book = Book(googleBookData: result)
            
            // only saved if the shelf had room (Add is disabled when the selection doesn't fit)
            if shelf.addBook(book: book) {
                modelContext.insert(book)
            }
        }
        
        leavePage()
    }
    
    /**
     LEAVE PAGE
     Closes the selected books sheet first, then goes back to the bookshelf.
     */
    private func leavePage() {
        isShowingSelectedSheet = false
        dismiss()
    }
}

// ADDITIONAL


/**
 Display of a single book as a search result.
 */
private struct SearchBookRow: View {
    
    // INPUT
    let result: GoogleBookData
    let isSelected: Bool
    let isAlreadyOnShelf: Bool
    
    // ENVIRONMENT
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    // DYNAMIC TYPE
    // Cover starts at 40 and scales relative to headline size, same as BookRowView.
    @ScaledMetric(relativeTo: .headline) private var coverWidth: CGFloat = 40
    
    var body: some View {
        
        //DYNAMIC TYPING
        // At accessibility sizes the cover, details and icon stack instead of sharing a line, same as BookRowView.
        let layout = AnyLayout.adaptive(
            isVertical: dynamicTypeSize.isAccessibilitySize,
            horizontal: HStackLayout(alignment: .top, spacing: 12)
        )
        
        return layout {
            
            // --- BOOK COVER
            // same size as the rows in BookshelfView (BookRowView)
            BookCoverView(urlString: result.coverImage)
                .frame(width: min(coverWidth, 72))
            
            // --- BOOK DETAILS
            VStack(alignment: .leading, spacing: 4) {
                
                Text(result.title)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text("Authors: \(authorText)")
                    .font(.subheadline)
                    .foregroundStyle(Color.brandSecondaryText)
                
                Text("Published \(publishDateText)")
                    .font(.subheadline)
                    .foregroundStyle(Color.brandSecondaryText)
            }
            //DYNAMIC TYPING
            // Takes the leftover width instead of a Spacer, so the same children work in a row and in a column.
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // --- SELECTION ICON
            if isAlreadyOnShelf {
                // greyed out like a disabled button, since it can't be selected again
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.tertiary)
            } else {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.accentColor : Color.brandSecondaryText)
            }
        }
    }
    
    /**
     AUTHOR TEXT
     Authors joined into one line, or a fallback if there are none.
     */
    private var authorText: String {
        result.authors?.joined(separator: ", ") ?? "Unknown author"
    }
    
    /**
     PUBLISH DATE TEXT
     Publish date, or a fallback if there is none.
     */
    private var publishDateText: String {
        result.publishDate ?? "Unknown publication date"
    }
}
