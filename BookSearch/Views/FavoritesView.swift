//
//  FavoritesView.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import SwiftUI

// MARK: - Favorites View

/// displays list of books the user has marked as favorites also supports swipe to delete and an edit mode
struct FavoritesView: View {

    @EnvironmentObject var favoritesVM: FavoritesViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "FAF7F2")
                    .ignoresSafeArea()

                if favoritesVM.favorites.isEmpty {
                    emptyState
                } else {
                    favoritesList
                }
            }
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if !favoritesVM.favorites.isEmpty {
                    EditButton()
                        .foregroundColor(Color(hex: "D4A574"))
                }
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.06))
                    .frame(width: 120, height: 120)

                Circle()
                    .fill(Color.red.opacity(0.04))
                    .frame(width: 150, height: 150)

                Image(systemName: "heart.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.red.opacity(0.6), Color.red.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(spacing: 8) {
                Text("No Favorites Yet")
                    .font(.custom("Georgia", size: 22))
                    .fontWeight(.semibold)
                    .foregroundColor(Color(hex: "1A1A2E"))

                Text("Search for books and tap the heart\nto save them here")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
    }

    // MARK: - Favorites List

    private var favoritesList: some View {
        List {
            Section {
                ForEach(favoritesVM.favorites) { book in
                    BookRowView(
                        book: book,
                        isFavorite: true,
                        onToggleFavorite: {
                            withAnimation {
                                favoritesVM.removeFavorite(id: book.id)
                            }
                        }
                    )
                }
                .onDelete { offsets in
                    withAnimation {
                        favoritesVM.removeFavorites(at: offsets)
                    }
                }
            } header: {
                Text("\(favoritesVM.favorites.count) book\(favoritesVM.favorites.count == 1 ? "" : "s") saved")
                    .font(.system(size: 12))
                    .textCase(.uppercase)
                    .tracking(1)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
}
