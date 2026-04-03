//
//  BookRowView.swift
//  BookSearch
//
//  Created by Malachi on 4/3/26.
//

import SwiftUI

// MARK: - Book Row View

/// single row displaying a book's cover, title, authors, publisher, and year
/// includes a toggleable favorite button.
struct BookRowView: View {

    let book: Book
    let isFavorite: Bool
    let onToggleFavorite: () -> Void

    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 14) {
                BookCoverView(url: book.coverURL, size: 52)

                /// book info
                VStack(alignment: .leading, spacing: 3) {
                    Text(book.title)
                        .font(.custom("Georgia", size: 15))
                        .fontWeight(.semibold)
                        .foregroundColor(Color(hex: "1A1A2E"))
                        .lineLimit(isExpanded ? nil : 2)

                    Text(book.authors.prefix(2).joined(separator: ", "))
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)

                    HStack(spacing: 6) {
                        Text(book.publisher)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary.opacity(0.7))

                        if let year = book.firstPublishYear {
                            Text("·")
                                .foregroundColor(.secondary.opacity(0.4))
                            Text(String(year))
                                .font(.system(size: 12))
                                .foregroundColor(.secondary.opacity(0.7))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                /// favorite button
                Button(action: onToggleFavorite) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 20))
                        .foregroundColor(isFavorite ? .red : .gray)
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(.plain)
            }

            /// expandable description
            if isExpanded, let description = book.description {
                Text(description)
                    .font(.system(size: 13))
                    .foregroundColor(Color(hex: "4B5563"))
                    .italic()
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(Color(hex: "D4A574").opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .inset(by: 0.5)
                            .stroke(Color(hex: "D4A574").opacity(0.2), lineWidth: 1)
                    )
                    .padding(.top, 10)
                    .padding(.leading, 66) /// align with text, not cover **fixed**
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .onTapGesture {
            if book.description != nil {
                withAnimation(.easeInOut(duration: 0.25)) {
                    isExpanded.toggle()
                }
            }
        }
    }
}
