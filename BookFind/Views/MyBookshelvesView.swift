//
//  MyBookshelvesView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI


struct MyBookshelvesView: View {

    @State private var searchText = ""
    @State private var sortOption = "Date Created"

    // PLACEHOLDERS
    private let sortOptions = ["Date Created", "Name", "Book Count"]
    private let placeholderShelves = ["Bookshelf Name", "bell hooks", "Nietzsche"]

    var body: some View {

        VStack(alignment: .leading, spacing: 0) {

            // COUNT + SORT
            HStack {

                Text("\(placeholderShelves.count) Bookshelves")
                    .foregroundStyle(.secondary)

                Spacer()

                // FILTER FOR SORTING
                Picker("Sort", selection: $sortOption) {
                    ForEach(sortOptions, id: \.self) { option in
                        Text(option)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)

            // BOOKSHELVES
            List {
                ForEach(placeholderShelves, id: \.self) { name in

                    NavigationLink {
                        BookshelfView()
                    } label: {
                        BookshelfCard(name: name)
                    }
                    .listRowInsets(.init(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("My Bookshelves")
        .navigationBarTitleDisplayMode(.large)

        .toolbar {

            // LOGO
            ToolbarItem(placement: .principal) {
                Text("BookFind")
            }

            // ADD BOOKSHELF
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    // TODO: create a bookshelf
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always)
        )
    }
}


struct BookshelfCard: View {

    var name: String

    var body: some View {

        HStack(spacing: 12) {

            // Placeholder for the cover image
            RoundedRectangle(cornerRadius: 4)
                .fill(.gray.opacity(0.35))
                .frame(width: 70, height: 100)

            VStack(alignment: .leading, spacing: 4) {

                Text(name)
                    .font(.headline)
                Text("Created Sep 8 2026")
                Text("10 books")
                    .padding(.top, 4)
            }

            Spacer()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            .gray.opacity(0.15),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }
}

#Preview {
    NavigationStack {
        MyBookshelvesView()
    }
}
