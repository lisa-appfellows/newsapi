//
//  NetworkError.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

enum NetworkError: Equatable, Error, LocalizedError {
    case invalidRequest(String)
    case invalidResponse
    case offline
    case timeout
    case lostNetwork
    case unauthorized
    case rateLimited
    case retryableServerError
    case serverError
    case decodingError(statusCode: Int, message: String)
    case newsResponseError(code: String?, message: String?)
    case failedToFetch(String)

    var errorDescription: String? {
        switch self {
        case .invalidRequest(let message):
            return "Invalid request: \(message)"
        case .invalidResponse:
            return "Invalid response"
        case .offline:
            return "Offline"
        case .timeout:
            return "Timeout"
        case .lostNetwork:
            return "Lost network connection"
        case .unauthorized:
            return "Unauthorized"
        case .rateLimited:
            return "Rate Limited"
        case .retryableServerError:
            return "Retryable Server Error"
        case .serverError:
            return "Server Error"
        case .decodingError(let statusCode, let message):
            let responseMessage = HTTPURLResponse
                .localizedString(forStatusCode: statusCode)
            return "Decoding Error." +
            " Response Message: \(responseMessage)." +
            " Error Message: \(message)"
        case .newsResponseError(let code, let message):
            var m = "News Response Error."
            if let code { m += " Code: \(code)." }
            if let message { m += " Message: \(message)" }
            return m
        case .failedToFetch(let message):
            return "Failed to fetch: \(message)"
        }
    }

    init?(statusCode: Int) {
        switch statusCode {
        case 401: self = .unauthorized
        case 429: self = .rateLimited
        case 500, 502, 503, 504: self = .retryableServerError
        case 501..<600: self = .serverError
        default: return nil
        }
    }

    init?(error: Error) {
        switch error {
        case let networkError as NetworkError:
            self = networkError
        case let urlError as URLError where urlError.code == .notConnectedToInternet:
            self = .offline
        case let urlError as URLError where urlError.code == .timedOut:
            self = .timeout
        case let urlError as URLError where urlError.code == .networkConnectionLost:
            self = .lostNetwork
        case let urlError as URLError where urlError.code == .cancelled:
            return nil
        case _ as CancellationError:
            return nil
        default:
            self = .failedToFetch(error.localizedDescription)
        }
    }

    static func mapError(_ error: Error) -> Error {
        guard let networkError = NetworkError(error: error) else {
            return CancellationError()
        }
        return networkError
    }
}
