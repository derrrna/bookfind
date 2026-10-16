//
//  AboutView.swift
//  BookFind
//
//  Created by Danna Pabayo on 14/10/2026.
//

import SwiftUI

/**
 AboutView (student details and acknowledgements).
 */
struct AboutView: View {
    
    // 1. VIEW
    var body: some View {
        
        List {
            
            // --- STUDENT DETAILS
            LabeledContent("Name", value: "Danna Pabayo")
            LabeledContent("Student ID", value: "33878412")
            LabeledContent("Acknowledgements", value: "TBD")
            
        }
        .navigationTitle("About Page")
        
    }
}
