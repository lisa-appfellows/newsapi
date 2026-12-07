//
//  FeedImageLoaderTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-07.
//

import XCTest
@testable import NewsAPI

final class FeedImageLoaderTests: XCTestCase {
    func testLoadSuccess() async throws {
        let image = TestSupport.makeImage(width: 250, height: 250)
        let data = try XCTUnwrap(TestSupport.makeImageData(from: image))
        let client = ImageClientProbe(result: .success((data, 200)))
        let loader = FeedImageLoader(client: client)

        let uiImage = try await loader.load(urlString: "", width: 125, scale: 1)
        XCTAssertEqual(uiImage?.size.width, 125)
        XCTAssertEqual(uiImage?.size.height, 125)
    }

    func testLoadError() async {
        let client = ImageClientProbe(result: .error(NetworkError.unauthorized))
        let loader = FeedImageLoader(client: client)

        do {
            _ = try await loader.load(urlString: "", scale: 1)
            XCTFail("Expected to throw")
        } catch {
            XCTAssertEqual(error as? NetworkError, .unauthorized)
        }
    }
}
