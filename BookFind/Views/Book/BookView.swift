//
//  BookView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftUI
import SwiftData

/**
 A single row of book information (icon, label, value).
 */
private struct InfoField: Identifiable {

    let icon: String
    let label: String
    let value: String

    var id: String { label }
}

struct BookView: View {

    // DATABASE
    @Environment(\.modelContext) private var modelContext

    // BOOK
    var book: Book

    // DYNAMIC TYPE MODIFICATIONS
    // User's current text size retrieved through environment
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    // Book cover and info icons resize with the preferred text size.
    //DYNAMIC TYPING
    @ScaledMetric(relativeTo: .title2) private var coverWidth: CGFloat = 180
    @ScaledMetric(relativeTo: .subheadline) private var infoIconWidth: CGFloat = 24

    var body: some View {

        GeometryReader { proxy in

            ScrollView {

                VStack(spacing: 0) {

                    // COVER, TITLE, AUTHOR
                    header(availableWidth: proxy.size.width)

                    VStack(alignment: .leading, spacing: 24) {

                        // BOOK INFORMATION
                        information

                        // SYNOPSIS
                        if let synopsis = book.synopsis, synopsis.isEmpty == false {
                            synopsisSection(synopsis)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 40)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.brandBackground)

                    // Fills whatever height is left so the red page
                    // background never shows under the panel.
                    Color.brandBackground
                        .frame(maxWidth: .infinity)
                }
                .frame(minHeight: proxy.size.height, alignment: .top)
            }

            // BACKGROUND
            .background(Color.brandPrimary)
        }

        // TITLES
        .navigationTitle("View Book")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)

        // The global appearance in AppTheme forces title text to brandPrimary,
        // so the title is drawn here instead to keep it readable on the red bar.
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("View Book")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
        }

        // HIDE THE TAB BAR ON THIS PAGE
        .toolbar(.hidden, for: .tabBar)
    }

    /**
     HEADER
     Red band holding the cover, the title and the author.
     */
    private func header(availableWidth: CGFloat) -> some View {

        // DYNAMIC TYPE
        // The cover grows with the text size but never wider than the screen
        // minus the horizontal padding, so it cannot push the layout sideways.
        //DYNAMIC TYPING
        let coverW = min(coverWidth, availableWidth - 48)

        return VStack(spacing: 16) {

            BookCoverView(
                urlString: book.coverImage,
                width: coverW,
                height: coverW * 260 / 180,
                cornerRadius: 8,
                fillsFrame: false
            )
            .shadow(radius: 4, y: 2)

            VStack(spacing: 6) {

                Text(book.title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)

                if let authors = book.authors, authors.isEmpty == false {
                    Text("By \(authors.joined(separator: ", "))")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                }

                // TODO: ADD FAVORITE BUTTON HERE
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 32)
        .background(
            Color.brandPrimary
                .ignoresSafeArea(edges: .top)
        )
    }

    /**
     INFORMATION
     */
    private var information: some View {

        VStack(alignment: .leading, spacing: 12) {

            Text("Information")
                .font(.title2.bold())
                .foregroundStyle(Color.brandPrimary)

            ForEach(infoFields) { field in
                infoRow(field)
            }
        }
    }

    /**
     ONE INFORMATION ROW
     At accessibility text sizes the value moves below the label instead of
     sharing a line with it, so neither gets squeezed or truncated.
     */
    //DYNAMIC TYPING
    private func infoRow(_ field: InfoField) -> some View {

        VStack(alignment: .leading, spacing: 6) {

            // DYNAMIC TYPE: if current size fits within accessibility range
            if dynamicTypeSize.isAccessibilitySize {

                HStack(spacing: 12) {

                    Image(systemName: field.icon)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .frame(width: infoIconWidth)

                    Text(field.label)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                }

                Text(field.value)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))

            } else {

                HStack(spacing: 12) {

                    Image(systemName: field.icon)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .frame(width: infoIconWidth)

                    Text(field.label)
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)

                    Spacer(minLength: 12)

                    Text(field.value)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.85))
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        // TODO: turn into asset colour
        .background(Color(red: 148 / 255, green: 46 / 255, blue: 45 / 255))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    /**
     SYNOPSIS
     */
    private func synopsisSection(_ synopsis: String) -> some View {

        VStack(alignment: .leading, spacing: 8) {

            Text("Synopsis")
                .font(.title2.bold())
                .foregroundStyle(Color.brandPrimary)

            Text(synopsis)
                .font(.subheadline)
                .foregroundStyle(.black)
        }
    }

    /**
     INFORMATION ROWS
     Missing values show a dash.
     */
    private var infoFields: [InfoField] {

        let genres: String = {
            guard let genres = book.genres, genres.isEmpty == false else { return "-" }
            return genres.joined(separator: ", ")
        }()

        return [
            InfoField(icon: "calendar", label: "Publish Date", value: book.publishDate ?? "-"),
            InfoField(icon: "theatermasks.fill", label: "Genres", value: genres),
            InfoField(icon: "book.pages", label: "Pages", value: book.pageCount.map(String.init) ?? "-")
        ]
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
                publishDate: "1992-12-01",
                pageCount: 452,
                synopsis: "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.",
                genres: ["Fiction", "Childrens"]
            )
        )
    }
    .modelContainer(for: [Bookshelf.self, Book.self], inMemory: true)
}
