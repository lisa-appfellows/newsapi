//
//  LocalKey.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-06.
//

import Foundation

enum LocalKey {
    static let articleUnavailableTitle = makeLocal("articleUnavailableTitle.key")
    static let articleUnavailableDescription = makeLocal("articleUnavailableDescription.key")
    static let close = makeLocal("close.key")
    static let emptyFeedDescription = makeLocal("emptyFeedDescription.key")
    static let emptyFeedTitle = makeLocal("emptyFeedTitle.key")
    static let environment = makeLocal("environment.key")
    static let environmentMissingKey = makeLocal("environmentMissingKey.key")
    static let environmentToggleToFixture = makeLocal("environmentToggleToFixture.key")
    static let environmentToggleToLive = makeLocal("environmentToggleToLive.key")
    static let failureDescription = makeLocal("failureDescription.key")
    static let failureTitle = makeLocal("failureTitle.key")
    static let news = makeLocal("news.key")
    static let fixture = makeLocal("fixture.key")
    static let live = makeLocal("live.key")
    static let loadMoreFailureDescription = makeLocal("loadMoreFailureDescription.key")
    static let offlineDescription = makeLocal("offlineDescription.key")
    static let offlineTitle = makeLocal("offlineTitle.key")
    static let retry = makeLocal("retry.key")

    static func makeLocal(_ value: String.LocalizationValue) -> LocalizedStringResource {
        .init(value)
    }

    static func totalResults(_ total: Int) -> LocalizedStringResource {
        .init("totalResults.key", defaultValue: "\(total) results")
    }
}
