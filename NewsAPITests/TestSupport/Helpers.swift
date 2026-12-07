//
//  Helpers.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import UIKit
@testable import NewsAPI

enum TestFetchResponseResult { case success(FetchResponse), error(Error) }
enum TestStatusResponseResult { case success(StatusResponse), error(Error) }

final class RetryProbe: RetryService {
    var lastAttempt = 0
    func sleepBeforeRetry(for attempt: Int) async throws {
        lastAttempt = attempt
    }
}

final class TransportProbe: DataTransporting {
    private var results: [TestFetchResponseResult]
    private(set) var received: URLRequest?

    init(results: [TestFetchResponseResult]) {
        self.results = results
    }

    func data(for request: URLRequest) async throws -> FetchResponse {
        received = request

        guard !results.isEmpty else {
            throw NetworkError.failedToFetch("Drained results")
        }

        let result = results.removeFirst()
        switch result {
        case .success(let fetchResponse):
            return fetchResponse
        case .error(let error):
            throw error
        }
    }
}

@MainActor
final class ClientProbe: APIClient {
    private var waiter: CheckedContinuation<NewsPage, Error>?
    private(set) var isWaiting = false
    private(set) var requestedPage: Int?

    func fetch(_ query: NewsQuery, page: Int) async throws -> NewsPage {
        requestedPage = page
        return try await withCheckedThrowingContinuation { continuation in
            waiter = continuation
            isWaiting = true
        }
    }

    func getWaiter() -> CheckedContinuation<NewsPage, Error>? {
        let current = waiter
        clear()
        return current
    }

    func resume(with result: Result<NewsPage, Error>) {
        waiter?.resume(with: result)
        clear()
    }

    private func clear() {
        waiter = nil
        isWaiting = false
    }
}

final class ImageClientProbe: APIImageClient {
    private let result: TestStatusResponseResult

    init(result: TestStatusResponseResult) {
        self.result = result
    }

    func fetchData(from urlString: String) async throws -> StatusResponse {
        switch result {
        case .success(let statusResponse):
            return statusResponse
        case .error(let error):
            throw error
        }
    }
}

final class ImageClientContinuationProbe: APIImageClient {
    private var resumeContinuation: CheckedContinuation<StatusResponse, Error>?
    private(set) var isWaiting = false

    func fetchData(from urlString: String) async throws -> StatusResponse {
        try await withCheckedThrowingContinuation { continuation in
            resumeContinuation = continuation
            isWaiting = true
        }
    }

    func resume(with result: Result<StatusResponse, Error>) {
        resumeContinuation?.resume(with: result)
        resumeContinuation = nil
        isWaiting = false
    }
}
