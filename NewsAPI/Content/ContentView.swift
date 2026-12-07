//
//  ContentView.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import SwiftUI

@MainActor
struct ContentView: View {
    @Environment(\.locale) private var locale
    @Environment(AppEnvironment.self) private var env

    private var query: NewsQuery {
        .init(pageSize: 20, locale: locale)
    }

    var body: some View {
        @Bindable var loader = env.feedLoader

        NavigationStack {
            Group {
                switch loader.loadingEvent {
                case .loading:
                    LoadingView()
                case .success(let newsFeed):
                    if newsFeed.articles.isEmpty {
                        UnavailableView.empty { loader.load(query) }
                    } else {
                        FeedView(
                            loader: loader,
                            newsFeed: newsFeed,
                            query: query
                        )
                    }
                case .offline:
                    UnavailableView.offline { loader.load(query) }
                case .failure:
                    UnavailableView.failure { loader.load(query) }
                }
            }
            .task(id: env.isFixture) {
                loader.load(query)
            }
            .navigationTitle(Text(LocalKey.news))
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EnvironmentIndicator()
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(AppEnvironment(isFixture: true))
}
