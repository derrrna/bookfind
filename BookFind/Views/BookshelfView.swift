//
//  BookshelfView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI

struct BookshelfView: View {
    
    
    var body: some View {
        
        NavigationStack {
            List {
            
                
                Section {
                    
                    
                } header: {
                    HStack {
                        
                        Text("Books")
                        Spacer()
                        Button("", systemImage: "plus"){}
                        
                    }.headerProminence(.increased)
                }
                
                Section {
                    
                    
                } header: {
                    HStack {
                        
                        Text("Reccommendations")
                        Spacer()
                        Button("", systemImage: "wand.and.stars"){}
                        
                    }.headerProminence(.increased)

                }
                
            }
            
            .navigationTitle("View Bookshelf")
            .navigationBarTitleDisplayMode(.inline)
            
            .toolbar {
                
                // Edit button
                ToolbarItem(placement: .topBarTrailing) {
                    Button(
                        "Edit",
                        systemImage: "square.and.pencil"
                    ) {
                        //TODO
                    }
                    
                }
            }
        }

        
        
    }
    
    
}

#Preview {
    BookshelfView()
}
