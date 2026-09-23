//
//  BookView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftUI
import SwiftData

struct BookView: View {

    var fakeData = [["Author", "Author Name"], ["ISBN13", "ISBN13"]]

    var body: some View {

        List {

            Section {
                VStack(spacing: 16) {

                    // Placeholder for cover image
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.gray.opacity(0.35))
                        .frame(width: 180, height: 260)

                    Text("Book Name")
                        .font(.largeTitle.bold())
                    
                    Button {
                        //TODO: Want to Buy
                        
                    } label: {
                        Text("Want to Buy")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            }

            // BOOK INFORMATION
            Section("BOOK DETAILS") {
                ForEach(fakeData, id: \.self) { pair in
                    LabeledContent(pair[0], value: pair[1])
                }
            }

        
        }
        .navigationTitle("View Book")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            // ADD TO SHELF
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    // TODO: Add to shelf
                } label: {
                    Image(systemName: "checkmark")
                }
            }
        }

    }

}

#Preview {
    NavigationStack {
        BookView()
    }
    .modelContainer(for: [Bookshelf.self, Book.self], inMemory: true)
}
