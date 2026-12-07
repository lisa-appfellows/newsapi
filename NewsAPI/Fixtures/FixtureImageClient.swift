//
//  FixtureImageClient.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import UIKit

final class FixtureImageClient: APIImageClient {
    func fetchData(from urlString: String) async throws -> StatusResponse {
        guard let fixture = ImageFixture(rawValue: urlString),
              let image = UIImage(named: fixture.rawValue),
              let data = image.jpegData(compressionQuality: 0.85) ?? image.pngData()
        else {
            let message = "Failed to build fixture data for \(urlString)"
            Logging.network.error("\(message)")
            throw NetworkError.invalidRequest(message)
        }
        return (data, 200)
    }
}
