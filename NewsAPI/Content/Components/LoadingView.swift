//
//  LoadingView.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-06.
//

import SwiftUI

@MainActor
struct LoadingView: View {
    var body: some View {
        List {
            Section {
                ForEach(1...10, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.systemGray5))
                        .frame(height: 360)
                        .listRowStyle()
                        .shimmer()
                }
            }
        }
        .listStyle(.plain)
    }
}

#Preview("LoadingView") {
    LoadingView()
}
