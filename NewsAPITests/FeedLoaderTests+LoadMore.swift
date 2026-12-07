//
//  FeedLoaderTests+LoadMore.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-07.
//

import XCTest
@testable import NewsAPI

extension FeedLoaderTests {
    func testLoadMore_LoadsNewOnEmptyPayload() async {
        loader.loadMore(query)
        await wait { self.client.isWaiting }
        XCTAssertEqual(loader.loadingEvent, .loading)

        let newsPage = makeNewsPage(page: 4, total: 10, range: 1...10)
        let newsFeed = NewsFeed(fromNewsPage: newsPage)
        client.resume(with: .success(newsPage))

        await wait { self.loader.loadingEvent == .success(newsFeed) }
        XCTAssertEqual(client.requestedPage, 1)
    }

    func testLoadMore_SuccessAppendsToCurrentFeed() async {
        let current = await loadInitialFeed(totalResults: 10)

        loader.loadMore(query)
        await wait { self.client.isWaiting }

        let secondPage = makeNewsPage(page: 2, total: 10, range: 6...10)
        client.resume(with: .success(secondPage))

        let expected = current.update(fromNewsPage: secondPage)

        await wait { self.loader.loadingEvent == .success(expected) }
        XCTAssertEqual(client.requestedPage, 2)
    }

    func testLoadMore_OfflineErrorSetsOfflineBanner() async throws {
        let current = await loadInitialFeed()

        loader.loadMore(query)
        await wait { self.client.isWaiting }

        client.resume(with: .failure(NetworkError.offline))
        await wait { self.loader.loadingBanner == .offline }
        XCTAssertEqual(loader.loadingEvent, .success(current))

        let newsPage = makeNewsPage(page: 2, total: 10, range: 6...10)
        let expected = current.update(fromNewsPage: newsPage)

        loader.loadMore(query)
        await wait { self.client.isWaiting }

        client.resume(with: .success(newsPage))
        await wait { self.loader.loadingEvent == .success(expected) }
        XCTAssertNil(loader.loadingBanner)
    }

    func testLoadMore_NonOfflineErrorSetsFailedToLoadMoreBanner() async {
        let current = await loadInitialFeed()

        loader.loadMore(query)
        await wait { self.client.isWaiting }

        client.resume(with: .failure(NetworkError.unauthorized))
        await wait { self.loader.loadingBanner == .failedToLoadMore }
        XCTAssertEqual(loader.loadingEvent, .success(current))

        let newsPage = makeNewsPage(page: 2, total: 10, range: 6...10)
        let expected = current.update(fromNewsPage: newsPage)

        loader.loadMore(query)
        await wait { self.client.isWaiting }

        client.resume(with: .success(newsPage))
        await wait { self.loader.loadingEvent == .success(expected) }
        XCTAssertNil(loader.loadingBanner)
    }

    func testLoadMore_NoOpsOnIsLoadingMore() async {
        let current = await loadInitialFeed()

        loader.loadMore(query)
        await wait { self.client.isWaiting }

        let firstWaiter = client.getWaiter()
        XCTAssertEqual(loader.loadingEvent, .success(current))
        XCTAssertFalse(client.isWaiting)

        loader.loadMore(query)
        await Task.yield()
        XCTAssertFalse(client.isWaiting)

        let newsPage = makeNewsPage(page: 2, total: 10, range: 6...10)
        let expected = current.update(fromNewsPage: newsPage)

        firstWaiter?.resume(with: .success(newsPage))
        await wait { self.loader.loadingEvent == .success(expected) }
        XCTAssertNil(loader.loadingBanner)
    }

    func testLoadMore_LoadSupersedesLoadMore() async {
        let current = await loadInitialFeed()

        loader.loadMore(query)
        await wait { self.client.isWaiting }

        let loadMoreWaiter = client.getWaiter()
        XCTAssertEqual(loader.loadingEvent, .success(current))
        XCTAssertFalse(client.isWaiting)

        loader.load(query)
        await wait { self.client.isWaiting }

        let loadMorePage = makeNewsPage(page: 2, total: 10, range: 6...10)
        let loadMoreFeed = current.update(fromNewsPage: loadMorePage)
        loadMoreWaiter?.resume(with: .success(loadMorePage))

        let loadPage = makeNewsPage(page: 1, total: 20, range: 1...20)
        let loadFeed = NewsFeed(fromNewsPage: loadPage)
        client.resume(with: .success(loadPage))

        await wait(
            never: { self.loader.loadingEvent == .success(loadMoreFeed) },
            for: { self.loader.loadingEvent == .success(loadFeed) }
        )
    }
}
