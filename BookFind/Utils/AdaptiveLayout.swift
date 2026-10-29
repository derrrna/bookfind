//
//  AdaptiveLayout.swift
//  BookFind
//
//  Created by Danna Pabayo on 29/10/2026.
//

import SwiftUI

extension AnyLayout {
    
    /**
     ADAPTIVE
     Picks a vertical or horizontal stack, keeping the subviews' state when it switches (SwiftUI AnyLayout).
     Defaults are the most used layout: stacked and leading aligned at accessibility sizes, side by side otherwise.
     */
    static func adaptive(
        isVertical: Bool,
        vertical: VStackLayout = VStackLayout(alignment: .leading, spacing: 8),
        horizontal: HStackLayout = HStackLayout(spacing: 12)
    ) -> AnyLayout {
        isVertical ? AnyLayout(vertical) : AnyLayout(horizontal)
    }
}

/**
 ADAPTIVE LABELED CONTENT STYLE
 Label on the left and value on the right, or the value under the label at accessibility text sizes.
 Apply with .labeledContentStyle(.adaptive).
 */
struct AdaptiveLabeledContentStyle: LabeledContentStyle {
    
    func makeBody(configuration: Configuration) -> some View {
        AdaptiveLabeledContent(configuration: configuration)
    }
}

extension LabeledContentStyle where Self == AdaptiveLabeledContentStyle {
    
    /**
     ADAPTIVE
     Shortcut so call sites can write .labeledContentStyle(.adaptive).
     */
    static var adaptive: AdaptiveLabeledContentStyle {
        AdaptiveLabeledContentStyle()
    }
}

/**
 ADAPTIVE LABELED CONTENT
 The layout behind AdaptiveLabeledContentStyle. A separate view so it can read the text size from the environment.
 */
private struct AdaptiveLabeledContent: View {
    
    // INPUT
    let configuration: LabeledContentStyleConfiguration
    
    // ENVIRONMENT
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        
        let isLarge = dynamicTypeSize.isAccessibilitySize
        
        // LAYOUT: side by side, or stacked at accessibility text sizes
        let layout = AnyLayout.adaptive(
            isVertical: isLarge,
            vertical: VStackLayout(alignment: .leading, spacing: 6)
        )
        
        return layout {
            
            configuration.label
            
            // only side by side needs the gap pushing the value right
            if isLarge == false {
                Spacer(minLength: 12)
            }
            
            configuration.content
                .multilineTextAlignment(isLarge ? .leading : .trailing)
        }
    }
}
