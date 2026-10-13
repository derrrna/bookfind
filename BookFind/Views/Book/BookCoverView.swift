//
//  BookCover.swift
//  BookFind
//
//  Created by Danna Pabayo on 6/10/2026.
//

import SwiftUI

/**
 Shows the cover of a book. Resizable through its properties.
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
            //TODO: change to asset
                .fill(.clear)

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
        ZStack {
            // TODO: turn into asset colour
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color(red: 148 / 255, green: 46 / 255, blue: 45 / 255))

            Image(systemName: "book.closed")
                // DYNAMIC TYPE: resizes the icon with max size specified
                //DYNAMIC TYPING
                // Never smaller than the 11pt iOS minimum.
                .font(.system(size: max(height * 0.3, 11)))
                .foregroundStyle(Color.brandBackground)
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        BookCoverView(urlString: nil, width: 70, height: 100)
        BookCoverView(urlString: nil, width: 180, height: 260, cornerRadius: 8, fillsFrame: false)
    }
}
