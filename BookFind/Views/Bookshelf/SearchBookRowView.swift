//
//  SearchBookRow.swift
//  BookFind
//
//  Created by Danna Pabayo on 29/10/2026.
//

import SwiftUI

/**
 Display of a single book as a search result.
 Differs from BookRowView as it hasn't been saved as Book entity.
 */
struct SearchBookRowView: View {
    
    let result: GoogleBookData
    let isSelected: Bool
    let isAlreadyOnShelf: Bool
    
    // Dynamic typing
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .headline) private var coverWidth: CGFloat = 40
    
    var body: some View {
        
        // At accessibility sizes the cover, details and icon stack instead of sharing a line
        let layout = AnyLayout.adaptive(
            isVertical: dynamicTypeSize.isAccessibilitySize,
            horizontal: HStackLayout(alignment: .top, spacing: 12)
        )
        
        return layout {
            
            // --- BOOK COVER
            BookCoverView(urlString: result.coverImage)
                .frame(width: min(coverWidth, 72))
            
            // --- BOOK DETAILS
            VStack(alignment: .leading, spacing: 4) {
                Text(result.title)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text("By \(authorText)")
                    .font(.subheadline)
                    .foregroundStyle(Color.brandSecondaryText)
                
                Text("Published \(publishDateText)")
                    .font(.subheadline)
                    .foregroundStyle(Color.brandSecondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // --- SELECTION ICON
            if isAlreadyOnShelf {
                // greyed out like a disabled button, since it can't be selected again
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.tertiary)
            } else {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(Color.brandSecondaryText))
            }
        }
    }
    
    /**
     AUTHOR TEXT
     Authors joined into one line, or a fallback if there are none.
     */
    private var authorText: String {
        result.authors?.joined(separator: ", ") ?? "Unknown author"
    }
    
    /**
     PUBLISH DATE TEXT
     Publish date, or a fallback if there is none.
     */
    private var publishDateText: String {
        result.publishDate ?? "Unknown publication date"
    }
}
