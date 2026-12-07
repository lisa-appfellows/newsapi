//
//  NetworkImageClient.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import UIKit

protocol APIImageClient {
    func fetchData(from urlString: String) async throws -> StatusResponse
}

final class NetworkImageClient: APIImageClient {
    private let transport: any DataTransporting
    private let retryService: any RetryService

    init(transport: any DataTransporting, retryService: any RetryService) {
        self.transport = transport
        self.retryService = retryService
    }

    func fetchData(from urlString: String) async throws -> StatusResponse {
        let url = try NetworkSupport.validURL(from: urlString)
        let request = URLRequest(url: url)
        let (data, statusCode) = try await NetworkSupport.fetchDataWithRetry(
            request,
            retryService: retryService,
            operation: { try await transport.data(for: request) }
        )
        return (data, statusCode)
    }
}
