//
//  BookshelfView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI

struct BookshelfView: View {

    // Defaulted so MyBookshelvesView can still call BookshelfView() with no
    // arguments until the real shelf gets passed in.
    var bookshelfName: String = "Bookshelf Name"

    var body: some View {

        List {
            
            Section {
                Text(bookshelfName)
                    .font(.largeTitle.bold())
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }

            Section {


            } header: {
                HStack {

                    Text("Books")
                    Spacer()
                    Button("", systemImage: "plus"){}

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
                Button(
                    "Edit",
                    systemImage: "square.and.pencil"
                ) {
                    //TODO
                }
            }
        }
    }

}

#Preview {
    NavigationStack {
        BookshelfView()
    }
}
