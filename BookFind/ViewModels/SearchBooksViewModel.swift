//
//  SearchBooksViewModel.swift
//  BookFind
//
//  Created by Danna Pabayo on 23/9/2026.
//

import Foundation
import Observation

private struct SearchResponse: Decodable {
    let books: [GoogleBookData]?

    private enum CodingKeys: String, CodingKey {
        case books = "items"
    }
}


@MainActor
@Observable
final class SearchBooksViewModel {

    var searchText = ""
    private(set) var searchResults: [GoogleBookData] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var selectedIDs: Set<GoogleBookData.ID> = []

    @ObservationIgnored private var searchTask: Task<Void, Never>?

    // 40 is highest Google Books accepts
    private static let maximumResults = 40

    
    //TODO: maybe add the error handling here?
    private enum SearchError: LocalizedError {
        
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


    // API KEY, set in Secrets.xcconfig and passed through Info.plist
    private var apiKey: String? {
        let key = Bundle.main.object(forInfoDictionaryKey: "GOOGLE_BOOKS_API_KEY") as? String
        return (key?.isEmpty == false) ? key : nil
    }


    func search() {

        searchTask?.cancel()
        searchResults.removeAll()
        selectedIDs.removeAll()
        errorMessage = nil

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard query.isEmpty == false else {
            isLoading = false
            return
        }

        isLoading = true

        searchTask = Task {
            defer {
                if Task.isCancelled == false {
                    isLoading = false
                }
            }

            do {
                searchResults = try await requestBooks(named: query)
            } catch is CancellationError {
                return
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }


    private func requestBooks(named title: String) async throws -> [GoogleBookData] {

        guard let apiKey else {
            throw SearchError.missingAPIKey
        }

        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.googleapis.com"
        components.path = "/books/v1/volumes"
        components.queryItems = [
            URLQueryItem(name: "q", value: "intitle:\(title)"),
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

        return try JSONDecoder().decode(SearchResponse.self, from: data).books ?? []
    }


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


    func toggleSelection(for book: GoogleBookData) {
        if selectedIDs.contains(book.id) {
            selectedIDs.remove(book.id)
        } else {
            selectedIDs.insert(book.id)
        }
    }

    var selectedBooks: [GoogleBookData] {
        searchResults.filter { selectedIDs.contains($0.id) }
    }

}
