//
//  FavoritesViewModel.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import SwiftUI
import Combine

// MARK: - Favorites View Model

/// manages list of favorite books
/// provides add / remove / toggle functionality backed by Core Data persistence
@MainActor
final class FavoritesViewModel: ObservableObject {

    // MARK: Published State

    @Published var favorites: [Book] = []

    // MARK: Private

    private let storageService: CoreDataStorageService

    // MARK: Init

    init(storageService: CoreDataStorageService = .shared) {
        self.storageService = storageService
        loadFavorites()
    }

    // MARK: - Load

    /// fetches all favorites from Core Data and updates published list
    func loadFavorites() {
        favorites = storageService.fetchFavorites()
    }

    // MARK: - Toggle

    /// adds the book if it isn't a favorite or removes it if it already is
    func toggleFavorite(_ book: Book) {
        if isFavorite(id: book.id) {
            removeFavorite(id: book.id)
        } else {
            addFavorite(book)
        }
    }

    // MARK: - Add

    /// saves book to favorites and refreshes list
    func addFavorite(_ book: Book) {
        storageService.saveFavorite(book)
        loadFavorites()
    }

    // MARK: - Remove

    /// deletes a book from favorites by ID and refreshes the list
    func removeFavorite(id: String) {
        storageService.deleteFavorite(id: id)
        loadFavorites()
    }

    /// removes favorites at the given index offsets
    func removeFavorites(at offsets: IndexSet) {
        for index in offsets {
            let book = favorites[index]
            storageService.deleteFavorite(id: book.id)
        }
        loadFavorites()
    }

    // MARK: - Check

    /// returns true if the book with the given ID is in the favorites list
    func isFavorite(id: String) -> Bool {
        favorites.contains { $0.id == id }
    }
}
