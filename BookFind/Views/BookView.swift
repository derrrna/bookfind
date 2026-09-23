//
//  BookView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftUI
import SwiftData

struct BookView: View {

    @Environment(\.modelContext) private var modelContext

    var book: Book

    var body: some View {

        List {

            Section {
                VStack(spacing: 16) {

                    coverSection

                    Text(book.title)
                        .font(.largeTitle.bold())
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }

            Section {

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

            // SYNOPSIS
            if let synopsis = book.synopsis, synopsis.isEmpty == false {
                Section("Synopsis") {
                    Text(synopsis)
                }
            }
        }
        .navigationTitle("View Book")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            // WANT TO BUY
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    toggleWantToBuy()
                } label: {
                    Image(systemName: book.wantToBuy ? "checkmark.circle.fill" : "checkmark")
                }
            }
        }

    }

    // COVER IMAGE
    @ViewBuilder
    private var coverSection: some View {

        ZStack {

            RoundedRectangle(cornerRadius: 8)
                .fill(.gray.opacity(0.35))
                .frame(width: 180, height: 260)

            if let coverImage = book.coverImage, let url = URL(string: coverImage) {

                AsyncImage(url: url) { phase in

                    switch phase {
                    case let .success(image):
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 180, maxHeight: 260)
                    case .empty:
                        ProgressView()
                    case .failure:
                        coverPlaceholder
                    @unknown default:
                        coverPlaceholder
                    }
                }
            } else {
                coverPlaceholder
            }
        }
    }

    private var coverPlaceholder: some View {
        Image(systemName: "book.closed")
            .font(.system(size: 56))
            .foregroundStyle(.secondary)
    }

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
