//
//  FeedImageLoader.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import UIKit

final class FeedImageLoader {
    private let client: any APIImageClient

    init(client: any APIImageClient) {
        self.client = client
    }

    func load(
        urlString: String,
        width: CGFloat? = nil,
        height: CGFloat? = nil,
        scale: CGFloat
    ) async throws -> UIImage? {
        let (data, statusCode) = try await client.fetchData(from: urlString)
        return try ImageDownsampler.resize(
            data: data,
            statusCode: statusCode,
            width: width,
            height: height,
            scale: scale
        )
    }
}
