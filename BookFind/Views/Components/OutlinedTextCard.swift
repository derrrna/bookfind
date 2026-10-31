//
//  OutlinedTextCard.swift
//  BookFind
//
//  Created by Danna Pabayo on 31/10/2026.
//

import SwiftUI

struct OutlinedTextCard: View {

    let title: String
    let text: Text

    var body: some View {

        VStack(alignment: .leading, spacing: 4) {

            Text(title)
                .font(.headline)
                .foregroundStyle(Color.brandPrimary)

            text
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .outlinedCard()
    }
}
