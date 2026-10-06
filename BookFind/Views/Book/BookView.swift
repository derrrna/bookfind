//
//  BookView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftUI
import SwiftData

struct BookView: View {

    // DATABASE
    @Environment(\.modelContext) private var modelContext

    // BOOK
    var book: Book

    var body: some View {

        List {
            Section {
                VStack(spacing: 16) {

                    BookCoverView(
                        urlString: book.coverImage,
                        width: 180,
                        height: 260,
                        cornerRadius: 8,
                        fillsFrame: false
                    )
                    .shadow(radius: 4, y: 2)

                    Text(book.title)
                        .font(.largeTitle.bold())
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.brandPrimary)
                    
                    // TODO: ADD FAVORITE BUTTON HERE
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }

            Section("Book Information") {

                if let authors = book.authors, authors.isEmpty == false {
                    LabeledContent("Author", value: authors.joined(separator: ", "))
                }

                if let isbn13 = book.isbn13 {
                    LabeledContent("ISBN13", value: isbn13)
                }

                if let publishDate = book.publishDate {
                    LabeledContent("Published", value: publishDate)
                }

                if let pageCount = book.pageCount {
                    LabeledContent("Pages", value: "\(pageCount)")
                }

                if let genres = book.genres, genres.isEmpty == false {
                    LabeledContent("Genres", value: genres.joined(separator: ", "))
                }
            }
            .foregroundStyle(.brandPrimary)

            // SYNOPSIS
            if let synopsis = book.synopsis, synopsis.isEmpty == false {
                Section("Book Synopsis") {
                    Text(synopsis)
                }
                .foregroundStyle(.brandPrimary)
            }
        }
        // BACKGROUND
        .background(Color.brandBackground)
        .scrollContentBackground(.hidden)
        
        
        // TITLES
        .navigationTitle("View Book")
        .navigationBarTitleDisplayMode(.inline)
        
    }


    /**
     Cover placeholder
     */
    private var coverPlaceholder: some View {
        Image(systemName: "book.closed")
            .font(.system(size: 56))
            .foregroundStyle(.secondary)
    }

    /**
     Toggling wanting to buy a book
     */
    private func toggleWantToBuy() {
        book.wantToBuy.toggle()
    }

}

#Preview {
    NavigationStack {
        BookView(
            book: Book(
                title: "Harry Potter and the Prisoner of Azkaban",
                authors: ["J.K. Rowling"],
                isbn13: "9781408855676",
                publishDate: "1999",
                pageCount: 480,
                genres: ["Fantasy", "Young Adult"]
            )
        )
    }
    .modelContainer(for: [Bookshelf.self, Book.self], inMemory: true)
}
