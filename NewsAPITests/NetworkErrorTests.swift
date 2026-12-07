//
//  NetworkErrorTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

final class NetworkErrorTests: XCTestCase {
    func testStatusCodeInit() {
        XCTAssertEqual(NetworkError(statusCode: 401), .unauthorized)
        XCTAssertEqual(NetworkError(statusCode: 429), .rateLimited)
        XCTAssertEqual(NetworkError(statusCode: 500), .retryableServerError)
        XCTAssertEqual(NetworkError(statusCode: 501), .serverError)
        XCTAssertEqual(NetworkError(statusCode: 502), .retryableServerError)
        XCTAssertEqual(NetworkError(statusCode: 503), .retryableServerError)
        XCTAssertEqual(NetworkError(statusCode: 504), .retryableServerError)
        XCTAssertEqual(NetworkError(statusCode: 507), .serverError)
        XCTAssertNil(NetworkError(statusCode: 200))
        XCTAssertNil(NetworkError(statusCode: 300))
    }

    func testErrorInit() {
        let networkError = NetworkError.unauthorized
        XCTAssertEqual(NetworkError(error: networkError), .unauthorized)

        let offlineError = URLError(.notConnectedToInternet)
        XCTAssertEqual(NetworkError(error: offlineError), .offline)

        let timeoutError = URLError(.timedOut)
        XCTAssertEqual(NetworkError(error: timeoutError), .timeout)

        let lostNetworkError = URLError(.networkConnectionLost)
        XCTAssertEqual(NetworkError(error: lostNetworkError), .lostNetwork)

        let cancelledError = URLError(.cancelled)
        XCTAssertNil(NetworkError(error: cancelledError))

        XCTAssertNil(NetworkError(error: CancellationError()))

        let unknown = URLError(.unknown)
        XCTAssertEqual(NetworkError(error: unknown), .failedToFetch(unknown.localizedDescription))
    }

    func testMapError() throws {
        let networkError = NetworkError.unauthorized
        let mappedNetwork = NetworkError.mapError(networkError)
        let actualNetwork = try XCTUnwrap(mappedNetwork as? NetworkError)
        XCTAssertEqual(actualNetwork, networkError)

        let offlineError = URLError(.notConnectedToInternet)
        let mappedOffline = NetworkError.mapError(offlineError)
        let actualOffline = try XCTUnwrap(mappedOffline as? NetworkError)
        XCTAssertEqual(actualOffline, .offline)

        let timeoutError = URLError(.timedOut)
        let mappedTimeout = NetworkError.mapError(timeoutError)
        let actualTimeout = try XCTUnwrap(mappedTimeout as? NetworkError)
        XCTAssertEqual(actualTimeout, .timeout)

        let lostNetworkError = URLError(.networkConnectionLost)
        let mappedLostNetwork = NetworkError.mapError(lostNetworkError)
        let actualLostNetwork = try XCTUnwrap(mappedLostNetwork as? NetworkError)
        XCTAssertEqual(actualLostNetwork, .lostNetwork)

        let cancelledError = URLError(.cancelled)
        let mappedCancelled = NetworkError.mapError(cancelledError)
        _ = try XCTUnwrap(mappedCancelled as? CancellationError)

        let cancellationError = CancellationError()
        let mappedCancellation = NetworkError.mapError(cancellationError)
        _ = try XCTUnwrap(mappedCancellation as? CancellationError)

        let unknown = URLError(.unknown)
        let mappedUnknown = NetworkError.mapError(unknown)
        let actualUnknownError = try XCTUnwrap(mappedUnknown as? NetworkError)
        XCTAssertEqual(actualUnknownError, .failedToFetch(unknown.localizedDescription))
    }
}
