//
//  Contentview.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import SwiftUI

// MARK: - Content View (Main Tab Navigation)

/// uses a TabView to switch between book search interface and the favorites list.
struct ContentView: View {

    @StateObject private var favoritesVM = FavoritesViewModel()

    var body: some View {
        TabView {
            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }

            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }
                .badge(favoritesVM.favorites.count)
        }
        .tint(Color(hex: "D4A574"))
        .environmentObject(favoritesVM)
    }
}

// MARK: - Preview

#Preview {
    ContentView()
        .environment(
            \.managedObjectContext,
            PersistenceController.preview.viewContext
        )
}
