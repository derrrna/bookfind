//
//  CreateBookshelfView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftUI

struct CreateBookshelfView: View {

    @Environment(\.dismiss) private var dismiss

    @State private var bookshelfName: String = ""

    var body: some View {

        Form {
            Section("Bookshelf Name") {
                TextField("Enter name", text: $bookshelfName)
                    .textInputAutocapitalization(.words)
            }
        }
        .navigationTitle("Create Bookshelf")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            // SAVE
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    // TODO: create the bookshelf
                    dismiss()
                } label: {
                    Image(systemName: "checkmark")
                }
                .disabled(
                    bookshelfName
                        .trimmingCharacters(in: .whitespaces)
                        .isEmpty
                )
            }
        }
    }

}

#Preview {
    NavigationStack {
        CreateBookshelfView()
    }
}
