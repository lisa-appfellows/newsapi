//
//  NewsResponse.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

struct NewsResponse: Codable {
    let status: String
    let code: String?
    let message: String?
    let totalResults: Int?
    let articles: [NewsArticle]?

    init(status: String, code: String, message: String) {
        self.status = status
        self.code = code
        self.message = message
        self.totalResults = nil
        self.articles = nil
    }

    init(status: String, totalResults: Int, articles: [NewsArticle]) {
        self.status = status
        self.code = nil
        self.message = nil
        self.totalResults = totalResults
        self.articles = articles
    }
}
