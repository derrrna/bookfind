//
//  ToggleIconButton.swift
//  BookFind
//
//  Created by Danna Pabayo on 29/10/2026.
//

import SwiftUI

/**
 TOGGLE ICON BUTTON
 Round icon button that switches between an outline and a filled SF Symbol (e.g. star, heart).
 */
struct ToggleIconButton: View {
    
    let title: String
    let systemImage: String
    let isOn: Bool
    let accessibilityLabel: String
    let action: () -> Void
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        
        Button(action: action) {
            
            // ACCESSIBILITY SIZES: icon with word to show its button
            if dynamicTypeSize.isAccessibilitySize {
                Label(title, systemImage: systemImage)
                    .foregroundStyle(.white)
            } else {
                Image(systemName: systemImage)
                    .foregroundStyle(.white)
            }
        }
        // FILL: filled symbol when on, outline when off
        .symbolVariant(isOn ? .fill : .none)
        .accessibilityLabel(accessibilityLabel)
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(dynamicTypeSize.isAccessibilitySize ? .roundedRectangle : .circle)
        
        // BOUNCE: the symbol bounces once each time it is toggled
        .symbolEffect(.bounce, value: isOn)
    }
}
