//
//  Book.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import Foundation

// MARK: - Open Library API Response Models

/// top level response from Open Library Search API.
/// Matches: https://openlibrary.org/dev/docs/api/search
struct BookSearchResponse: Codable {
    let numFound: Int?
    let start: Int?
    let docs: [BookDoc]?
}

/// a single document from Open Library search results
struct BookDoc: Codable {
    let key: String?
    let title: String?
    let authorName: [String]?
    let authorKey: [String]?
    let publisher: [String]?
    let coverI: Int?
    let firstPublishYear: Int?
    let editionCount: Int?
    let firstSentence: [String]?

    enum CodingKeys: String, CodingKey {
        case key
        case title
        case authorName       = "author_name"
        case authorKey        = "author_key"
        case publisher
        case coverI           = "cover_i"
        case firstPublishYear = "first_publish_year"
        case editionCount     = "edition_count"
        case firstSentence    = "first_sentence"
    }
}

// MARK: - App Domain Model

/// Book model used throughout the app.
struct Book: Identifiable, Equatable, Hashable {
    let id: String
    let title: String
    let authors: [String]
    let publisher: String
    let coverURL: URL?
    let description: String?
    let firstPublishYear: Int?
    let pageCount: Int?

    /// transforms raw BookDoc from the API into app ready Book
    static func from(doc: BookDoc) -> Book {
        let coverURL: URL? = {
            guard let coverId = doc.coverI else { return nil }
            return URL(string: "https://covers.openlibrary.org/b/id/\(coverId)-M.jpg")
        }()

        return Book(
            id: doc.key ?? UUID().uuidString,
            title: doc.title ?? "Untitled",
            authors: doc.authorName ?? ["Unknown Author"],
            publisher: doc.publisher?.first ?? "Unknown Publisher",
            coverURL: coverURL,
            description: doc.firstSentence?.first,
            firstPublishYear: doc.firstPublishYear,
            pageCount: nil
        )
    }
}
