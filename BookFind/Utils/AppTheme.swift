//
//  AppTheme.swift
//  BookFind
//
//  Created by Danna Pabayo on 5/10/2026.
//

import SwiftUI
import UIKit

/**
 Modifies the navigation bar's appearance.
 */
enum NavigationBarTheme {

    static func apply() {
        let appearance = UINavigationBarAppearance()

        // Solid brand band behind the navigation bar in light mode.
        // No background in dark mode (TA feedback). A dynamic colour is used
        // so the bar updates on its own when the appearance changes.
        let brandSurface = UIColor(named: "BrandSurface") ?? .clear
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor { traits in
            traits.userInterfaceStyle == .dark ? .clear : brandSurface
        }
        appearance.shadowColor = .clear

        let onSurface = UIColor(named: "BrandOnSurface") ?? .white

        // LARGE TITLE
        appearance.largeTitleTextAttributes = [
            .foregroundColor: onSurface
        ]

        // TITLES
        appearance.titleTextAttributes = [
            .foregroundColor: onSurface
        ]

        // SUBTITLES
        appearance.subtitleTextAttributes = [
            .foregroundColor: onSurface,
            .font: UIFont.systemFont(ofSize: 18)
        ]

        let bar = UINavigationBar.appearance()
        bar.standardAppearance = appearance
        bar.scrollEdgeAppearance = appearance
        bar.compactAppearance = appearance
        bar.compactScrollEdgeAppearance = appearance
        
        // TAB BAR ICONS (when not active, make brand primary)
        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = UIColor(Color.brandPrimary)
        itemAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(Color.brandPrimary)
        ]
        
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithTransparentBackground()
        
        tabAppearance.stackedLayoutAppearance = itemAppearance
        tabAppearance.inlineLayoutAppearance = itemAppearance
        tabAppearance.compactInlineLayoutAppearance = itemAppearance
        
        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = tabAppearance
        tabBar.scrollEdgeAppearance = tabAppearance
        
        // PULL TO REFRESH SPINNER (brand primary so it shows on the cream background)
        UIRefreshControl.appearance().tintColor = UIColor(Color.brandPrimary)
    }
}

/**
 Spacing shared by every list screen (BookshelfView, SearchBooksViewModel, WishlistView, BookshopListView),
 so changing a value here changes all of them.
 */
enum ListLayout {
    
    // HORIZONTAL: card and header distance from the screen edges
    static let sectionSideMargin: CGFloat = 30
    
    // VERTICAL: gap between a section header and its card
    static let headerToListSpacing: CGFloat = 12
    
    // VERTICAL: gap above the first section
    static let topSpacing: CGFloat = 16
}
