//
//  SectionHeaderButton.swift
//  BookFind
//
//  Created by Danna Pabayo on 29/10/2026.
//

import SwiftUI

/**
 SECTION HEADER BUTTON
 A list section header: title on the left, a text + symbol button on the right.
 Used for 'Bookshelf + Add' and 'Recommendations + Find'
 */
struct SectionHeaderButton: View {
    
    let title: String
    let buttonTitle: String
    let systemImage: String
    let accessibilityLabel: String
    let action: () -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        
        // HEADER LAYOUT: title and button side by side, or stacked with the button underneath at accessibility text sizes
        let layout = AnyLayout.adaptive(
            isVertical: dynamicTypeSize.isAccessibilitySize,
            horizontal: HStackLayout()
        )
        
        return layout {
            
            Text(title)
                .foregroundStyle(Color.brandPrimary)
            
            // only side by side needs the gap pushing the button right
            if dynamicTypeSize.isAccessibilitySize == false {
                Spacer()
            }
            
            // Either the find or add action
            Button(action: action) {
                HStack(spacing: 4) {
                    Text(buttonTitle)
                    Image(systemName: systemImage)
                }
            }
            .accessibilityLabel(accessibilityLabel)
            .buttonBorderShape(.roundedRectangle)
            .buttonStyle(.borderedProminent)
        }
        .cardAlignedInsets()
        .padding(.bottom, ListLayout.headerToListSpacing)
    }
}
