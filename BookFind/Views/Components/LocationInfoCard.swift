//
//  LocationInfoCard.swift
//  BookFind
//
//  Created by Danna Pabayo on 29/10/2026.
//

import SwiftUI

/**
 LOCATION INFO CARD
 Card shown for the selected bookshop.
 */
struct LocationInfoCard: View {
    
    let location: BookshopLocation
    let onOpenInMaps: () -> Void
    
    // DYNAMIC TYPE
    @ScaledMetric(relativeTo: .headline) private var iconTile: CGFloat = 44
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
    
        // Accessibility changing layout
        let isLarge = dynamicTypeSize.isAccessibilitySize

        let layout = AnyLayout.adaptive(isVertical: isLarge)
        
        let textLayout = AnyLayout.adaptive(
            isVertical: isLarge,
            vertical: VStackLayout(alignment: .leading, spacing: 2),
            horizontal: HStackLayout(alignment: .firstTextBaseline, spacing: 8)
        )
        
        return VStack(spacing: 12) {
            
            layout {
                
                // --- LOCATION ICON
                Image(systemName: "mappin.and.ellipse")
                    .font(.headline)
                    .frame(width: min(iconTile, 72), height: min(iconTile, 72))
                    .background(Color.iconTileBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                
                textLayout {
                    
                    // --- LOCATION NAME
                    Text(location.title)
                        .font(.headline)
                        // Wrap onto more lines instead of truncating.
                        .fixedSize(horizontal: false, vertical: true)
                    
                    if isLarge == false {
                        Spacer(minLength: 8)
                    }
                    
                    // --- DISTANCE
                    Text(location.formattedDistance)
                        .font(.subheadline)
                        .monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .foregroundStyle(Color.brandOnSurface)
            
            // --- OPEN IN MAPS BUTTON
            Button(action: onOpenInMaps) {
                Text("Open in Maps")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
            }
            .buttonBorderShape(.roundedRectangle(radius: 12))
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .frame(maxWidth: 420, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.headerBackground)
                .shadow(radius: 4, y: 2)
        )
    }
}
