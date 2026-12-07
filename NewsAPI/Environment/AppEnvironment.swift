//
//  AppEnvironment.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

@MainActor
@Observable
final class AppEnvironment {
    let config: NetworkConfig?
    var apiKeyPresent: Bool { config != nil }

    private(set) var isFixture: Bool
    private(set) var feedLoader: FeedLoader
    private(set) var feedImageLoader: FeedImageLoader
    
    init(isFixture: Bool = true) {
        let config = Self.networkConfig
        self.config = config
        self.isFixture = isFixture
        self.feedImageLoader = Self.feedImageLoader(isFixture: isFixture)
        self.feedLoader = Self.feedLoader(isFixture: isFixture, config: config)
    }
    
    func setEnvironment(isFixture: Bool) {
        self.isFixture = isFixture
        self.feedLoader = Self.feedLoader(isFixture: isFixture, config: config)
        self.feedImageLoader = Self.feedImageLoader(isFixture: isFixture)
    }
}

// MARK: - Presets
extension AppEnvironment {
    private static var networkConfig: NetworkConfig? {
        let fromBundle = Bundle.main.object(forInfoDictionaryKey: "NEWS_API_KEY")
        guard let key = fromBundle as? String,
              !key.isEmpty,
              key != "replace_me"
        else { return nil }
        return NetworkConfig(apiKey: key)
    }

    @MainActor
    static var fixtureFeedLoader: FeedLoader {
        FeedLoader(client: FixtureClient(), taskHandler: FeedTaskHandler())
    }

    @MainActor
    static var fixtureFeedImageLoader: FeedImageLoader {
        FeedImageLoader(client: FixtureImageClient())
    }

    private static var networkTransport: NetworkTransport { .init() }
    private static var networyRetry: NetworkRetry { .init() }

    @MainActor
    private static func feedLoader(isFixture: Bool = false, config: NetworkConfig?) -> FeedLoader {
        if isFixture { return fixtureFeedLoader }
        guard let config else { return fixtureFeedLoader }
        let client = networkClient(config: config)
        let taskHandler = FeedTaskHandler()
        return FeedLoader(client: client, taskHandler: taskHandler)
    }

    @MainActor
    private static func feedImageLoader(isFixture: Bool = false) -> FeedImageLoader {
        if isFixture { return fixtureFeedImageLoader }
        return FeedImageLoader(client: networkImageClient())
    }

    private static func networkImageClient() -> NetworkImageClient {
        NetworkImageClient(transport: networkTransport, retryService: networyRetry)
    }

    private static func networkClient(config: NetworkConfig) -> NetworkClient {
        NetworkClient(
            transport: networkTransport,
            config: config,
            retryService: networyRetry
        )
    }
}
