//
//  XCTestCase+Ext.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import Foundation
import XCTest

extension XCTestCase {
    @MainActor
    func wait(
        timeout: TimeInterval = 3,
        never forbidden: @escaping () -> Bool = { false },
        for condition: @escaping () -> Bool,
        file: StaticString = #file,
        line: UInt = #line
    ) async {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if forbidden() {
                XCTFail("Forbidden condition observed", file: file, line: line)
                return
            }
            if condition() { return }
            await Task.yield()
        }
        if condition() { return }
        XCTFail("Condition never satisfied", file: file, line: line)
    }

    func settle(duration: Duration = .milliseconds(500)) async throws {
        try await Task.sleep(for: duration)
    }
}
