//
//  BookshelfEditorView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftUI
import SwiftData

struct BookshelfEditorView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    // nil is create, anything else is edit
    var shelf: Bookshelf? = nil

    @State var bookshelfName: String = ""

    var body: some View {

        Form {
            Section("Bookshelf Name") {
                TextField("Enter name", text: $bookshelfName)
                    .textInputAutocapitalization(.words)
            }
        }
        .navigationTitle(shelf == nil ? "Create Bookshelf" : "Edit Bookshelf")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            // SAVE
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    saveBookshelf()
                    dismiss()
                } label: {
                    Image(systemName: "checkmark")
                }
                .disabled(trimmedName.isEmpty)
                .foregroundStyle(Color.accentColor)
            }
            
            // EXIT OUT
            ToolbarItem(placement: .cancellationAction) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                }
                
            }
            
        }
    }

    private var trimmedName: String {
        bookshelfName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func saveBookshelf() {
        if let shelf {
            shelf.name = trimmedName
        } else {
            modelContext.insert(Bookshelf(name: trimmedName))
        }
    }

}

#Preview {
    NavigationStack {
        BookshelfEditorView()
    }
    .modelContainer(for: [Bookshelf.self, Book.self], inMemory: true)
}
