//
//  NetworkImageClientTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

final class NetworkImageClientTests: XCTestCase {
    func testValidURLString() async throws {
        let result = makeResult()
        let transport = TransportProbe(results: [result])
        let client = makeClient(transport: transport)
        let urlString = "https://example.com/image.jpg"

        let (data, statusCode) = try await client.fetchData(from: urlString)
        XCTAssertEqual(String(data: data, encoding: .utf8), "data")
        XCTAssertEqual(statusCode, 200)

        let url = try XCTUnwrap(transport.received?.url)
        XCTAssertEqual(url.absoluteString, urlString)
    }

    func testInvalideURLStringThrows() async throws {
        let result = makeResult()
        let transport = TransportProbe(results: [result])
        let client = makeClient(transport: transport)
        let invalid = "this is not a url string"

        do {
            _ = try await client.fetchData(from: invalid)
            XCTFail("Expected to throw")
        } catch {
            XCTAssertNil(transport.received)
        }
    }

    private func makeResult() -> TestFetchResponseResult {
        let response = TestSupport.makeFetchResponse(statusCode: 200)
        return .success(response)
    }

    private func makeClient(transport: TransportProbe) -> NetworkImageClient {
        .init(transport: transport, retryService: RetryProbe())
    }
}
