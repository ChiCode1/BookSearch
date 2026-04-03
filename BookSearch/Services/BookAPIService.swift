//
//  BookAPIService.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import Foundation

// MARK: - API Errors

enum BookAPIError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case invalidResponse(Int)
    case noResults

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid search URL."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to parse results: \(error.localizedDescription)"
        case .invalidResponse(let code):
            return "Server returned status \(code). The Open Library API may be temporarily unavailable. Please try again."
        case .noResults:
            return "No results found."
        }
    }
}

// MARK: - Book API Service

/// manages all network requests to the Open Library Search API
///
/// API Docs: https://openlibrary.org/dev/docs/api/search
///
/// URL format
///   https://openlibrary.org/search.json?q=the+lord+of+the+rings
final class BookAPIService {

    static let shared = BookAPIService()

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        self.session = URLSession(configuration: config)
    }

    /// searches Open Library for books matching given query.
    /// - Parameter query: The user's search string.
    /// - Returns: An array of Book models.
    func searchBooks(query: String) async throws -> [Book] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        // Build URL exactly as documented: https://openlibrary.org/search.json?q=<query>&limit=20&fields=key,title,author_name,publisher,cover_i,first_publish_year,first_sentence
        let urlString = "https://openlibrary.org/search.json"
            + "?q=\(trimmed.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? trimmed)"
            + "&limit=20"
            + "&fields=key,title,author_name,publisher,cover_i,first_publish_year,first_sentence"

        guard let url = URL(string: urlString) else {
            throw BookAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue(
            "BookSearchApp/1.0 (iOS; CS4153; contact@university.edu)",
            forHTTPHeaderField: "User-Agent"
        )

        // attempt request with one retry for 422 errors
        let data = try await fetchWithRetry(request: request, retries: 1)

        let searchResponse: BookSearchResponse
        do {
            let decoder = JSONDecoder()
            searchResponse = try decoder.decode(BookSearchResponse.self, from: data)
        } catch {
            throw BookAPIError.decodingError(error)
        }

        guard let docs = searchResponse.docs else { return [] }
        return docs.map { Book.from(doc: $0) }
    }

    /// performs URL request with optional retries for server errors
    private func fetchWithRetry(request: URLRequest, retries: Int) async throws -> Data {
        var lastError: Error?

        for attempt in 0...(retries) {
            do {
                let (data, response) = try await session.data(for: request)

                if let httpResponse = response as? HTTPURLResponse {
                    /// success
                    if (200...299).contains(httpResponse.statusCode) {
                        return data
                    }

                    /// if 422 or 5xx and we have retries left, wait and retry
                    if attempt < retries &&
                       (httpResponse.statusCode == 422 || httpResponse.statusCode >= 500) {
                        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
                        continue
                    }

                    throw BookAPIError.invalidResponse(httpResponse.statusCode)
                }

                return data
            } catch let error as BookAPIError {
                throw error
            } catch {
                lastError = error
                if attempt < retries {
                    try await Task.sleep(nanoseconds: 1_000_000_000)
                    continue
                }
            }
        }

        throw BookAPIError.networkError(lastError ?? URLError(.unknown))
    }
}
