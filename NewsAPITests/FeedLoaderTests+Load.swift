//
//  FeedLoaderTests+Load.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-07.
//

import XCTest
@testable import NewsAPI

extension FeedLoaderTests {
    func testLoadAsync_SuccessLoadEventSequence() async {
        let pending = Task { await self.loader.loadAsync(query) }
        await assertLoadSuccessValues(client: client, loader: loader)
        await pending.value
    }

    func testLoad_SuccessLoadEventSequence() async {
        loader.load(query)
        await assertLoadSuccessValues(client: client, loader: loader)
    }

    private func assertLoadSuccessValues(
        client: ClientProbe,
        loader: FeedLoader
    ) async {
        await wait { client.isWaiting }
        XCTAssertEqual(client.requestedPage, 1)
        XCTAssertEqual(loader.loadingEvent, .loading)

        let newsPage = makeNewsPage(page: 1, total: 10, range: 1...10)
        let expected = NewsFeed(fromNewsPage: newsPage)
        client.resume(with: .success(newsPage))

        await wait { loader.loadingEvent == .success(expected) }
        XCTAssertNil(loader.loadingBanner)
    }

    func testLoad_SuccessOnEmptyFeedAfterFailureSequence() async {
        loader.load(query)
        await wait { self.client.isWaiting }
        XCTAssertEqual(client.requestedPage, 1)
        XCTAssertEqual(loader.loadingEvent, .loading)

        let error = NetworkError.unauthorized
        client.resume(with: .failure(error))

        await wait { self.loader.loadingEvent == .failure }

        loader.load(query)
        await wait { self.client.isWaiting }
        XCTAssertEqual(client.requestedPage, 1)
        XCTAssertEqual(loader.loadingEvent, .loading)

        let newsPage = makeNewsPage(page: 1, total: 10, range: 1...10)
        let expected = NewsFeed(fromNewsPage: newsPage)
        client.resume(with: .success(newsPage))

        await wait { self.loader.loadingEvent == .success(expected) }
        XCTAssertNil(loader.loadingBanner)
    }

    func testLoad_SuccessOnPresentFeedAfterFailureSequence() async {
        let initial = await loadInitialFeed()

        loader.load(query)
        await wait { self.client.isWaiting }
        // loading not signalled as an event when feed is present
        XCTAssertEqual(loader.loadingEvent, .success(initial))

        client.resume(with: .failure(NetworkError.unauthorized))
        await wait { self.loader.loadingBanner == .failedToLoad }
        XCTAssertEqual(loader.loadingEvent, .success(initial))

        loader.load(query)
        await wait { self.client.isWaiting }
        XCTAssertNil(loader.loadingBanner)
        XCTAssertEqual(loader.loadingEvent, .success(initial))

        let newsPage = makeNewsPage(page: 1, total: 20, range: 1...10)
        let expected = NewsFeed(fromNewsPage: newsPage)
        client.resume(with: .success(newsPage))

        await wait { self.loader.loadingEvent == .success(expected) }
        XCTAssertNil(loader.loadingBanner)
    }

    func testLoad_OfflineErrorOnEmptyFeed() async {
        loader.load(query)
        await wait { self.client.isWaiting }

        client.resume(with: .failure(NetworkError.offline))
        await wait { self.loader.loadingEvent == .offline }
        XCTAssertNil(loader.loadingBanner)
    }

    func testLoad_OfflineErrorOnPresentFeed() async {
        let initial = await loadInitialFeed()

        loader.load(query)
        await wait { self.client.isWaiting }

        client.resume(with: .failure(NetworkError.offline))
        await wait { self.loader.loadingBanner == .offline }
        XCTAssertEqual(loader.loadingEvent, .success(initial))
    }

    func testLoad_CancellationErrorOnEmptyFeed() async {
        loader.load(query)
        await wait { self.client.isWaiting }

        client.resume(with: .failure(CancellationError()))
        await wait { self.loader.loadingEvent == .failure }
        XCTAssertNil(loader.loadingBanner)
    }

    func testLoad_CancellationErrorOnPresentFeed() async {
        let initial = await loadInitialFeed()

        loader.load(query)
        await wait { self.client.isWaiting }

        client.resume(with: .failure(CancellationError()))
        await wait { self.loader.loadingBanner == .failedToLoad }
        XCTAssertEqual(loader.loadingEvent, .success(initial))
    }

    func testLoad_NoOpsOnIsLoading() async {
        let firstPage = makeNewsPage(page: 1, total: 10, range: 1...5)
        let firstFeed = NewsFeed(fromNewsPage: firstPage)

        loader.load(query)
        await wait { self.client.isWaiting }

        let firstWaiter = client.getWaiter()
        XCTAssertEqual(loader.loadingEvent, .loading)
        XCTAssertFalse(client.isWaiting)

        loader.load(query)
        await Task.yield()
        XCTAssertFalse(client.isWaiting)

        firstWaiter?.resume(with: .success(firstPage))

        await wait { self.loader.loadingEvent == .success(firstFeed) }
        XCTAssertNil(loader.loadingBanner)
    }
}
