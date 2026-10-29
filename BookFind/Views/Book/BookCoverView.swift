//
//  BookCoverView.swift
//  BookFind
//
//  Created by Danna Pabayo on 6/10/2026.
//

import SwiftUI

/**
 BookCoverView (cover image of a book).
 */
struct BookCoverView: View {

    // Book url string.
    let urlString: String?
    
    // Width divided by height. Default is a 2:3 book cover.
    var aspectRatio: CGFloat = 2.0 / 3.0
    var cornerRadius: CGFloat = 4
    var fillsFrame: Bool = true
    
    var body: some View {
        
        // --- BACKGROUND SHAPE
        RoundedRectangle(cornerRadius: cornerRadius)
        
            .fill(.clear)
            .aspectRatio(aspectRatio, contentMode: .fit)
        
            // --- COVER IMAGE (as overlay)
            .overlay {
            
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
            // LIFTED SHADOW (light mode only)
            .cardShadow()
    }
    
    /**
     The cover link as a URL, or nil if it is missing or invalid.
     */
    private var url: URL? {
        guard let urlString else { return nil }
        return URL(string: urlString)
    }
    
    /**
     Placeholder shown when there is no cover or it fails to load.
     */
    private var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.brandSurfaceSecondary)
            
            Image(systemName: "book.closed")
                .resizable()
                .scaledToFit()
                .scaleEffect(0.4)
                .foregroundStyle(Color.brandOnSurface)
        }
    }
}
