//
//  FixtureImageClientTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

final class FixtureImageClientTests: XCTestCase {
    func testSucceedsOnValidFixtureRawValue() async throws {
        let asset = ImageFixture.eight
        let client = FixtureImageClient()

        let (_, statusCode) = try await client.fetchData(from: asset.rawValue)
        XCTAssertEqual(statusCode, 200)
    }

    func testThrowsOnInvalidFixtureRawValue() async throws {
        let invalid = "some random string"
        let client = FixtureImageClient()

        do {
            _ = try await client.fetchData(from: invalid)
            XCTFail("Expected to throw")
        } catch {
            let expected = NetworkError.invalidRequest(
                "Failed to build fixture data for \(invalid)"
            )
            XCTAssertEqual(error as? NetworkError, expected)
        }
    }
}
