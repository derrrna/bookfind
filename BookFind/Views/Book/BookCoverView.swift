//
//  BookCover.swift
//  BookFind
//
//  Created by Danna Pabayo on 6/10/2026.
//

import SwiftUI

/**
 TODO: write here
 */
struct BookCoverView: View {

    let urlString: String?
    let width: CGFloat
    let height: CGFloat
    var cornerRadius: CGFloat = 4
    var fillsFrame: Bool = true

    private var url: URL? {
        guard let urlString else { return nil }
        return URL(string: urlString)
    }

    var body: some View {

        ZStack {

            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(.gray.opacity(0.35))

            if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case let .success(image):
                        if fillsFrame {
                            image.resizable().scaledToFill()
                        } else {
                            image.resizable().scaledToFit()
                        }
                    case .empty:
                        ProgressView()
                    case .failure:
                        placeholder
                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    private var placeholder: some View {
        Image(systemName: "book.closed")
            .font(.system(size: height * 0.3))
            .foregroundStyle(.secondary)
    }
}

#Preview {
    HStack(spacing: 16) {
        BookCoverView(urlString: nil, width: 70, height: 100)
        BookCoverView(urlString: nil, width: 180, height: 260, cornerRadius: 8, fillsFrame: false)
    }
}
