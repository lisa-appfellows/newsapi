//
//  TestSupport.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import UIKit
@testable import NewsAPI

enum TestSupport {
    static func makeHTTPResponse(statusCode: Int) -> HTTPURLResponse {
        let url = URL(string: "https://example.com")!
        return .init(url: url, statusCode: statusCode, httpVersion: nil, headerFields: nil)!
    }

    static func makeFetchResponse(statusCode: Int) -> FetchResponse {
        (Data("data".utf8), makeHTTPResponse(statusCode: statusCode))
    }

    static func makeImage(width: CGFloat = 1, height: CGFloat = 1) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(
            size: .init(width: width, height: height),
            format: format
        ).image { context in
            UIColor.blue.setFill()
            context.fill(.init(x: 0, y: 0, width: width, height: height))
        }
    }

    static func makeImageData(from image: UIImage) -> Data? {
        image.jpegData(compressionQuality: 0.85) ?? image.pngData()
    }

    static func makeNewsPage(
        page: Int,
        totalResults: Int,
        articleRange: ClosedRange<Int>
    ) -> NewsPage {
        let articles = Fixtures.makeArticles(in: articleRange)
        return .init(totalResults: totalResults, page: page, articles: articles)
    }
}
