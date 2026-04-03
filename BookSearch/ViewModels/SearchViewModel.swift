//
//  SearchViewModel.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import SwiftUI
import Combine

// MARK: - Search View Model

/// manages the book search workflow, holds the search query, triggers API calls, tracks loading/error state, and stores results

@MainActor
final class SearchViewModel: ObservableObject {

    // MARK: Published State

    @Published var query: String = ""
    @Published var results: [Book] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var hasSearched: Bool = false

    // MARK: Private

    private let apiService: BookAPIService
    private var searchTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()

    // MARK: Init

    init(apiService: BookAPIService = .shared) {
        self.apiService = apiService
        setupDebounce()
    }

    // MARK: - Debounced Search

    /// listens to query changes and triggers a search after a 600ms pause, check this, may want to decrease time
    private func setupDebounce() {
        $query
            .debounce(for: .milliseconds(600), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] newQuery in
                self?.performSearch(query: newQuery)
            }
            .store(in: &cancellables)
    }

    // MARK: - Perform Search

    /// executes the API search, updating published state throughout
    func performSearch(query: String) {
        searchTask?.cancel()

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            results = []
            hasSearched = false
            errorMessage = nil
            return
        }

        /// require at least 3 characters to reduce API errors on very short queries
        guard trimmed.count >= 3 else {
            return
        }

        searchTask = Task {
            isLoading = true
            errorMessage = nil
            hasSearched = true

            do {
                let books = try await apiService.searchBooks(query: trimmed)
                guard !Task.isCancelled else { return }
                results = books
            } catch {
                guard !Task.isCancelled else { return }
                errorMessage = error.localizedDescription
                results = []
            }

            isLoading = false
        }
    }

    /// clears the search field and results
    func clearSearch() {
        query = ""
        results = []
        hasSearched = false
        errorMessage = nil
    }
}
