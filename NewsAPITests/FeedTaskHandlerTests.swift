//
//  FeedTaskHandlerTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

@MainActor
final class FeedTaskHandlerTests: XCTestCase {
    private var taskHandler: FeedTaskHandler!

    override func setUp() {
        super.setUp()
        taskHandler = .init()
    }

    override func tearDown() {
        taskHandler.cancelTask()
        taskHandler = nil
        super.tearDown()
    }

    func testGenerationBumpsPerCall() async {
        var received = [Int]()

        taskHandler.loadTask { generation in
            received.append(generation)
        }
        await wait { received == [1] }
        XCTAssertTrue(taskHandler.isCurrentGeneration(1))
        

        taskHandler.loadTask { generation in
            received.append(generation)
        }
        await wait { received == [1, 2] }
        XCTAssertTrue(taskHandler.isCurrentGeneration(2))

        taskHandler.loadTask { generation in
            received.append(generation)
        }
        await wait { received == [1, 2, 3] }
        XCTAssertTrue(taskHandler.isCurrentGeneration(3))
    }

    func testSecondCallCancelsFirst() async {
        var parked: CheckedContinuation<Void, Never>?

        let task1 = taskHandler.loadTask { _ in
             await withCheckedContinuation { continuation in
                parked = continuation
            }
        }
        XCTAssertFalse(task1.isCancelled)
        XCTAssertTrue(taskHandler.isCurrentGeneration(1))

        await wait { parked != nil }

        taskHandler.loadTask { _ in }
        XCTAssertTrue(task1.isCancelled)
        XCTAssertTrue(taskHandler.isCurrentGeneration(2))

        parked?.resume()
    }

    func testOnlyCurrentGenerationClearsLoadingTask() async {
        var parked1: CheckedContinuation<Void, Never>?
        let task1 = taskHandler.loadTask { _ in
            await withCheckedContinuation { continuation in
                parked1 = continuation
            }
        }
        XCTAssertTrue(taskHandler.isCurrentGeneration(1))

        await wait { parked1 != nil }

        var parked2: CheckedContinuation<Void, Never>?
        let task2 = taskHandler.loadTask { _ in
            await withCheckedContinuation { continuation in
                parked2 = continuation
            }
        }
        XCTAssertTrue(taskHandler.isCurrentGeneration(2))
        XCTAssertTrue(task1.isCancelled)

        await wait { parked2 != nil }

        parked1?.resume()
        await task1.value
        XCTAssertFalse(task2.isCancelled)

        // task2 needs to still be held in order to cancel with the next task,
        // if task2 gets cancelled, then task1 didn't clear it
        taskHandler.loadTask { _ in }
        XCTAssertTrue(task2.isCancelled)
        XCTAssertTrue(taskHandler.isCurrentGeneration(3))

        parked2?.resume()
    }
}
