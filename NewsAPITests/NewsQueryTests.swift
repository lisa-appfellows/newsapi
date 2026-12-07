//
//  NewsQueryTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

final class NewsQueryTests: XCTestCase {
    func testNewsLanguageLocale() {
        let english = Locale(identifier: "en")
        XCTAssertEqual(NewsLanguage(locale: english), .en)

        let spanish = Locale(identifier: "es")
        XCTAssertEqual(NewsLanguage(locale: spanish), .es)

        // Defaults to english
        let french = Locale(identifier: "fr")
        XCTAssertEqual(NewsLanguage(locale: french), .en)
    }

    func testParamList() {
        let query = NewsQuery(
            pageSize: 20,
            sources: [.verge],
            locale: Locale(identifier: "en")
        )

        let paramList = query.paramList(page: 1)
        let expected: [NewsParam] = [
            .sources([.verge]),
            .language(.en),
            .pageSize(20),
            .page(1)
        ]

        XCTAssertEqual(paramList, expected)
    }
}
