//
//  ListStyles.swift
//  BookFind
//
//  Created by Danna Pabayo on 29/10/2026.
//

import SwiftUI

/**
 Spacing shared by every list screen (BookshelfView, SearchBooksView, WishlistView, BookshopListView),
 so changing a value here changes all of them.
 */
enum ListLayout {
    
    // HORIZONTAL: card and header distance from the screen edges
    static let sectionSideMargin: CGFloat = 30
    
    // VERTICAL: gap between a section header and its card
    static let headerToListSpacing: CGFloat = 12
    
    // VERTICAL: gap above the first section
    static let topSpacing: CGFloat = 16
    
    // VERTICAL: gap between rows, so each row reads as its own card
    static let rowSpacing: CGFloat = 12
    
    // HORIZONTAL: how far cards, headers and empty states sit in from the section edge, so they all line up
    static let cardSideInset: CGFloat = 6
}

/**
 BRAND SCREEN LAYOUT
 Shared layout for the tab screens built around a list (MyBookshelvesView, WishlistView, BookshopListView).
 Portrait: large title on the brand red, the list below it as a white panel with rounded top corners.
 Landscape: the title moves into the toolbar and the screen turns white, so the list gets the height.
 Dark mode: page colour background, clear panel.
 */
struct BrandScreenLayout: ViewModifier {
    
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
                        // Light: white sheet. Dark: page colour, so the panel blends into the background.
                        .fill(Color.screenBackground)
                        // no shadow in dark mode, or in landscape where the panel sits on white
                        .shadow(color: .black.opacity(isDark || isLandscape ? 0 : 0.1), radius: 8, y: -2)
                        // runs under the tab bar to the bottom edge, and to the side edges in landscape
                        .ignoresSafeArea(edges: [.horizontal, .bottom])
                }
        }
        
        // BACKGROUND
        // Also fills behind the navigation bar and status bar, since the bar is transparent.
        // Brand red behind the title (white in landscape). Dark: page colour.
        .background(
            (isLandscape ? Color.screenBackground : Color.headerBackground)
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
     BRAND SCREEN LAYOUT
     Applies the BrandScreenLayout layout with the given title.
     */
    func brandScreenLayout(title: Text) -> some View {
        modifier(BrandScreenLayout(title: title))
    }
}
