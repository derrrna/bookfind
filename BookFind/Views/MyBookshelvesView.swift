//
//  MyBookshelvesView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI


struct MyBookshelvesView: View {
    
    var body: some View {
    
        VStack {
            
            // HEADER
            Section {
                Text("3 Total Bookshelves")
            } header: {
                Text("My Bookshelves")
                    .fontWeight(.bold)
                    .font(.system(size: 36))
            }
            .searchable(text: .constant(""))
            
            // FILTER FOR SORTING
//            Picker("Sort by", selection: $pickerCategories) {
//            }
            
            // BOOKSHELVES
            List {
                
                Text("test")
            }
            .navigationTitle("BookFind")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct BookshelfCard: View {
    
    var body: some View {
        
    }
}


#Preview {
    NavigationStack{
        MyBookshelvesView()
    }
}
