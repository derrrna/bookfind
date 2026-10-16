//
//  BookCoverView.swift
//  BookFind
//
//  Created by Danna Pabayo on 6/10/2026.
//

import SwiftUI

/**
 Shows the cover of a book. Resizable through its properties.
 */
struct BookCoverView: View {
    
    // 1. INPUT
    let urlString: String?
    let width: CGFloat
    let height: CGFloat
    var cornerRadius: CGFloat = 4
    var fillsFrame: Bool = true
    
    // 2. VIEW
    var body: some View {
        
        ZStack {
            
            // --- BACKGROUND SHAPE
            //TODO: change to asset
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(.clear)
            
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
        // Guards against a zero or negative size during the first layout pass.
        .frame(width: max(width, 1), height: max(height, 1))
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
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
                // DYNAMIC TYPE: resizes the icon with max size specified
                //DYNAMIC TYPING
                // Never smaller than the 11pt iOS minimum.
                .font(.system(size: max(height * 0.3, 11)))
                .foregroundStyle(Color.brandOnSurface)
        }
    }
}
