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

        // Clear bar, so each view's own background shows through.
        appearance.configureWithTransparentBackground()
        appearance.shadowColor = .clear

        // LARGE TITLE
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(Color.brandPrimary)
        ]
        
        // TITLES
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor(Color.brandPrimary)
        ]

        // SUBTITLES
        appearance.subtitleTextAttributes = [
            .foregroundColor: UIColor(Color.brandPrimary),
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
    }
}
