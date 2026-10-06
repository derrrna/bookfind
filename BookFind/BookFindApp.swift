//
//  BookFindApp.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI
import SwiftData

@main
struct BookFindApp: App {
    
    init () {
        NavigationBarTheme.apply()
    }

    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .tint(Color.brown)
        }
        // DATABASE: creates Bookshelf, Book tables
        .modelContainer(for: [Bookshelf.self, Book.self])
    }
}
