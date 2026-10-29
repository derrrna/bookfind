//
//  BookRowView.swift
//  BookFind
//
//  Created by Danna Pabayo on 6/10/2026.
//

import SwiftUI

/**
 One book row as it appears in a list.
 */
struct BookRowView: View {
    
    let book: Book
    
    // Dynamic typing
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .headline) private var coverWidth: CGFloat = 40
    
    var body: some View {
        
        // Layout changes for accessibility
        let layout = AnyLayout.adaptive(isVertical: dynamicTypeSize.isAccessibilitySize)
        
        return layout {
            
            // --- BOOK COVER
            BookCoverView(urlString: book.coverImage)
                .frame(width: min(coverWidth, 72))
            
            // --- TITLE + AUTHOR
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title.capitalized)
                    .font(.headline)
                    .foregroundStyle(Color.brandPrimary)
                
                if let formattedAuthors = book.formattedAuthors {
                    Text(formattedAuthors)
                        .font(.subheadline)
                        .foregroundStyle(Color.brandSecondaryText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        
    }
}
