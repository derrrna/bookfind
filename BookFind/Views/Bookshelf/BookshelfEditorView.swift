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
    @State var bookshelfName: String = ""
    
    // Error handling
    @State var isShowingError = false
    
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
                Button {
                    saveBookshelf()
                } label: {
                    Image(systemName: "checkmark")
                }
                .buttonBorderShape(.circle)
                .buttonStyle(.borderedProminent)
            }
            
            // --- EXIT BUTTON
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
     SAVE BOOKSHELF
     Saves a new bookshelf into the database.
     */
    private func saveBookshelf() {
        
        // check that name isn't empty
        let trimmedName = bookshelfName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            isShowingError = true
            return
        }
        
        // then save
        modelContext.insert(Bookshelf(name: trimmedName))
        dismiss()
    }
}
