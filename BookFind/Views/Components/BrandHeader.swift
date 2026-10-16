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
    var subtitle: String? = nil
    
    // 2. ENVIRONMENT
    @Environment(\.colorScheme) private var colorScheme
    
    // 3. VIEW
    var body: some View {
        
        VStack(alignment: .leading, spacing: 2) {
            
            // --- TITLE
            Text(title)
                .font(.largeTitle.bold())
                .foregroundStyle(Color.brandOnSurface)
            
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 20)
        
        // HEADER BACKGROUND
        .background(
            // No background for dark mode
            (colorScheme == .dark ? Color.clear : Color.brandSurface)
                .shadow(color: .black.opacity(0.35), radius: 6, y: 3)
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
}
