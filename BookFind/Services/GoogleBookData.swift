//
//  GoogleBookData.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import Foundation

/**
 The book from GoogleBooks (not converted yet).
 */
struct GoogleBookData: Decodable, Identifiable, Hashable {
 
    let id: String
    let title: String
    let authors: [String]?
    let isbn13: String?
    let coverImage: String?
    let publishDate: String?
    let pageCount: Int?
    let synopsis: String?
    let genres: [String]?
    
    private enum CodingKeys: String, CodingKey {
        case id
        case volumeInfo
    }

    private enum VolumeInfoKeys: String, CodingKey {
        case title
        case authors
        case industryIdentifiers
        case imageLinks
        case publishedDate
        case pageCount
        case description
        case categories
    }

    private enum ImageLinkKeys: String, CodingKey {
        case smallThumbnail
        case thumbnail
    }

    private struct IndustryIdentifier: Decodable {
        let type: String
        let identifier: String
    }

    /**
     Builds a GoogleBookData from Google Books' JSON, reaching into volumeInfo and keeping only the fields the app uses.
     */
    init(from decoder: Decoder) throws {

        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)

        let volumeInfo = try container.nestedContainer(
            keyedBy: VolumeInfoKeys.self,
            forKey: .volumeInfo
        )

        title = try volumeInfo.decode(String.self, forKey: .title)
        authors = try volumeInfo.decodeIfPresent([String].self, forKey: .authors)
        publishDate = try volumeInfo.decodeIfPresent(String.self, forKey: .publishedDate)
        synopsis = try volumeInfo.decodeIfPresent(String.self, forKey: .description)
        genres = try volumeInfo.decodeIfPresent([String].self, forKey: .categories)

        // ISBN13 ONLY
        let identifiers = try volumeInfo.decodeIfPresent(
            [IndustryIdentifier].self,
            forKey: .industryIdentifiers
        )
        isbn13 = identifiers?.first { $0.type == "ISBN_13" }?.identifier

        // PAGE COUNT, 0 means Google doesn't know so treat it as missing
        let pages = try volumeInfo.decodeIfPresent(Int.self, forKey: .pageCount)
        pageCount = pages == 0 ? nil : pages

        // COVER IMAGE, thumbnail first then the small one, always over https
        if let imageLinks = try? volumeInfo.nestedContainer(
            keyedBy: ImageLinkKeys.self,
            forKey: .imageLinks
        ) {
            let thumbnail = try imageLinks.decodeIfPresent(String.self, forKey: .thumbnail)
            let smallThumbnail = try imageLinks.decodeIfPresent(String.self, forKey: .smallThumbnail)

            coverImage = (thumbnail ?? smallThumbnail)?
                .replacingOccurrences(of: "http://", with: "https://")
        } else {
            coverImage = nil
        }
    }

}
