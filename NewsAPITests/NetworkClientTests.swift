//
//  NetworkClientTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

final class NetworkClientTests: XCTestCase {
    func testRequestBuiltCorrectly() async throws {
        let config = NetworkConfig(apiKey: "key")
        let result = try makeResult(isErrorResponse: false, statusCode: 200)
        let transport = TransportProbe(results: [result])

        let client = makeClient(transport: transport, config: config)
        let query = makeQuery(
            pageSize: 20,
            sources: [.associatedPress, .verge],
            localeId: "en"
        )

        let newsPage = try await client.fetch(query, page: 2)
        XCTAssertEqual(newsPage.page, 2)
        XCTAssertEqual(newsPage.totalResults, 20)
        XCTAssertEqual(newsPage.articles.count, 5)

        let request = try XCTUnwrap(transport.received)
        let key = request.value(forHTTPHeaderField: config.authHeader)
        XCTAssertEqual(key, config.apiKey)

        let url = try XCTUnwrap(request.url)
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)

        XCTAssertEqual(components?.scheme, "https")
        XCTAssertEqual(components?.host, "newsapi.org")
        XCTAssertEqual(components?.path, "/v2/everything")
        XCTAssertEqual(
            components?.queryItems,
            [.init(name: "sources", value: "associated-press,the-verge"),
             .init(name: "language", value: "en"),
             .init(name: "pageSize", value: "20"),
             .init(name: "page", value: "2")]
        )
    }

    func testErrorNewsResponseThrows() async throws {
        let result = try makeResult(isErrorResponse: true, statusCode: 200)
        let transport = TransportProbe(results: [result])
        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            let expected = NetworkError.newsResponseError(
                code: "rateLimited",
                message: "Rate Limited"
            )
            XCTAssertEqual(error as? NetworkError, expected)
        }
    }

    func testBadDataThrowsDecodingError() async throws {
        let data = Data("not json".utf8)
        let httpResponse = TestSupport.makeHTTPResponse(statusCode: 200)
        let result = TestFetchResponseResult.success((data, httpResponse))
        let transport = TransportProbe(results: [result])

        let client = makeClient(transport: transport)
        let query = makeQuery()

        do {
            _ = try await client.fetch(query, page: 1)
            XCTFail("Expected to throw")
        } catch {
            let networkError = try XCTUnwrap(error as? NetworkError)
            if case .decodingError(let statusCode, _) = networkError {
                XCTAssertEqual(statusCode, 200)
            } else {
                XCTFail("Expected decoding error, received \(error.localizedDescription)")
            }
        }
    }

    private func makeQuery(
        pageSize: Int = 20,
        sources: [NewsSources] = [.associatedPress, .verge],
        localeId: String = "en"
    ) -> NewsQuery {
        let locale = Locale(identifier: localeId)
        return NewsQuery(
            pageSize: pageSize,
            sources: sources,
            locale: locale
        )
    }

    private func makeResult(
        isErrorResponse: Bool,
        statusCode: Int
    ) throws -> TestFetchResponseResult {
        let newsResponse: NewsResponse = isErrorResponse ?
            .init(status: "error", code: "rateLimited", message: "Rate Limited") :
            .init(status: "ok", totalResults: 20, articles: makeArticles())
        let data = try JSONEncoder().encode(newsResponse)
        let httpResponse = TestSupport.makeHTTPResponse(statusCode: statusCode)
        return .success((data, httpResponse))
    }

    private func makeArticles() -> [NewsArticle] {
        Fixtures.makeArticles(in: 1...5)
    }

    private func makeClient(
        transport: TransportProbe,
        config: NetworkConfig = .init(apiKey: "key"),
        retry: RetryProbe = .init()
    ) -> NetworkClient {
        .init(transport: transport, config: config, retryService: retry)
    }
}
