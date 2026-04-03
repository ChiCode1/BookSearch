//
//  SearchView.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import SwiftUI

// MARK: - Search View

/// displays search bar and list of results from Open Library
/// each result will include a heart button to toggle favorites
struct SearchView: View {

    @StateObject private var viewModel = SearchViewModel()
    @EnvironmentObject var favoritesVM: FavoritesViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "FAF7F2")
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    searchBar
                    contentArea
                }
            }
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)

            TextField("Search books, authors...", text: $viewModel.query)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()

            if !viewModel.query.isEmpty {
                Button {
                    viewModel.clearSearch()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray.opacity(0.6))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
        .padding(.bottom, 8)
    }

    // MARK: - Content Area

    @ViewBuilder
    private var contentArea: some View {
        if viewModel.isLoading {
            loadingState
        } else if let error = viewModel.errorMessage {
            errorState(message: error)
        } else if !viewModel.hasSearched {
            emptyState
        } else if viewModel.results.isEmpty {
            noResultsState
        } else {
            resultsList
        }
    }

    // MARK: - States

    private var loadingState: some View {
        VStack(spacing: 16) {
            Spacer()
            ProgressView()
                .scaleEffect(1.2)
            Text("Searching Open Library...")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
            Spacer()
        }
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 36))
                .foregroundColor(.orange)
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            ZStack {
                Circle()
                    .fill(Color(hex: "D4A574").opacity(0.1))
                    .frame(width: 120, height: 120)

                Circle()
                    .fill(Color(hex: "D4A574").opacity(0.08))
                    .frame(width: 150, height: 150)

                Image(systemName: "books.vertical.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "D4A574"), Color(hex: "B8865A")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(spacing: 8) {
                Text("Discover Books")
                    .font(.custom("Georgia", size: 22))
                    .fontWeight(.semibold)
                    .foregroundColor(Color(hex: "1A1A2E"))

                Text("Search by title, author, or subject\npowered by Open Library")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
    }

    private var noResultsState: some View {
        VStack(spacing: 12) {
            Spacer()
            Text("🔍")
                .font(.system(size: 36))
            Text("No books found for \"\(viewModel.query)\"")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
            Spacer()
        }
    }

    // MARK: - Results List

    private var resultsList: some View {
        List {
            Section {
                ForEach(viewModel.results) { book in
                    BookRowView(
                        book: book,
                        isFavorite: favoritesVM.isFavorite(id: book.id),
                        onToggleFavorite: { favoritesVM.toggleFavorite(book) }
                    )
                }
            } header: {
                Text("\(viewModel.results.count) results")
                    .font(.system(size: 12))
                    .textCase(.uppercase)
                    .tracking(1)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}
