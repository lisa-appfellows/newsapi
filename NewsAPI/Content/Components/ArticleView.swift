//
//  ArticleView.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import SwiftUI

struct ArticleView: View {
    let article: NewsArticle

    @State private var isPresenting = false

    var body: some View {
        CardButton(isPresenting: $isPresenting) {
            VStack(spacing: 0) {
                NetworkImage(urlString: article.urlToImage, height: 240)
                Divider()
                VStack(alignment: .leading, spacing: 8) {
                    if let sourceName = article.sourceName {
                        SourceRow(sourceName: sourceName)
                    }
                    TitleRow(title: article.title)
                    MetadataRow(
                        author: article.author,
                        publishedAt: article.publishedAt
                    )
                    if let description = article.description {
                        DescriptionRow(description: description)
                            .padding(.top, 8)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .shadow(radius: 10)
        }
        .fullScreenCover(isPresented: $isPresenting) {
            HostView(urlString: article.url)
        }
    }
}

private struct CardButton<Content: View>: View {
    @Binding var isPresenting: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        Button {
            isPresenting = true
        } label: {
            content()
        }
        .buttonStyle(.plain)
    }
}

private struct SourceRow: View {
    let sourceName: String

    var body: some View {
        Text(sourceName)
            .textCase(.uppercase)
            .tracking(1.8)
            .font(.system(.caption2, design: .serif, weight: .semibold))
            .foregroundStyle(.tint)
    }
}

private struct TitleRow: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(.title2, design: .serif, weight: .semibold))
            .lineLimit(2)
    }
}

private struct MetadataRow: View {
    let author: String?
    let publishedAt: String?

    private var publishedDate: Date? {
        guard let publishedAt else { return nil }
        return DateSupport.date(from: publishedAt)
    }

    private var containsBoth: Bool {
        author != nil ||
        publishedDate != nil
    }

    var body: some View {
        HStack(spacing: 8) {
            if let author { Text(author) }
            if containsBoth { Text(verbatim: "•") }
            if let publishedDate { Text(publishedDate, style: .date) }
        }
        .font(.system(.caption2))
        .foregroundStyle(.secondary)
    }
}

private struct DescriptionRow: View {
    let description: String

    var body: some View {
        Text(description)
            .font(.subheadline)
            .foregroundStyle(.primary.opacity(0.8))
            .lineSpacing(4)
            .lineLimit(3)
    }
}

#Preview {
    ArticleView(article: Fixtures.makeArticle(index: 8))
        .padding()
}
