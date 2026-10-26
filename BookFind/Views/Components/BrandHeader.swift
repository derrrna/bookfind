//
//  BrandHeader.swift
//  BookFind
//

import SwiftUI

/**
 Page header used in place of the navigation title.
 */
struct BrandHeader: View {
    
    // 1. INPUT
    let title: String
    // TITLE PREFIX: regular-weight words before the bold title ("Your" Bookshelves)
    var titlePrefix: String? = nil
    var subtitle: String? = nil
    var isCentered: Bool = false
    var showsShadow: Bool = true
    var bottomPadding: CGFloat = 20
    
    // 2. ENVIRONMENT
    @Environment(\.colorScheme) private var colorScheme
    
    // 3. VIEW
    var body: some View {
        
        VStack(alignment: isCentered ? .center : .leading, spacing: 2) {
            
            // --- TITLE
            titleText
                .font(.largeTitle)
                .foregroundStyle(Color.brandOnSurface)
                .multilineTextAlignment(isCentered ? .center : .leading)
            
            // --- SUBTITLE
            if let subtitle {
                Text(subtitle)
                    .font(.title3)
                    .foregroundStyle(Color.brandOnSurface.opacity(0.9))
            }
        }
        // DYNAMIC TYPING adjustment
        // Without this the list below compresses the header and the subtitle
        // truncates to one line instead of wrapping.
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: isCentered ? .center : .leading)
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, bottomPadding)
        
        // HEADER BACKGROUND
        .background(
            // No background for dark mode
            (colorScheme == .dark ? Color.clear : Color.brandSurface)
                .shadow(color: .black.opacity(showsShadow ? 0.35 : 0), radius: 6, y: 3)
                .ignoresSafeArea(edges: [.top, .horizontal])
        )
        
        // DARK MODE DIVIDER
        .overlay(alignment: .bottom) {
            if colorScheme == .dark {
                Rectangle()
                    .fill(Color.brandDivider)
                    .frame(height: 1)
                    .environment(\.colorScheme, .light)
                    .ignoresSafeArea(edges: .horizontal)
            }
        }
    }
    
    /**
     TITLE TEXT
     Bold title, with the optional prefix in regular weight in front of it.
     */
    private var titleText: Text {
        if let titlePrefix {
            return Text("\(titlePrefix) \(Text(title).bold())")
        }
        return Text(title).bold()
    }
}
