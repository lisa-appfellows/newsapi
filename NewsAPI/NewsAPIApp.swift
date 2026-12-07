//
//  NewsAPIApp.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import SwiftUI

@MainActor
@main
struct NewsAPIApp: App {
    @State private var appEnvironment: AppEnvironment

    init() {
        self.appEnvironment = AppEnvironment(isFixture: true)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.isFixture, appEnvironment.isFixture)
                .environment(\.feedImageLoader, appEnvironment.feedImageLoader)
                .environment(appEnvironment)
        }
    }
}
