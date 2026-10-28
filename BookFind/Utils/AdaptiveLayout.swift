//
//  Extensions.swift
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
