//
//  NetworkSupportTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

final class NetworkSupportTests: XCTestCase {
    func testCheckStatus() {
        assertStatusCodeThrows(200, shouldThrow: false)
        assertStatusCodeThrows(300, shouldThrow: false)
        assertStatusCodeThrows(401, shouldThrow: true)
        assertStatusCodeThrows(429, shouldThrow: true)
        assertStatusCodeThrows(502, shouldThrow: true)
        assertStatusCodeThrows(507, shouldThrow: true)
    }

    func testValidURL() throws {
        _ = try NetworkSupport.validURL(from: "https://example.com")
        _ = try NetworkSupport.validURL(from: "http://example.com")
        assertValidURLThrows("example.com")
        assertValidURLThrows("example")
    }

    func testFetchSucceeds() async throws {
        let probe = RetryProbe()
        let fetchResponse = makeFetchResponse(statusCode: 200)
        let fetchOperator = FetchOperator(
            results: [.success(fetchResponse)],
            shouldFail: false
        )

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 0)
        XCTAssertEqual(fetchOperator.callCount, 1)
    }

    func testFetchFailsAfterTwoRetryAttempts() async throws {
        let probe = RetryProbe()
        let results = Array(repeating: NetworkError.retryableServerError, count: 3)
            .map { TestFetchResponseResult.error($0) }

        let fetchOperator = FetchOperator(results: results, shouldFail: true)

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 2)
        XCTAssertEqual(fetchOperator.callCount, 3)
    }

    func testFetchSucceedsAfterRetryAttempt() async throws {
        let probe = RetryProbe()
        let results: [TestFetchResponseResult] = [
            .error(NetworkError.retryableServerError),
            .success(makeFetchResponse(statusCode: 200))
        ]

        let fetchOperator = FetchOperator(results: results, shouldFail: false)

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 1)
        XCTAssertEqual(fetchOperator.callCount, 2)
    }

    func testFetchFailsAfterNonRetryableError() async throws {
        let probe = RetryProbe()
        let results = [TestFetchResponseResult.error(NetworkError.unauthorized)]
        let fetchOperator = FetchOperator(results: results, shouldFail: true)

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 0)
        XCTAssertEqual(fetchOperator.callCount, 1)
    }

    func testFetchFailsRetryableStatusCodeAfterRetryAttempts() async throws {
        let probe = RetryProbe()
        let results = Array(repeating: makeFetchResponse(statusCode: 502), count: 3)
            .map { TestFetchResponseResult.success($0) }

        let fetchOperator = FetchOperator(results: results, shouldFail: true)

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 2)
        XCTAssertEqual(fetchOperator.callCount, 3)
    }

    func testFetchThrowsOnNonRetryableStatusCode() async throws {
        let probe = RetryProbe()
        let results = [makeFetchResponse(statusCode: 401)]
            .map { TestFetchResponseResult.success($0) }

        let fetchOperator = FetchOperator(results: results, shouldFail: true)

        try await fetchOperator.fetch(probe: probe)
        XCTAssertEqual(probe.lastAttempt, 0)
        XCTAssertEqual(fetchOperator.callCount, 1)
    }

    private func assertStatusCodeThrows(_ statusCode: Int, shouldThrow: Bool) {
        do {
            try NetworkSupport.checkStatusCode(statusCode)
            if shouldThrow { XCTFail("Expected to throw: \(statusCode)") }
        } catch {
            if !shouldThrow { XCTFail("Expected to not throw: \(statusCode)") }
        }
    }

    private func assertValidURLThrows(_ urlString: String) {
        do {
            _ = try NetworkSupport.validURL(from: urlString)
            XCTFail("Expected to throw: \(urlString)")
        } catch {
            // good
        }
    }

    private func makeFetchResponse(statusCode: Int) -> FetchResponse {
        TestSupport.makeFetchResponse(statusCode: statusCode)
    }
}

// MARK: - FetchOperator
private final class FetchOperator {
    private let results: [TestFetchResponseResult]
    private let shouldFail: Bool
    private(set) var callCount = 0

    init(results: [TestFetchResponseResult], shouldFail: Bool) {
        self.results = results
        self.shouldFail = shouldFail
    }

    func fetch(
        probe: RetryProbe,
        file: StaticString = #file,
        line: UInt = #line
    ) async throws {
        let request = URLRequest(url: URL(string: "https://example.com")!)

        do {
            _ = try await NetworkSupport.fetchDataWithRetry(
                request,
                retryService: probe,
                operation: {
                    let result = results[callCount]
                    callCount += 1
                    switch result {
                    case .error(let error):
                        throw error
                    case .success(let fetchResponse):
                        return fetchResponse
                    }
                }
            )
            if shouldFail { XCTFail("Expected to throw", file: file, line: line) }
        } catch {
            if !shouldFail { XCTFail("Expected to succeed", file: file, line: line) }
        }
    }
}
