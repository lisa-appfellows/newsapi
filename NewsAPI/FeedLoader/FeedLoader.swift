//
//  FeedLoader.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation

enum LoadingEvent: Equatable { case loading, success(NewsFeed), offline, failure }
enum LoadingBanner { case failedToLoad, failedToLoadMore, offline }

@MainActor
@Observable
final class FeedLoader {
    private let client: any APIClient
    private let taskHandler: FeedTaskHandler

    private(set) var loadingEvent = LoadingEvent.loading
    private(set) var loadingBanner: LoadingBanner?

    var currentFeed: NewsFeed? {
        if case .success(let newsFeed) = loadingEvent {
            return newsFeed
        }
        return nil
    }

    var canLoadMore: Bool {
        guard let currentFeed else { return false }
        if currentFeed.articles.isEmpty { return false }
        return currentFeed.totalResults > currentFeed.articles.count
    }

    private var isLoading = false
    private(set) var isLoadingMore = false

    init(client: any APIClient, taskHandler: FeedTaskHandler) {
        self.client = client
        self.taskHandler = taskHandler
    }

    func loadAsync(_ query: NewsQuery) async {
        let task = loadTask(query)
        await task?.value
    }

    func load(_ query: NewsQuery) {
        loadTask(query)
    }

    @discardableResult
    private func loadTask(_ query: NewsQuery) -> Task<Void, Never>? {
        guard !isLoading else { return nil }

        loadingBanner = nil
        isLoading = true
        if currentFeed == nil {
            loadingEvent = .loading
        }

        taskHandler.cancelTask()
        if isLoadingMore {
            isLoadingMore = false
        }

        let task = taskHandler.loadTask { [weak self] generation in
            guard let self else { return }

            do {
                let newsPage = try await client.fetch(query, page: 1)
                
                guard isActiveTask(for: generation) else { return }

                let feed = NewsFeed(fromNewsPage: newsPage)
                loadingEvent = .success(feed)
    
                finishLoadingTask(for: generation)
            } catch {
                Logging.loader.error("\(error.localizedDescription)")
                guard isCurrentGeneration(generation) else { return }

                if currentFeed == nil {
                    loadingEvent = isOfflineError(error) ? .offline : .failure
                } else {
                    loadingBanner = isOfflineError(error) ? .offline : .failedToLoad
                }

                finishLoadingTask(for: generation)
            }
        }

        return task
    }

    func loadMore(_ query: NewsQuery) {
        guard !isLoading, !isLoadingMore else { return }

        loadingBanner = nil

        guard let currentFeed else {
            load(query)
            return
        }

        guard currentFeed.totalResults > currentFeed.articles.count else {
            return
        }

        isLoadingMore = true
        taskHandler.cancelTask()
        taskHandler.loadTask { [weak self] generation in
            guard let self else { return }
    
            do {
                let page = currentFeed.lastPage + 1
                let newsPage = try await client.fetch(query, page: page)

                guard isActiveTask(for: generation) else { return }

                let updatedFeed = currentFeed.update(fromNewsPage: newsPage)
                loadingEvent = .success(updatedFeed)

                finishLoadingMoreTask(for: generation)
            } catch {
                Logging.loader.error("\(error.localizedDescription)")
                guard isCurrentGeneration(generation) else { return }

                loadingBanner = isOfflineError(error) ? .offline : .failedToLoadMore
                finishLoadingMoreTask(for: generation)
            }
        }
    }

    private func isCurrentGeneration(_ generation: Int) -> Bool {
        taskHandler.isCurrentGeneration(generation)
    }

    private func isActiveTask(for generation: Int) -> Bool {
        guard !Task.isCancelled && isCurrentGeneration(generation) else {
            return false
        }
        return true
    }

    private func isOfflineError(_ error: Error) -> Bool {
        NetworkError(error: error) == .offline
    }

    private func finishLoadingTask(for generation: Int) {
        guard isCurrentGeneration(generation) else { return }
        isLoading = false
    }

    private func finishLoadingMoreTask(for generation: Int) {
        guard isCurrentGeneration(generation) else { return }
        isLoadingMore = false
    }
}
