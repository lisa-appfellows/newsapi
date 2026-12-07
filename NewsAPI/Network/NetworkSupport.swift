//
//  NetworkSupport.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

typealias FetchResponse = (Data, HTTPURLResponse)
typealias StatusResponse = (Data, Int)

enum NetworkSupport {
    static func checkStatusCode(_ statusCode: Int) throws {
        if let networkError = NetworkError(statusCode: statusCode) {
            throw networkError
        }
    }

    static func validURL(from urlString: String) throws -> URL {
        guard let components = URLComponents(string: urlString),
              let scheme = components.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              let host = components.host,
              !host.isEmpty, host.contains("."),
              let url = URL(string: urlString)
        else {
            throw NetworkError.invalidRequest("Could not build URL from string: \(urlString)")
        }
        return url
    }

    static func canRetry(_ error: NetworkError) -> Bool {
        error == .timeout ||
        error == .lostNetwork ||
        error == .retryableServerError
    }

    static func fetchDataWithRetry(
        _ request: URLRequest,
        page: Int? = nil,
        retryService: any RetryService,
        maxRetryAttempts: Int = 2,
        operation: () async throws -> FetchResponse
    ) async throws -> StatusResponse {
        var attempt = 0
        retryLoop: while attempt <= maxRetryAttempts {
            do {
                let (data, response) = try await operation()
                let statusCode = response.statusCode
                try checkStatusCode(statusCode)
                return (data, statusCode)
            } catch {
                guard let networkError = NetworkError(error: error),
                      canRetry(networkError)
                else { throw error }
                attempt += 1
                if attempt <= maxRetryAttempts {
                    try await retryService.sleepBeforeRetry(for: attempt)
                }
                continue retryLoop
            }
        }
        throw NetworkError.failedToFetch("Exhausted retries")
    }
}
