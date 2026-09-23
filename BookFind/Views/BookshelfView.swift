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

    var body: some View {

        List {

            Section {
                Text(shelf.name)
                    .font(.largeTitle.bold())
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }

            Section {

                ForEach(shelf.books) { book in
                    NavigationLink {
                        BookView(book: book)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(book.title)
                                .font(.headline)
                            if let authors = book.authors, authors.isEmpty == false {
                                Text(authors.joined(separator: ", "))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                // REMOVE BOOK
                .onDelete(perform: removeBooks)

            } header: {
                HStack {

                    Text("Books")
                    Spacer()
                    Button("", systemImage: "plus"){ addPlaceholderBook() }

                }
            }
            // headerProminence applies to the Section, not to the HStack
            // inside the header.
            .headerProminence(.increased)

            Section {


            } header: {
                HStack {

                    Text("Reccommendations")
                    Spacer()
                    Button("", systemImage: "wand.and.stars"){}

                }
            }
            .headerProminence(.increased)

        }
        .navigationTitle("View Bookshelf")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            // Edit button
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    BookshelfEditorView(shelf: shelf, bookshelfName: shelf.name)
                } label: {
                    Image(systemName: "square.and.pencil")
                }
                
            }
        }
    }


    // PLACEHOLDER BOOK, W8 replaces this with the Google Books search
    private func addPlaceholderBook() {

        let book = Book(
            title: "Flowers for Algernon",
            authors: ["Daniel Keyes"],
            isbn13: "9781857989380",
            publishDate: "1966",
            pageCount: "311",
            synopsis: "Charlie Gordon undergoes surgery to raise his intelligence.",
            genres: ["Science Fiction"]
        )

        modelContext.insert(book)
        shelf.books.append(book)
    }


    private func removeBooks(at offsets: IndexSet) {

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

#Preview {
    NavigationStack {
        BookshelfView(shelf: Bookshelf(name: "Bookshelf Name"))
    }
    .modelContainer(for: [Bookshelf.self, Book.self], inMemory: true)
}
