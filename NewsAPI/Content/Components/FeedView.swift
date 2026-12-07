//
//  FeedView.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-06.
//

import SwiftUI

@MainActor
struct FeedView: View {
    @Bindable var loader: FeedLoader
    let newsFeed: NewsFeed
    let query: NewsQuery

    var body: some View {
        List {
            FeedFailureBanner(
                loadingBanner: loader.loadingBanner,
                onRetry: { loader.load(query) }
            )
            Section {
                ArticlesView(
                    newsFeed: newsFeed,
                    loadingBanner: loader.loadingBanner,
                    onLoadMore: { loader.loadMore(query) }
                )

                if loader.canLoadMore {
                    EndOfArticlesView(
                        loadingBanner: loader.loadingBanner,
                        onLoadMore: { loader.loadMore(query) }
                    )
                }
            } header: {
                HStack {
                    Spacer()
                    Text(LocalKey.totalResults(newsFeed.totalResults))
                }
            }
        }
        .listStyle(.plain)
        .refreshable { await loader.loadAsync(query) }
    }
}

private struct FeedFailureBanner: View {
    let loadingBanner: LoadingBanner?
    let onRetry: () -> Void

    var body: some View {
        if let loadingBanner, isValid(loadingBanner) {
            BannerView(
                banner: loadingBanner,
                action: onRetry
            )
        }
    }

    private func isValid(_ banner: LoadingBanner) -> Bool {
        banner == .offline ||
        banner == .failedToLoad
    }
}

private struct ArticlesView: View {
    let newsFeed: NewsFeed
    let loadingBanner: LoadingBanner?
    let onLoadMore: () -> Void

    private var list: [EnumeratedSequence<[NewsArticle]>.Element] {
        Array(newsFeed.articles.enumerated())
    }

    var body: some View {
        ForEach(list, id: \.element) { index, article in
            ArticleView(article: article)
                .listRowStyle()
                .onAppear {
                    callLoadMoreIfNeeded(at: index)
                }
        }
    }

    private func callLoadMoreIfNeeded(at index: Int) {
        if index >= (newsFeed.articles.count - 4),
            loadingBanner != nil {
            onLoadMore()
        }
    }
}

private struct EndOfArticlesView: View {
    let loadingBanner: LoadingBanner?
    let onLoadMore: () -> Void

    var body: some View {
        if let loadingBanner, isValid(loadingBanner) {
            BannerView(
                banner: loadingBanner,
                action: onLoadMore
            )
            .listRowStyle()
        } else {
            HStack {
                Spacer()
                ProgressView()
                Spacer()
            }
            .onAppear { onLoadMore() }
            .listRowStyle()
        }
    }

    private func isValid(_ banner: LoadingBanner) -> Bool {
        banner == .offline ||
        banner == .failedToLoadMore
    }
}

#Preview {
    FeedView(
        loader: PreviewSupport.feedLoader,
        newsFeed: PreviewSupport.newsFeed,
        query: PreviewSupport.query
    )
}
