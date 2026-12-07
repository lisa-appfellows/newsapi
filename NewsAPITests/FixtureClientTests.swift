//
//  FixtureClientTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

final class FixtureClientTests: XCTestCase {
    func testPagination() async throws {
        let query = NewsQuery(pageSize: 5, locale: .init(identifier: "en"))
        let library = Fixtures.makeArticles(in: 1...12)
        let client = FixtureClient(library: library)

        let first = try await client.fetch(query, page: 1)
        assertPagination(first, page: 1, totalResults: 12, range: 1...5)

        let second = try await client.fetch(query, page: 2)
        assertPagination(second, page: 2, totalResults: 12, range: 6...10)

        let third = try await client.fetch(query, page: 3)
        assertPagination(third, page: 3, totalResults: 12, range: 11...12)

        let fourth = try await client.fetch(query, page: 4)
        assertPagination(fourth, page: 4, totalResults: 12)
    }

    private func assertPagination(
        _ newsPage: NewsPage,
        page: Int,
        totalResults: Int,
        range: ClosedRange<Int>? = nil
    ) {
        XCTAssertEqual(newsPage.page, page)
        XCTAssertEqual(newsPage.totalResults, totalResults)
        if let range {
            XCTAssertEqual(newsPage.articles.first?.title, title(for: range.lowerBound))
            XCTAssertEqual(newsPage.articles.last?.title, title(for: range.upperBound))
        } else {
            XCTAssertTrue(newsPage.articles.isEmpty)
        }
    }

    private func title(for index: Int) -> String {
        "News Article Title \(index)"
    }
}
