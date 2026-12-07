//
//  NewsFeedTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

final class NewsFeedTests: XCTestCase {
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    func testInitCapsResultsToMax() {
        let one = NewsFeed(totalResults: 120, lastPage: 5, articles: [])
        XCTAssertEqual(one.totalResults, NewsLimit.maxResults)

        let newsPage = NewsPage(totalResults: 120, page: 5, articles: [])
        let two = NewsFeed(fromNewsPage: newsPage)
        XCTAssertEqual(two.totalResults, NewsLimit.maxResults)
    }

    func testInitFromNewsPage() throws {
        let articles = Fixtures.makeArticles(in: 1...5)
        let newsPage = NewsPage(totalResults: 50, page: 1, articles: articles)
        let newsFeed = NewsFeed(fromNewsPage: newsPage)

        XCTAssertEqual(newsFeed.totalResults, newsPage.totalResults)
        XCTAssertEqual(newsFeed.lastPage, newsPage.page)
        XCTAssertEqual(newsFeed.articles.count, newsPage.articles.count)

        let firstFeed = try XCTUnwrap(newsFeed.articles.first)
        let firstPage = try XCTUnwrap(newsPage.articles.first)
        XCTAssertEqual(firstFeed, firstPage)

        let lastFeed = try XCTUnwrap(newsFeed.articles.last)
        let lastPage = try XCTUnwrap(newsPage.articles.last)
        XCTAssertEqual(lastFeed, lastPage)
    }

    func testUpdateFromNewsPage() {
        let originalArticles = Fixtures.makeArticles(in: 1...3)
        let original = NewsFeed(totalResults: 6, lastPage: 1, articles: originalArticles)

        let newArticles = Fixtures.makeArticles(in: 4...6)
        let newsPage = NewsPage(totalResults: 6, page: 2, articles: newArticles)

        let updated = original.update(fromNewsPage: newsPage)
        XCTAssertEqual(updated.totalResults, 6)
        XCTAssertEqual(updated.lastPage, 2)
        XCTAssertEqual(updated.articles.count, 6)
        XCTAssertEqual(updated.articles.first?.title, "News Article Title 1")
        XCTAssertEqual(updated.articles.last?.title, "News Article Title 6")
    }

    func testUpdateTakesMaxLastPage() {
        let original = NewsFeed(totalResults: 5, lastPage: 4, articles: [])
        let newsPage = NewsPage(totalResults: 5, page: 2, articles: [])

        let updated = original.update(fromNewsPage: newsPage)
        XCTAssertEqual(updated.lastPage, 4)
    }

    func testUpdateTakesMaxTotalResultsBasedOnArticleCount() {
        let originalArticles = Fixtures.makeArticles(in: 1...4)
        let original = NewsFeed(totalResults: 4, lastPage: 1, articles: originalArticles)

        let newArticles = Fixtures.makeArticles(in: 5...8)
        let newsPage = NewsPage(totalResults: 4, page: 2, articles: newArticles)

        let updated = original.update(fromNewsPage: newsPage)
        XCTAssertEqual(updated.totalResults, 8)
    }

    func testUpdateFiltersForDuplicateArticles() {
        let originalArticles = Fixtures.makeArticles(in: 1...4)
        let original = NewsFeed(totalResults: 8, lastPage: 1, articles: originalArticles)

        let overlappedArticles = Fixtures.makeArticles(in: 4...8)
        let newsPage = NewsPage(totalResults: 8, page: 2, articles: overlappedArticles)

        let updated = original.update(fromNewsPage: newsPage)
        XCTAssertEqual(updated.articles.count, 8)

        let article4Count = updated.articles
            .filter { $0.url == "https://example.com/4" }
            .count
        XCTAssertEqual(article4Count, 1)
    }
}
