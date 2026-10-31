//
//  AboutView.swift
//  BookFind
//
//  Created by Danna Pabayo on 14/10/2026.
//

import SwiftUI

/**
 AboutView.
 */
struct AboutView: View {
    
    var body: some View {
        
        List {
            
            // --- STUDENT DETAILS
            LabeledContent("Name", value: "Danna Pabayo")
            LabeledContent("Student ID", value: "33878412")
            LabeledContent("Acknowledgements", value: "Firebase iOS SDK, Google Books API, Google Gemini")
            
        }
        .navigationTitle("About")
        
    }
}
