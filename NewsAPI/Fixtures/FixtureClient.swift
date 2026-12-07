//
//  FixtureClient.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

final class FixtureClient: APIClient {
    private let library: [NewsArticle]

    init(library: [NewsArticle]? = nil) {
        self.library = library ?? Fixtures.makeArticles(in: 1...50)
    }

    func fetch(_ query: NewsQuery, page: Int) async throws -> NewsPage {
        guard !library.isEmpty else {
            Logging.network.error("Fixture library empty")
            throw NetworkError.failedToFetch("Fixture library empty")
        }

        let total = library.count
        guard let range = articleRange(
            page: page,
            pageSize: query.pageSize,
            total: total
        ) else {
            Logging.network.debug("Returning empty NewsPage")
            return NewsPage(totalResults: total, page: page, articles: [])
        }

        let articles = Array(library[range])
        Logging.network.debug("Returning \(articles.count) articles out of \(total) for page \(page)")
        return NewsPage(totalResults: total, page: page, articles: articles)
    }

    private func articleRange(page: Int, pageSize: Int, total: Int) -> Range<Int>? {
        let offset = pageSize * (page - 1)
        guard offset < total else { return nil }
        let end = min(offset + pageSize, total)
        return offset..<end
    }
}
