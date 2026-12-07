//
//  LocalKeyTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-07.
//

import XCTest
@testable import NewsAPI

final class LocalKeyTests: XCTestCase {
    private let enLocale = Locale(identifier: "en")
    private let esLocale = Locale(identifier: "es")

    func testBasicLocalization() {
        var newsEn = LocalKey.news
        newsEn.locale = enLocale
        XCTAssertEqual(String(localized: newsEn), "News")

        var newsEs = LocalKey.news
        newsEs.locale = esLocale
        XCTAssertEqual(String(localized: newsEs), "Noticias")
    }

    func testInterpolatedLocalizationWithOneValue() {
        var singleResultEn = LocalKey.totalResults(1)
        singleResultEn.locale = enLocale
        XCTAssertEqual(String(localized: singleResultEn), "1 result")

        var singleResultEs = LocalKey.totalResults(1)
        singleResultEs.locale = esLocale
        XCTAssertEqual(String(localized: singleResultEs), "1 resultado")
    }

    func testInterpolatedLocalizationWithOtherValue() {
        var multipleResultsEn = LocalKey.totalResults(5)
        multipleResultsEn.locale = enLocale
        XCTAssertEqual(String(localized: multipleResultsEn), "5 results")

        var multipleResultsEs = LocalKey.totalResults(5)
        multipleResultsEs.locale = esLocale
        XCTAssertEqual(String(localized: multipleResultsEs), "5 resultados")
    }
}
