//
//  NewsQuery.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-06.
//

import Foundation

enum NewsPath: String { case everything }

enum NewsLimit {
    static let maxResults = 100
    static func capResults(_ totalResults: Int) -> Int {
        min(totalResults, maxResults)
    }
}

enum NewsLanguage: String {
    case en, es

    init(locale: Locale) {
        let id = locale.language.languageCode?.identifier
        self = id == "es" ? .es : .en
    }
}

enum NewsSources: String, CaseIterable {
    case associatedPress = "associated-press"
    case wallStreet = "the-wall-street-journal"
    case verge = "the-verge"
}

enum NewsParam: Equatable {
    case sources([NewsSources])
    case language(NewsLanguage)
    case pageSize(Int)
    case page(Int)

    enum ParamName: String {
        case sources
        case language
        case pageSize
        case page
    }

    var paramName: ParamName {
        switch self {
        case .sources: return .sources
        case .language: return .language
        case .pageSize: return .pageSize
        case .page: return .page
        }
    }
}

struct NewsQuery {
    let path = NewsPath.everything
    let pageSize: Int
    private let sources: [NewsSources]
    private let languaga: NewsLanguage

    init(
        pageSize: Int,
        sources: [NewsSources] = NewsSources.allCases,
        locale: Locale
    ) {
        self.pageSize = pageSize
        self.sources = sources
        self.languaga = NewsLanguage(locale: locale)
    }
    
    func paramList(page: Int) -> [NewsParam] {
        [.sources(sources),
         .language(languaga),
         .pageSize(pageSize),
         .page(page)]
    }
}
