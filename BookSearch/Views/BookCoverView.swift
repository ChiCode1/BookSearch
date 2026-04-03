//
//  BookCoverView.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import SwiftUI

// MARK: - Book Cover View

/// displays a book's cover image loaded with styled fallback
/// placeholder shown when no URL is provided or the image fails to load
struct BookCoverView: View {

    let url: URL?
    let size: CGFloat

    init(url: URL?, size: CGFloat = 60) {
        self.url = url
        self.size = size
    }

    var body: some View {
        Group {
            if let url = url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        placeholderView
                    case .empty:
                        ProgressView()
                            .frame(width: size, height: size * 1.4)
                    @unknown default:
                        placeholderView
                    }
                }
            } else {
                placeholderView
            }
        }
        .frame(width: size, height: size * 1.4)
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .shadow(color: .black.opacity(0.12), radius: 4, x: 0, y: 2)
    }

    // MARK: Placeholder

    private var placeholderView: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "D4A574"), Color(hex: "B8865A")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: "book.closed")
                .font(.system(size: size * 0.3))
                .foregroundColor(.white.opacity(0.7))
        }
    }
}
