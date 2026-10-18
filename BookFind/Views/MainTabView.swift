//
//  MainTabView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI

/**
 MainTabView (the app's root tab bar).
 */
struct MainTabView: View {
    
    // 1. VIEW
    var body: some View {
        
        TabView {
            
            // --- BOOKSHELVES TAB
            NavigationStack {
                MyBookshelvesView()
            }
            .tabItem { Label("Bookshelves", systemImage: "books.vertical.fill") }
            
            // --- BOOKSHOPS TAB
            // Note: BookshopListView is already a Navigation container.
            BookshopListView()
                .tabItem { Label("Bookshops", systemImage: "map") }
            
            // --- WISHLIST TAB
            NavigationStack {
                WishlistView()
            }
            .tabItem { Label("Wishlist", systemImage: "bag.fill") }
            
            // --- ABOUT TAB
            NavigationStack {
                AboutView()
            }
            .tabItem { Label("About", systemImage: "person.fill") }
            
        }

    }

}
