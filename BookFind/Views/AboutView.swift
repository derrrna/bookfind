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
            
            Text("BookFind is an application that allows users to store curated booklists and find recommandations that match their taste.")
            
            // --- STUDENT DETAILS
            LabeledContent("Name", value: "Danna Pabayo")
            LabeledContent("Student ID", value: "33878412")
            LabeledContent("Acknowledgements", value: "Firebase iOS SDK, Google Books API, Google Gemini")
            
        }
        .navigationTitle("About")
        
    }
}
