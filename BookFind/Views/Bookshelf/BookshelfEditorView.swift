//
//  BookshelfEditorView.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import SwiftData
import SwiftUI

/**
 BookshelfEditorView (creating or renaming a bookshelf).
 */
struct BookshelfEditorView: View {
    
    // Nil is create, anything else is editing the bookshelf.
    var shelf: Bookshelf? = nil
    
    // Bookshelf name
    @State private var bookshelfName: String = ""
    
    // Alert
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var isShowingAlert: Bool = false
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        
        Form {
            // --- BOOKSHELF NAME FIELD
            Section("Bookshelf Name") {
                TextField("Enter name", text: $bookshelfName)
                    .textInputAutocapitalization(.words)
            }
        }
        // SHEET BACKGROUND: same solid system colour at every sheet height and orientation
        .presentationBackground(Color(.systemGroupedBackground))

        // Fills the field with the shelf's current name when editing (stays empty when creating)
        .onAppear {
            bookshelfName = shelf?.name ?? ""
        }
        
        // NAME ERROR ALERT
        .alert(alertTitle, isPresented: $isShowingAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        
        // TITLE
        .navigationBarTitleDisplayMode(.inline)
        
        // --- TOOLBAR
        .toolbarBackground(.background, for: .navigationBar)
        .toolbar {
            
            // --- TITLE
            ToolbarItem(placement: .principal) {
                Text(shelf == nil ? "Create Bookshelf" : "Edit Bookshelf")
                    .font(.headline)
                    .foregroundStyle(Color.brandPrimary)
            }
            
            // --- SAVE BUTTON
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    saveBookshelf()
                }
            }
            
            // --- CANCEL BUTTON
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                }
            }
            
        }
    }
    
    /**
     Creates a new bookshelf or renames the one being edited. The name rules live in Bookshelf.
     */
    private func saveBookshelf() {
        
        do {
            if let shelf {
                // edit mode: rename the existing shelf
                try shelf.changeName(newName: bookshelfName)
            } else {
                // create mode: add a new shelf with the checked name
                modelContext.insert(Bookshelf(name: try Bookshelf.validateName(bookshelfName)))
            }
            dismiss()
            
        } catch {
            // NAME ERROR: the rule that failed gives the message
            alertTitle = shelf == nil ? "Cannot Create Bookshelf" : "Cannot Edit Bookshelf"
            alertMessage = error.localizedDescription
            isShowingAlert = true
        }
    }
    
}
