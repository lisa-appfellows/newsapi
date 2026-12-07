//
//  BannerView.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-07.
//

import SwiftUI

struct BannerView: View {
    let banner: LoadingBanner
    let action: () -> Void

    var body: some View {
        let model = BannerViewModel(banner: banner)

        HStack(spacing: 16) {
            Image(systemName: model.systemName)
                .font(.title2)
                .foregroundStyle(model.tint)
            Text(model.title)
                .font(.subheadline)
            Button(action: action) {
                Text(model.buttonTitle)
                    .bold()
            }
            .buttonStyle(.bordered)
            .tint(model.tint)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct BannerViewModel {
    let banner: LoadingBanner

    var systemName: String { SystemKey.exclamationTriangleFill }
    var buttonTitle: LocalizedStringResource { LocalKey.retry }
    var tint: Color { .orange }
    var title: LocalizedStringResource {
        switch banner {
        case .failedToLoad:
            LocalKey.failureDescription
        case .failedToLoadMore:
            LocalKey.loadMoreFailureDescription
        case .offline:
            LocalKey.offlineDescription
        }
    }
}
