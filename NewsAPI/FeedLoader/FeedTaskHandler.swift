//
//  FeedTask.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

@MainActor
@Observable
final class FeedTaskHandler {
    private var loadingTask: Task<Void, Never>?
    private var generation = 0

    func isCurrentGeneration(_ generation: Int) -> Bool {
        self.generation == generation
    }

    func cancelTask() {
        loadingTask?.cancel()
        loadingTask = nil
    }

    @discardableResult
    func loadTask(
        operation: @escaping (_ generation: Int) async -> Void
    ) -> Task<Void, Never> {
        loadingTask?.cancel()
        generation += 1
        let currentGeneration = generation

        let task = Task {
            await operation(currentGeneration)
            guard currentGeneration == generation else { return }
            loadingTask = nil
        }

        loadingTask = task
        return task
    }
}
