//
//  CreateBookshelfView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftUI
import SwiftData

struct CreateBookshelfView: View {

    
    @Environment(\.dismiss) private var dismiss
    //TODO: Do I put this here? is this the best spot?
    @Environment(\.modelContext) private var modelContext
    
    // TODO: ERROR HANDLING
    

    @State private var bookshelfName: String = ""

    var body: some View {

        Form {
            // A Section header is what draws the uppercase grey label above
            // the field. Same thing W6's QuestEditorView does on line 31.
            Section("Bookshelf Name") {
                TextField("Enter name", text: $bookshelfName)
                    .textInputAutocapitalization(.words)
            }
        }
        .navigationTitle("Create Bookshelf")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            // SAVE
            // confirmationAction is the trailing slot. The back chevron on the
            // left comes free from the NavigationStack, so it isn't declared.
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    createBookshelf()
                    dismiss()
                } label: {
                    Image(systemName: "checkmark")
                }
            }
        }
    }
    
    private func createBookshelf() {
        
        //TODO: fix
        guard bookshelfName.isEmpty == false else { return }
        
        let bookshelf = Bookshelf(name: bookshelfName)
        modelContext.insert(bookshelf)
        
    }

}

#Preview {
    NavigationStack {
        CreateBookshelfView()
    }
    .modelContainer(for: [Bookshelf.self, Book.self], inMemory: true)
}
