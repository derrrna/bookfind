//
//  SearchBooksView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftData
import SwiftUI

struct SearchBooksView: View {

    // The shelf the results get added to
    let shelf: Bookshelf

    @Environment(\.dismiss) private var dismiss

    // DATABASE
    @Environment(\.modelContext) private var modelContext

    // HANDLES THE API
    @State private var viewModel = SearchBooksViewModel()
    
    // ERROR HANDLING
    @State private var isShowingError: Bool = false

    var body: some View {

        List {
            
            // DISPLAYING NO RESULTS
            if viewModel.searchResults.isEmpty && viewModel.isLoading == false {
                
                    Text("Search for a book title to load Google Books results.")
                        .foregroundStyle(.secondary)
                
            }
            
            // DISPLAYING RESULTS
            else {
                
                Section {
                    ForEach(viewModel.searchResults) { result in
                        
                        let isAlreadyOnShelf = shelf.books.contains { $0.represents(result) }
                        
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
        .navigationTitle("Search Books")
        .navigationBarTitleDisplayMode(.inline)

        // Sub-page, so the tab bar is dropped (UI proposal, Navigation & Layout)
        .toolbar(.hidden, for: .tabBar)
        
        // TOOLBAR
        .toolbar {

            // ADD TO SHELF
            ToolbarItem(placement: .confirmationAction) {
                Button("Add (\(viewModel.selectedIDs.count))") {
                    addSelectedBooks()
                }
                .disabled(viewModel.selectedIDs.isEmpty)
                .foregroundStyle(.accent)
            }

            // SEARCH BAR, kept at the bottom and always on screen because
            // search is the point of this page (UI proposal, Search fields).
            ToolbarItem(placement: .bottomBar) {

                HStack(spacing: 8) {

                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)

                    TextField("Search for a book", text: $viewModel.searchText)
                        .textFieldStyle(.plain)
                        .submitLabel(.search)
                        .autocorrectionDisabled()
                        .onSubmit { viewModel.search() }

                    if viewModel.searchText.isEmpty == false {
                        Button {
                            viewModel.searchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Clear search")
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.thinMaterial, in: Capsule())
            }
        }
        .toolbarBackground(.visible, for: .bottomBar)
        
    }
    
    /**
     Adds books to the shelf.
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


/**
 Display of a single book as a search result.
 */
private struct SearchBookRow: View {

    let result: GoogleBookData
    let isSelected: Bool
    let isAlreadyOnShelf: Bool

    private var authorText: String {
        result.authors?.joined(separator: ", ") ?? "Unknown author"
    }

    private var publishDateText: String {
        result.publishDate ?? "Unknown publication date"
    }

    var body: some View {

        HStack(alignment: .top, spacing: 12) {
            
//            BookCoverView()

            VStack(alignment: .leading, spacing: 4) {

                Text(result.title)
                    .font(.headline)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Authors: \(authorText)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text("Published \(publishDateText)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isAlreadyOnShelf {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.green)
            } else {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
            }
        }
    }
}
