//
//  BrandHeader.swift
//  BookFind
//

import SwiftUI

/**
 Red page header used in place of the navigation title on the
 top level screens. The background runs up behind the status bar.
 */
struct BrandHeader: View {

    let title: String
    var subtitle: String? = nil

    var body: some View {

        VStack(alignment: .leading, spacing: 2) {

            Text(title)
                .font(.largeTitle.bold())
                .foregroundStyle(Color.brandOnSurface)

            if let subtitle {
                Text(subtitle)
                    .font(.title3)
                    .foregroundStyle(Color.brandOnSurface.opacity(0.9))
            }
        }
        //DYNAMIC TYPING
        // Without this the list below compresses the header and the subtitle
        // truncates to one line instead of wrapping.
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 20)
        .background(
            Color.brandSurface
                // Landscape puts safe-area insets on the sides, so the band
                // has to ignore those too or white gaps show at each edge.
                .ignoresSafeArea(edges: [.top, .horizontal])
        )
    }
}

#Preview {
    VStack(spacing: 0) {
        BrandHeader(title: "Wishlist", subtitle: "10 Books")
        Spacer()
    }
    .background(Color.brandBackground)
}
