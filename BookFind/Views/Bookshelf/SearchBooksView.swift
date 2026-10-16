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
    
    // Handles the API
    @State private var viewModel = SearchBooksViewModel()
    
    // Error handling
    @State private var isShowingError: Bool = false
    
    // 3. ENVIRONMENT
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    // 4. VIEW
    var body: some View {
        
        List {
            
            // --- NO RESULTS
            if viewModel.searchResults.isEmpty && viewModel.isLoading == false {
                
                Text("Search for a book title to load Google Books results.")
                    .foregroundStyle(Color.brandSecondaryText)
                
            }
            
            // --- RESULTS
            else {
                
                Section {
                    ForEach(viewModel.searchResults) { result in
                        
                        let isAlreadyOnShelf = shelf.books.contains { $0.represents(result) }
                        
                        // --- SEARCH RESULT ROW
                        Button {
                            viewModel.toggleSelection(for: result)
                        } label: {
                            SearchBookRow(
                                result: result,
                                isSelected: viewModel.selectedIDs.contains(result.id),
                                isAlreadyOnShelf: isAlreadyOnShelf
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(isAlreadyOnShelf)
                    }
                    
                } header: {
                    
                    Text("Available Books")
                        .foregroundStyle(Color.brandPrimary)
                }
                .headerProminence(.increased)
            }
            
        }
        
        // ERROR ALERT
        .alert("Search Failed", isPresented: $isShowingError) {
            Button("OK", role: .cancel) {
                isShowingError = false
            }
        } message: {
            
            //TODO: fix this part
            Text("TODO error")
            
        }
        
        // BACKGROUND
        .background(Color.brandBackground)
        .scrollContentBackground(.hidden)
        
        // PROGRESS INDICATOR WHILE API LOADING
        .overlay {
            if viewModel.isLoading && viewModel.searchResults.isEmpty {
                ProgressView("Loading books...")
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        
        // TITLES
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle("Search Books")
        
        // HIDE THE TAB BAR ON THIS PAGE
        // Sub-page, so the tab bar is dropped (UI proposal, Navigation & Layout)
        .toolbar(.hidden, for: .tabBar)
        
        // --- TOOLBAR
        .toolbar {
            
            // --- ADD TO SHELF BUTTON
            ToolbarItem(placement: .confirmationAction) {
                Button("Add (\(viewModel.selectedIDs.count))") {
                    addSelectedBooks()
                }
                .buttonBorderShape(.capsule)
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.selectedIDs.isEmpty)
            }
            
        }
        
        // SEARCH BAR
        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search for a book"
        )
        
        // SEARCH SUBMIT
        .onSubmit(of: .search) {
            viewModel.search()
        }
        
    }
    
    /**
     ADD SELECTED BOOKS
     Adds the selected results to the shelf, skipping any already on it.
     */
    private func addSelectedBooks() {
        
        for result in viewModel.selectedBooks
        where shelf.books.contains(where: { $0.represents(result) }) == false {
            
            let book = Book(googleBookData: result)
            modelContext.insert(book)
            shelf.books.append(book)
        }
        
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
    
    var body: some View {
        
        HStack(alignment: .top, spacing: 12) {
            
//            BookCoverView()
            
            // --- BOOK DETAILS
            VStack(alignment: .leading, spacing: 4) {
                
                Text(result.title)
                    .font(.headline)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text("Authors: \(authorText)")
                    .font(.subheadline)
                    .foregroundStyle(Color.brandSecondaryText)
                
                Text("Published \(publishDateText)")
                    .font(.subheadline)
                    .foregroundStyle(Color.brandSecondaryText)
            }
            
            Spacer()
            
            // --- SELECTION ICON
            if isAlreadyOnShelf {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.green)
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
