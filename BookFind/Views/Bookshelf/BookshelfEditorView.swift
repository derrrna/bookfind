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
    
    @State var bookshelfName: String = ""

    // nil is create, anything else is edit
    var shelf: Bookshelf? = nil

    // ERROR HANDLING
    @State var isShowingError = false

    var body: some View {

        Form {
            Section("Bookshelf Name") {
                TextField("Enter name", text: $bookshelfName)
                    .textInputAutocapitalization(.words)
            }
        }
        .background(Color(.systemGroupedBackground))
        
        // NAME ERROR ALERT
        .alert("Cannot Create Bookshelf", isPresented: $isShowingError) {
            Button("OK", role: .cancel) {
                isShowingError = false
            }
        } message: {
            Text("Bookshelf name is empty.")
        }
        
        // TITLE
        .navigationBarTitleDisplayMode(.inline)

        // This sheet keeps the standard system bar, not the red brand band,
        // because a modal is temporary and self-contained (UI proposal).
        .toolbarBackground(Color(.systemBackground), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)

        // TOOLBAR
        .toolbar {

            // TITLE, drawn here so it is not the brand band's cream text
            ToolbarItem(placement: .principal) {
                Text(shelf == nil ? "Create Bookshelf" : "Edit Bookshelf")
                    .font(.headline)
                    .foregroundStyle(Color.brandPrimary)
            }

            // SAVE
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    saveBookshelf()
                } label: {
                    Image(systemName: "checkmark")
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.circle)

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

    /**
     Saves a new bookshelf into the database.
     */
    private func saveBookshelf() {
        
        // Check that name isn't empty
        let trimmedName = bookshelfName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            isShowingError = true
            return
        }
        
        // Then save
        modelContext.insert(Bookshelf(name: trimmedName))
        dismiss()
    }

}

#Preview {
    NavigationStack {
        BookshelfEditorView()
    }
    .modelContainer(for: [Bookshelf.self, Book.self], inMemory: true)
}
