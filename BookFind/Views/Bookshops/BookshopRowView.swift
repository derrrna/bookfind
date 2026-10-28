//
//  BookshopRowView.swift
//  BookFind
//
//  Created by Danna Pabayo on 28/10/2026.
//

import SwiftUI

/**
 BOOKSHOP ROW
 Displays a single bookshop location.
 */
struct BookshopRow: View {
    
    // INPUT
    let location: BookshopLocation
    
    // DYNAMIC TYPING
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        
        let isLarge = dynamicTypeSize.isAccessibilitySize
        
        //DYNAMIC TYPING
        // "View in Map" sits beside the shop, or underneath it at accessibility sizes
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 4))
        
        // Distance under the name, or to the right of it at accessibility sizes
        let textLayout = isLarge
            ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
        
        return layout {
            
            Label {
                
                textLayout {
                    
                    // --- LOCATION NAME
                    Text(location.title)
                        .font(.headline)
                    
                    // --- DISTANCE AWAY
                    Text("\(location.distanceText) away")
                        .font(.subheadline)
                        .foregroundStyle(Color.brandSecondaryText)
                        .monospacedDigit()
                }
                
            } icon: {
                
                // --- LOCATION ICON
                Image(systemName: "mappin.and.ellipse")
            }
            //DYNAMIC TYPING
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // --- VIEW IN MAP
            HStack(spacing: 4) {
                
                Text("View in Map")
                
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
            }
            .foregroundStyle(Color.brandSecondaryText)
        }
        .padding(.vertical, 2)
    }
}
