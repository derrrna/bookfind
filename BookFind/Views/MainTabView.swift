//
//  MainTabView.swift
//  BookFind
//
//  Created by Danna Pabayo on 22/9/2026.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            
            // shows the three different navigations to the views
            
            NavigationStack {
                MyBookshelvesView()
            }
            .tabItem { Label("Bookshelves", systemImage: "books.vertical.fill") }
            
            // Note: BookshopListView is already a Navigation container.
            BookshopListView()
                .tabItem { Label("Bookshops", systemImage: "mappin.and.ellipse") }

            NavigationStack {
                WishlistView()
            }
            .tabItem { Label("Wishlist", systemImage: "bag.fill") }
        }
    }
}

#Preview {
    MainTabView()
}
