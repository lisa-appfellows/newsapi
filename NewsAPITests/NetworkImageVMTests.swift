//
//  NetworkImageVMTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-07.
//

import XCTest
@testable import NewsAPI

final class NetworkImageVMTests: XCTestCase {
    func testFullLifecycle() async throws {
        let client = ImageClientContinuationProbe()
        let loader = FeedImageLoader(client: client)
        let vm = NetworkImageVM()
        XCTAssertEqual(vm.state, .loading)
        
        await vm.load(loader, urlString: nil, scale: 1)
        XCTAssertEqual(vm.state, .failure)
        XCTAssertFalse(client.isWaiting)
        
        let first = Task { await vm.load(loader, urlString: "urlToImage", scale: 1) }
        await wait { client.isWaiting }
        XCTAssertEqual(vm.state, .loading)

        client.resume(with: .failure(NetworkError.unauthorized))
        await wait { vm.state == .failure }
        XCTAssertFalse(client.isWaiting)
        await first.value

        let second = Task { await vm.load(loader, urlString: "urlToImage", scale: 1) }
        await wait { client.isWaiting }
        XCTAssertEqual(vm.state, .loading)

        let image = TestSupport.makeImage(width: 250, height: 250)
        let data = try XCTUnwrap(TestSupport.makeImageData(from: image))
        client.resume(with: .success((data, 200)))
        await second.value

        if case .image(_) = vm.state {
            // good
        } else {
            XCTFail("Expected image state")
        }
    }
}
