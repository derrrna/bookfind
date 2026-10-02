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

    var body: some View {

        List {
            
            if viewModel.searchResults.isEmpty && viewModel.isLoading == false {
                Section {
                    Text("Search for a book title to load Google Books results.")
                        .foregroundStyle(.secondary)
                }
            } else {
                Section("Results") {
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
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Section("Error") {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .overlay {
            if viewModel.isLoading && viewModel.searchResults.isEmpty {
                ProgressView("Loading books...")
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .navigationTitle("Search Books")
        .navigationBarTitleDisplayMode(.inline)

        .searchable(
            text: $viewModel.searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search books"
        )
        .searchPresentationToolbarBehavior(.avoidHidingContent)

        .onSubmit(of: .search) {
            viewModel.search()
        }
        .toolbar {

            // ADD TO SHELF
            ToolbarItem(placement: .confirmationAction) {
                Button("Add (\(viewModel.selectedIDs.count))") {
                    addSelectedBooks()
                }
                .disabled(viewModel.selectedIDs.isEmpty)
            }
        }
    }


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

            VStack(alignment: .leading, spacing: 4) {

                Text(result.title)
                    .font(.headline)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Text(authorText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(publishDateText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if isAlreadyOnShelf {
                    Text("Already on this shelf")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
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
