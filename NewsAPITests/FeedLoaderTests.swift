//
//  FeedLoaderTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

@MainActor
final class FeedLoaderTests: XCTestCase {
    var client: ClientProbe!
    var loader: FeedLoader!

    let query = NewsQuery(pageSize: 20, locale: .init(identifier: "en"))

    override func setUp() {
        super.setUp()
        client = .init()
        loader = .init(client: client, taskHandler: .init())
    }

    override func tearDown() {
        client.resume(with: .failure(NetworkError.unauthorized))
        client = nil
        loader = nil
        super.tearDown()
    }

    func makeNewsPage(page: Int, total: Int, range: ClosedRange<Int>) -> NewsPage {
        TestSupport.makeNewsPage(page: page, totalResults: total, articleRange: range)
    }

    func loadInitialFeed(totalResults: Int = 10) async -> NewsFeed {
        loader.load(query)
        await wait { self.client.isWaiting }

        let newsPage = makeNewsPage(page: 1, total: totalResults, range: 1...5)
        let expected = NewsFeed(fromNewsPage: newsPage)
        client.resume(with: .success(newsPage))

        await wait { self.loader.loadingEvent == .success(expected) }
        return expected
    }

    func testCanLoadMore_TrueWhenTotalIsLessThanCurrent() async {
        _ = await loadInitialFeed(totalResults: 20)
        XCTAssertTrue(loader.canLoadMore)
    }

    func testCanLoadMore_FalseWhenTotalIsEqualToCurrent() async {
        _ = await loadInitialFeed(totalResults: 5)
        XCTAssertFalse(loader.canLoadMore)
    }

    func testCanLoadMore_FalseWhenTotalIsLessThanCurrent() async {
        _ = await loadInitialFeed(totalResults: 2)
        XCTAssertFalse(loader.canLoadMore)
    }
}
