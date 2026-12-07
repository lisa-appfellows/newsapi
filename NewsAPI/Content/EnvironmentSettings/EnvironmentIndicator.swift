//
//  EnvironmentIndicator.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-06.
//

import SwiftUI

@MainActor
struct EnvironmentIndicator: View {
    @Environment(AppEnvironment.self) private var env
    @State private var isPresenting = false

    private var title: LocalizedStringResource {
        env.isFixture ?
        LocalKey.fixture :
        LocalKey.live
    }

    var body: some View {
        Button {
            isPresenting = true
        } label: {
            Text(title)
                .font(.caption)
                .textCase(.uppercase)
                .tracking(1.8)
        }
        .sheet(isPresented: $isPresenting) {
            EnvironmentSettings(
                isFixture: env.isFixture,
                isAPIKeyPresent: env.apiKeyPresent
            )
            .presentationDetents([.medium])
        }
    }
}

#Preview {
    EnvironmentIndicator()
        .environment(AppEnvironment(isFixture: true))
}
