//
//  BookSearch.swift
//  BookFind
//
//  Created by Danna Pabayo on 17/10/2026.
//

import Foundation

/**
 BookSearch (searches Google Books and decodes the results).
 Uses the Google Books API.
 */
struct BookSearch {
    
    // 1. TYPES
    
    /**
     Errors that can happen while searching Google Books.
     */
    enum SearchError: LocalizedError {
    
        case invalidResponse
        case missingAPIKey
        case requestFailed(statusCode: Int)
    
        var errorDescription: String? {
            switch self {
            case .invalidResponse:
                return "Google Books returned an invalid response."
            case .missingAPIKey:
                return "No Google Books API key found. Check Secrets.xcconfig."
            case let .requestFailed(statusCode):
                return "Google Books returned HTTP \(statusCode)."
            }
        }
    }
    
    // 2. CONSTANTS
    
    // API
    // 40 is the highest Google Books accepts
    private static let maximumResults = 40

    // Single-book lookups (recommendations) only need a few candidates
    private static let lookupResults = 10

    // Partial response: only the keys GoogleBookData decodes
    private static let responseFields = "items(id,volumeInfo(title,authors,industryIdentifiers,imageLinks,publishedDate,pageCount,description,categories))"

    // 3. REQUESTS
    
    /**
     API KEY
     Set in Secrets.xcconfig and passed through Info.plist. Nil if missing or empty.
     */
    private var apiKey: String? {
        let key = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_BOOKS_API_KEY") as? String
        return (key?.isEmpty == false) ? key : nil
    }
    
    /**
     REQUEST BOOKS
     Builds the Google Books URL for a title search and decodes the books from the response.
     Author is optional: given (recommendations), the search also matches the author.
     maxResults: nil means 40 (search screen); lookups ask for fewer.
     */
    func requestBooks(named title: String, author: String? = nil, maxResults: Int? = nil) async throws -> [GoogleBookData] {
        
        guard let apiKey else {
            throw SearchError.missingAPIKey
        }
        
        // QUERY: plain words, title then author. No intitle:/inauthor: since Oct 2026 they often return nothing
        var query = title
        if let author, author.isEmpty == false {
            query += " \(author)"
        }
        
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.googleapis.com"
        components.path = "/books/v1/volumes"
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "maxResults", value: "\(maxResults ?? Self.maximumResults)"),
            URLQueryItem(name: "printType", value: "books"),
            URLQueryItem(name: "langRestrict", value: "en"),
            URLQueryItem(name: "orderBy", value: "relevance"),
            URLQueryItem(name: "fields", value: Self.responseFields),
            URLQueryItem(name: "key", value: apiKey),
        ]
        
        guard let url = components.url else {
            throw SearchError.invalidResponse
        }
        
        let (data, response) = try await loadData(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw SearchError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw SearchError.requestFailed(statusCode: httpResponse.statusCode)
        }
        
        let books = try JSONDecoder().decode(SearchResponse.self, from: data).books ?? []

        // TEMP: an empty result, show the query sent and what Google sent back
        if books.isEmpty {
            print("TEMP EMPTY QUERY:", query)
            print("TEMP EMPTY RESPONSE:", String(decoding: data.prefix(300), as: UTF8.self))
        }

        // Google Books can return the same book more than once in one search,
        // and ForEach needs every ID to be unique, so keep only the first copy of each
        var seenIDs = Set<String>()
        return books.filter { seenIDs.insert($0.id).inserted }
    }
    
    /**
     REQUEST BOOK
     Finds one book by title and author: the closest match among the results, or nil if nothing matches.
     */
    func requestBook(named title: String, author: String?) async throws -> GoogleBookData? {

        // FULL AUTHOR NAME in the query, more words for Google to match on
        let books = try await requestBooks(named: title, author: author, maxResults: Self.lookupResults)
        return bestMatch(for: title, by: author, in: books)
    }

    /**
     BEST MATCH
     Only results by the author (surname check), then: exact title, title that starts with it ("... and Other Stories"), first result.
     Nil if an author is given and no result is by them.
     */
    private func bestMatch(for title: String, by author: String?, in books: [GoogleBookData]) -> GoogleBookData? {

        let wanted = normalised(title)

        // SURNAME: "J. L. Carr" -> "carr", compared as a whole word so "Carr" doesn't match "Carroll"
        let surname = author.flatMap { normalised($0).split(separator: " ").last.map(String.init) }

        let candidates = books.filter { book in
            guard let surname else { return true }
            return (book.authors ?? []).contains { normalised($0).split(separator: " ").contains(Substring(surname)) }
        }

        return candidates.first { normalised($0.title) == wanted }
            ?? candidates.first { normalised($0.title).hasPrefix(wanted) }
            ?? candidates.first
    }

    /**
     NORMALISED
     Lowercase, letters/numbers/spaces only, single spaces: "The Passion According to G.H." -> "the passion according to gh"
     */
    private func normalised(_ text: String) -> String {

        let kept = text.lowercased().filter { $0.isLetter || $0.isNumber || $0 == " " }
        return kept.split(separator: " ").joined(separator: " ")
    }

    /**
     LOAD DATA
     Downloads the response. If the secure connection fails, retries once with a fresh session.
     */
    private func loadData(from url: URL) async throws -> (Data, URLResponse) {
        do {
            return try await URLSession.shared.data(from: url)
            
        } catch let error as URLError where error.code == .secureConnectionFailed {
            
            let configuration = URLSessionConfiguration.ephemeral
            configuration.waitsForConnectivity = true
            configuration.timeoutIntervalForRequest = 30
            
            let retrySession = URLSession(configuration: configuration)
            defer { retrySession.finishTasksAndInvalidate() }
            return try await retrySession.data(from: url)
        }
    }
}

// ADDITIONAL

/**
 SEARCH RESPONSE
 Google Books' reply, a JSON. Tells Decoder  to read only that list (renamed to books)
and ignore everything else.
 */
private struct SearchResponse: Decodable {
    
    let books: [GoogleBookData]?
    
    private enum CodingKeys: String, CodingKey {
        case books = "items"
    }
}
