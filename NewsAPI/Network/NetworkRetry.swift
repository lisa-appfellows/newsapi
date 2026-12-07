//
//  NetworkRetry.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

protocol RetryService {
    func sleepBeforeRetry(for attempt: Int) async throws
}

struct NetworkRetry: RetryService {
    func sleepBeforeRetry(for attempt: Int) async throws {
        let base = 0.25
        let cap = 2.0
        let attempt = Double(max(0, attempt))
        let ceiling = min(cap, base * pow(2.0, attempt))

        let delay = Double.random(in: 0...ceiling)
        try await Task.sleep(for: .seconds(delay))
    }
}
