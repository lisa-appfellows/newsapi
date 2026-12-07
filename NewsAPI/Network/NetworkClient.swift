//
//  APIClient.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

protocol APIClient {
    func fetch(_ query: NewsQuery, page: Int) async throws -> NewsPage
}

final class NetworkClient: APIClient {
    private let transport: any DataTransporting
    private let config: NetworkConfig
    private let retryService: any RetryService

    init(
        transport: any DataTransporting,
        config: NetworkConfig,
        retryService: any RetryService
    ) {
        self.transport = transport
        self.config = config
        self.retryService = retryService
    }

    func fetch(_ query: NewsQuery, page: Int) async throws -> NewsPage {
        let url = try NetworkSupport.validURL(from: config.baseURL)
        let queryItems = queryItems(from: query.paramList(page: page))

        let loadedURL = url
            .appending(path: query.path.rawValue)
            .appending(queryItems: queryItems)

        var request = URLRequest(url: loadedURL)
        request.httpMethod = "GET"
        request.setValue(config.apiKey, forHTTPHeaderField: config.authHeader)

        return try await fetch(request, page: page)
    }

    private func queryItems(from params: [NewsParam]) -> [URLQueryItem] {
        params.map { param in
            let name = param.paramName.rawValue
            let value: String

            switch param {
            case .sources(let values):
                value = values
                    .map { $0.rawValue }
                    .joined(separator: ",")

            case .language(let language):
                value = language.rawValue

            case .pageSize(let int),
                 .page(let int):
                value = "\(int)"
            }

            return .init(name: name, value: value)
        }
    }

    private func fetch(_ request: URLRequest, page: Int) async throws -> NewsPage {
        let (data, statusCode) = try await NetworkSupport.fetchDataWithRetry(
            request,
            retryService: retryService,
            operation: { try await self.transport.data(for: request) }
        )

        let decoded = try decode(data, statusCode: statusCode)
        return try newsPage(from: decoded, page: page)
    }

    private func decode(_ data: Data, statusCode: Int) throws -> NewsResponse {
        do {
            return try JSONDecoder().decode(NewsResponse.self, from: data)
        } catch {
            throw NetworkError.decodingError(
                statusCode: statusCode,
                message: error.localizedDescription
            )
        }
    }

    private func newsPage(from newsResponse: NewsResponse, page: Int) throws -> NewsPage {
        guard let totalResults = newsResponse.totalResults,
              let articles = newsResponse.articles
        else {
            throw NetworkError.newsResponseError(
                code: newsResponse.code,
                message: newsResponse.message
            )
        }
        return NewsPage(totalResults: totalResults, page: page, articles: articles)
    }
}
