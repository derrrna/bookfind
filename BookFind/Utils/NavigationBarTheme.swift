//
//  NavigationBarTheme.swift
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

        // Transparent bar, each screen paints its own background behind it.
        appearance.configureWithTransparentBackground()

        // Brand primary titles: dark red in light mode, cream in dark mode, readable on the clear bar.
        let brandPrimary = UIColor(named: "BrandPrimary") ?? .label

        // LARGE TITLE
        appearance.largeTitleTextAttributes = [
            .foregroundColor: brandPrimary
        ]

        // TITLES
        appearance.titleTextAttributes = [
            .foregroundColor: brandPrimary
        ]

        // SUBTITLES
        appearance.subtitleTextAttributes = [
            .foregroundColor: brandPrimary,
            .font: UIFont.systemFont(ofSize: 18)
        ]

        let bar = UINavigationBar.appearance()
        bar.standardAppearance = appearance
        bar.scrollEdgeAppearance = appearance
        bar.compactAppearance = appearance
        bar.compactScrollEdgeAppearance = appearance
        
        // PULL TO REFRESH SPINNER (brand primary so it shows on the cream background)
        UIRefreshControl.appearance().tintColor = UIColor(Color.brandPrimary)
    }
}
