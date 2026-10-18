//
//  BookSearch.swift
//  BookFind
//
//  Created by Danna Pabayo on 17/10/2026.
//

import Foundation

/**
 BookSearch (searches Google Books and decodes the results).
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
     */
    func requestBooks(named title: String, author: String? = nil) async throws -> [GoogleBookData] {
        
        guard let apiKey else {
            throw SearchError.missingAPIKey
        }
        
        // QUERY: title only, or title + author when an author is given
        var query = "intitle:\(title)"
        if let author, author.isEmpty == false {
            query += " inauthor:\(author)"
        }
        
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.googleapis.com"
        components.path = "/books/v1/volumes"
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "maxResults", value: "\(Self.maximumResults)"),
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
        
        // Google Books can return the same book more than once in one search,
        // and ForEach needs every ID to be unique, so keep only the first copy of each
        var seenIDs = Set<String>()
        return books.filter { seenIDs.insert($0.id).inserted }
    }
    
    /**
     REQUEST BOOK
     Finds one book by title and author: the first Google Books result, or nil if nothing matches.
     */
    func requestBook(named title: String, author: String?) async throws -> GoogleBookData? {
        
        // SURNAME ONLY: "J.M. Coetzee" and "J. M. Coetzee" both become "Coetzee", so spacing can't cause a miss
        let surname = author?.split(separator: " ").last.map(String.init)
        
        return try await requestBooks(named: title, author: surname).first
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
