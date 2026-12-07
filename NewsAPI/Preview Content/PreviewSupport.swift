//
//  PreviewSupport.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

#if DEBUG
import Foundation

enum PreviewSupport {
    @MainActor
    static var feedLoader: FeedLoader {
        FeedLoader(client: FixtureClient(), taskHandler: FeedTaskHandler())
    }

    static var newsFeed: NewsFeed {
        let articles = Fixtures.makeArticles(in: 1...50)
        return .init(totalResults: 50, lastPage: 5, articles: articles)
    }

    static var query: NewsQuery {
        .init(pageSize: 10, locale: .init(identifier: "en"))
    }
}
#endif
