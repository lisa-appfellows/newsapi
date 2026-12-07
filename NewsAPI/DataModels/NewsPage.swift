//
//  NewsPage.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

struct NewsPage: Codable {
    let totalResults: Int
    let page: Int
    let articles: [NewsArticle]
}
