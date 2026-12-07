//
//  Fixtures.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

enum Fixtures {
    static var article: NewsArticle {
        makeArticle(index: 1)
    }

    static func makeArticle(index: Int) -> NewsArticle {
        NewsArticle(
            sourceName: "Source",
            author: "Author Name",
            title: "News Article Title \(index)",
            description: "The description for this article is listed in these words in this sentence. More words may be necessary in order to show the full clipping affect of the description.",
            url: "https://example.com/\(index)",
            urlToImage: imageResourceName(for: index),
            publishedAt: Date().ISO8601Format()
        )
    }

    static func makeArticles(in range: ClosedRange<Int>) -> [NewsArticle] {
        Array(range).map { makeArticle(index: $0) }
    }

    static func imageResourceName(for index: Int) -> String {
        let allCases = ImageFixture.allCases
        let imageIndex = index % allCases.count
        return allCases[imageIndex].rawValue
    }
}

enum ImageFixture: String, CaseIterable {
    case one = "fixture_boutique_night"
    case two = "fixture_canyon_pool"
    case three = "fixture_classical_library"
    case four = "fixture_community_gathering"
    case five = "fixture_convenience_store"
    case six = "fixture_cultural_festival"
    case seven = "fixture_halloween_grocery"
    case eight = "fixture_suburban_park"
}
