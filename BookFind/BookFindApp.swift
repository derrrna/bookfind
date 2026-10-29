//
//  BookFindApp.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI
import SwiftData

import FirebaseCore
import FirebaseAppCheck

@main
struct BookFindApp: App {
    
    init() {
        
        // NAVBAR CUSTOM THEME
        NavigationBarTheme.apply()

        #if DEBUG
        AppCheck.setAppCheckProviderFactory(AppCheckDebugProviderFactory())
        #endif

        // FIREBASE CONNECTION: For Gemini AI API
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .tint(Color.brown)
        }
        // DATABASE: creates Bookshelf, Book tables, Recommendation
        .modelContainer(for: [Bookshelf.self, Book.self, Recommendation.self])
    }
}
