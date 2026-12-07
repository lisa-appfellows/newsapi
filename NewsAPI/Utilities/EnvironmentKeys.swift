//
//  EnvironmentKeys.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import SwiftUI

extension EnvironmentValues {
    var isFixture: Bool {
        get { self[FixtureKey.self] }
        set { self[FixtureKey.self] = newValue }
    }

    var feedImageLoader: FeedImageLoader {
        get { self[FeedImageLoaderKey.self] }
        set { self[FeedImageLoaderKey.self] = newValue }
    }
}

struct FixtureKey: EnvironmentKey {
    static var defaultValue = false
}

struct FeedImageLoaderKey: EnvironmentKey {
    static var defaultValue = FeedImageLoader(client: FixtureImageClient())
}
