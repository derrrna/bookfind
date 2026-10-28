//
//  BookCoverView.swift
//  BookFind
//
//  Created by Danna Pabayo on 6/10/2026.
//

import SwiftUI

/**
 BookCoverView (cover image of a book).
 Fills whatever width its parent gives it and works out its own height from the
 aspect ratio, so callers size it with .frame(width:) or .containerRelativeFrame.
 */
struct BookCoverView: View {

    // 1. INPUT
    let urlString: String?
    // Width divided by height. Default is a 2:3 book cover.
    var aspectRatio: CGFloat = 2.0 / 3.0
    var cornerRadius: CGFloat = 4
    var fillsFrame: Bool = true
    
    // ENVIRONMENT
    // Shadow only in light mode
    @Environment(\.colorScheme) private var colorScheme
    
    // 2. VIEW
    var body: some View {
        
        // --- BACKGROUND SHAPE
        // Sets the cover's size from the aspect ratio. The image goes in an
        // overlay, so a filled image can't push the cover bigger than this.
        //TODO: change to asset
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(.clear)
            .aspectRatio(aspectRatio, contentMode: .fit)
            .overlay {
            
                // --- COVER IMAGE
                if let url {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case let .success(image):
                            if fillsFrame {
                                image.resizable().scaledToFill()
                            } else {
                                image.resizable().scaledToFit()
                            }
                        case .empty:
                            ProgressView()
                        case .failure:
                            placeholder
                        @unknown default:
                            placeholder
                        }
                    }
                } else {
                    placeholder
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            // LIFTED SHADOW (light only): shared values from CardShadow in AppTheme
            .cardShadow(colorScheme != .dark)
    }
    
    /**
     URL
     The cover link as a URL, or nil if it is missing or invalid.
     */
    private var url: URL? {
        guard let urlString else { return nil }
        return URL(string: urlString)
    }
    
    /**
     PLACEHOLDER
     Shown when there is no cover or it fails to load.
     */
    private var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.brandSurfaceSecondary)
            
            Image(systemName: "book.closed")
                //DYNAMIC TYPING
                // Fits the cover's width, then shrinks to 40% of it, so the
                // icon always scales with the cover without needing its size.
                .resizable()
                .scaledToFit()
                .scaleEffect(0.4)
                .foregroundStyle(Color.brandOnSurface)
        }
    }
}
