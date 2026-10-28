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
    
    // 1. INPUT
    // nil is create, anything else is edit
    var shelf: Bookshelf? = nil
    
    // 2. STATE VARIABLES
    
    // Bookshelf name
    @State private var bookshelfName: String = ""
    
    // Alert
    @State private var alertTitle: String = ""
    @State private var alertMessage: String = ""
    @State private var isShowingAlert: Bool = false
    
    // 3. ENVIRONMENT
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    // 4. VIEW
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

        // fills the field with the shelf's current name when editing (stays empty when creating)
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
        
        // TOOLBAR BACKGROUND
        .toolbarBackground(.background, for: .navigationBar)
        
        // --- TOOLBAR
        .toolbar {
            
            // --- TITLE
            // Drawn here so it is not the brand band's cream text.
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
     SAVE BOOKSHELF
     Checks the name, then creates a new bookshelf or renames the one being edited.
     */
    private func saveBookshelf() {
        
        let trimmedName = bookshelfName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Every error below uses the same title
        alertTitle = shelf == nil ? "Cannot Create Bookshelf" : "Cannot Edit Bookshelf"
        
        // Check if empty
        guard !trimmedName.isEmpty else {
            alertMessage = "Bookshelf name cannot be empty."
            isShowingAlert = true
            return
        }
        
        // Check if name is not past certain characters
        guard trimmedName.count <= 30 else {
            alertMessage = "Bookshelf name too long. Limit to 30 characters."
            isShowingAlert = true
            return
        }
        
        // Check that name only has letters (any language), digits, spaces, hyphens or apostrophes
        // ’ is included because the iOS keyboard turns ' into ’ by default
        let allowedCharacters = CharacterSet.alphanumerics
            .union(.whitespaces)
            .union(CharacterSet(charactersIn: "-'’"))
        
        guard trimmedName.unicodeScalars.allSatisfy({ allowedCharacters.contains($0) }) else {
            alertMessage = "Bookshelf name can only use letters, numbers, spaces, hyphens and apostrophes."
            isShowingAlert = true
            return
        }
        
        // no shelf means create mode, so add a new one and leave
        guard let shelf else {
            modelContext.insert(Bookshelf(name: trimmedName))
            dismiss()
            return
        }
        
        // otherwise edit mode, so rename the existing shelf
        shelf.name = trimmedName
        dismiss()
    }
    
}
