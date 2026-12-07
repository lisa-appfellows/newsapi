//
//  NewsFeed.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

struct NewsFeed: Equatable, Codable {
    let totalResults: Int
    let lastPage: Int
    let articles: [NewsArticle]

    init(
        totalResults: Int,
        lastPage: Int,
        articles: [NewsArticle]
    ) {
        self.totalResults = NewsLimit.capResults(totalResults)
        self.lastPage = lastPage
        self.articles = articles
    }

    init(fromNewsPage newsPage: NewsPage) {
        self.totalResults = NewsLimit.capResults(newsPage.totalResults)
        self.lastPage = newsPage.page
        self.articles = newsPage.articles
    }

    func update(fromNewsPage newsPage: NewsPage) -> NewsFeed {
        let existingURLs = Set(articles.map(\.url))
        let filtered = newsPage.articles
            .filter { !existingURLs.contains($0.url) }

        let combined = articles + filtered
        let lastPage = max(newsPage.page, lastPage)
        let totalResults = max(
            newsPage.totalResults,
            combined.count
        )

        return NewsFeed(
            totalResults: totalResults,
            lastPage: lastPage,
            articles: combined
        )
    }
}
