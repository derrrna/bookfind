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

/**
 One drop shadow for lifted cards, so changing a value here changes every card that uses it.
 */
enum CardShadow {
    
    static let opacity: Double = 0.12
    
    // BLUR: small so the edge stays fairly sharp
    static let radius: CGFloat = 2
    
    // OFFSET: shadow sits just below the card
    static let y: CGFloat = 2
}

extension View {
    
    /**
     CARD SHADOW
     Applies the CardShadow values. Pass false to hide it (for example in dark mode).
     */
    func cardShadow(_ isVisible: Bool = true) -> some View {
        shadow(
            color: .black.opacity(isVisible ? CardShadow.opacity : 0),
            radius: CardShadow.radius,
            y: CardShadow.y
        )
    }
}

extension Color {
    
    /**
     BRAND ELEVATED
     Dark mode card colour: the page colour made 6% lighter, so cards read as raised
     (Apple HIG Dark Mode: base and elevated background colours). Only used in dark mode.
     */
    static var brandElevated: Color {
        Color.brandBackground.mix(with: .white, by: 0.06)
    }
}

/**
 OUTLINED CARD
 Bordered card with no shadow. Light: cream fill, accent border. Dark: elevated fill, brand primary border.
 Used by the shelf's Shared Conflict and BookView's Reason for Recommendation.
 */
struct OutlinedCard: ViewModifier {
    
    @Environment(\.colorScheme) private var colorScheme
    
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(colorScheme == .dark ? Color.brandElevated : Color.brandBackground)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(colorScheme == .dark ? Color.brandPrimary : Color.accentColor, lineWidth: 1)
                    }
            }
    }
}

extension View {
    
    /**
     OUTLINED CARD
     Applies the OutlinedCard style.
     */
    func outlinedCard() -> some View {
        modifier(OutlinedCard())
    }
}

/**
 LIST CARD
 A list row drawn as its own rounded card. Light: white with the shared lifted shadow. Dark: elevated colour, no shadow.
 Used by the BookshelfView books and recommendations, the Wishlist and the Bookshops list. Only styles the row, so each
 list keeps its own content inside.
 */
struct ListCard: ViewModifier {
    
    @Environment(\.colorScheme) private var colorScheme
    
    func body(content: Content) -> some View {
        
        let isDark = colorScheme == .dark
        
        content
            // CARD: padding inside the card, since the row's own insets are small
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background {
                // Corners follow the row's shape, never tighter than 12
                ConcentricRectangle(corners: .concentric(minimum: 12), isUniform: true)
                    .fill(isDark ? Color.brandElevated : Color(.systemBackground))
                    .cardShadow(!isDark)
            }
            // SHADOW ROOM: small inset so the row doesn't clip the card's shadow
            .listRowInsets(EdgeInsets(top: 4, leading: 6, bottom: 10, trailing: 6))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}

extension View {
    
    /**
     LIST CARD
     Applies the ListCard style to a list row.
     */
    func listCard() -> some View {
        modifier(ListCard())
    }
}

/**
 BRAND LIST SCREEN
 Shared layout for the tab screens built around a list (MyBookshelvesView, WishlistView, BookshopListView).
 Portrait: large title on the brand red, the list below it as a white panel with rounded top corners.
 Landscape: the title moves into the toolbar and the screen turns white, so the list gets the height.
 Dark mode: page colour background, clear panel.
 */
struct BrandListScreen: ViewModifier {
    
    // INPUT
    let title: Text
    
    // ENVIRONMENT
    @Environment(\.colorScheme) private var colorScheme
    // Landscape on iPhone is a compact height
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    
    func body(content: Content) -> some View {
        
        let isLandscape = verticalSizeClass == .compact
        let isDark = colorScheme == .dark
        
        VStack(alignment: .leading, spacing: 0) {
            
            // --- TITLE (portrait only)
            // Outside the list, so it stays fixed on the red background and the list below is the panel.
            if isLandscape == false {
                title
                    .font(.largeTitle)
                    .foregroundStyle(Color.brandOnSurface)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, 8)
                    // gap between the title and the white panel
                    .padding(.bottom, 28)
            }
            
            // --- LIST PANEL
            // The list's own background: white sheet with rounded top corners, always the list's exact size.
            content
                .background {
                    UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24)
                        // Light: white sheet. Dark: clear.
                        .fill(isDark ? Color.clear : Color(.systemBackground))
                        // no shadow in dark mode, or in landscape where the panel sits on white
                        .shadow(color: .black.opacity(isDark || isLandscape ? 0 : 0.1), radius: 8, y: -2)
                        // runs under the tab bar to the bottom edge, and to the side edges in landscape
                        .ignoresSafeArea(edges: [.horizontal, .bottom])
                }
        }
        
        // BACKGROUND
        // Also fills behind the navigation bar and status bar, since the bar is transparent.
        // Light: brand red (white in landscape). Dark: page colour.
        .background(
            (isDark
                ? Color.brandBackground
                : (isLandscape ? Color(.systemBackground) : Color.brandSurface))
                .ignoresSafeArea()
        )
        
        // --- TITLE (LANDSCAPE ONLY): in the toolbar row
        .toolbar {
            if isLandscape {
                ToolbarItem(placement: .principal) {
                    title
                        .font(.title3)
                        // brand primary on the white landscape background (cream in dark mode)
                        .foregroundStyle(Color.brandPrimary)
                }
            }
        }
    }
}

extension View {
    
    /**
     BRAND LIST SCREEN
     Applies the BrandListScreen layout with the given title.
     */
    func brandListScreen(title: Text) -> some View {
        modifier(BrandListScreen(title: title))
    }
}
