//
//  AppTheme.swift
//  BookFind
//
//  Created by Danna Pabayo on 5/10/2026.
//

import SwiftUI
import UIKit

/**
 This section modifies the navigation bar's appearance.
 */
enum NavigationBarTheme {

    static func apply() {
        let appearance = UINavigationBarAppearance()

        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        appearance.shadowColor = .clear

        // TITLES
        appearance.largeTitleTextAttributes = [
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
        
        // TAB BAR
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithTransparentBackground()

        let tabBar = UITabBar.appearance()
        tabBar.standardAppearance = tabAppearance
        tabBar.scrollEdgeAppearance = tabAppearance
        
    }
}
