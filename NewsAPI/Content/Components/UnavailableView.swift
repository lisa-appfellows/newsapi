//
//  UnavailableView.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-06.
//

import SwiftUI

@MainActor
struct UnavailableView: View {
    let title: LocalizedStringResource
    let description: LocalizedStringResource
    let buttonTitle: LocalizedStringResource
    let action: () -> Void

    private var titleString: String { String(localized: title) }

    var body: some View {
        ContentUnavailableView {
            Label(titleString, systemImage: SystemKey.exclamationTriangleFill)
        } description: {
            Text(description)
        } actions: {
            Button(action: action) {
                Text(buttonTitle)
                    .bold()
                    .frame(height: 35)
                    .padding(.horizontal)
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

extension UnavailableView {
    static func failure(action: @escaping () -> Void) -> UnavailableView {
        let title = LocalKey.failureTitle
        let description = LocalKey.failureDescription
        let buttonTitle = LocalKey.retry
        return UnavailableView(
            title: title,
            description: description,
            buttonTitle: buttonTitle,
            action: action
        )
    }

    static func offline(action: @escaping () -> Void) -> UnavailableView {
        let title = LocalKey.offlineTitle
        let description = LocalKey.offlineDescription
        let buttonTitle = LocalKey.retry
        return UnavailableView(
            title: title,
            description: description,
            buttonTitle: buttonTitle,
            action: action
        )
    }

    static func empty(action: @escaping () -> Void) -> UnavailableView {
        let title = LocalKey.emptyFeedTitle
        let description = LocalKey.emptyFeedDescription
        let buttonTitle = LocalKey.retry
        return UnavailableView(
            title: title,
            description: description,
            buttonTitle: buttonTitle,
            action: action
        )
    }

    static func host(action: @escaping () -> Void) -> UnavailableView {
        let title = LocalKey.articleUnavailableTitle
        let description = LocalKey.articleUnavailableDescription
        let buttonTitle = LocalKey.close
        return UnavailableView(
            title: title,
            description: description,
            buttonTitle: buttonTitle,
            action: action
        )
    }
}

#Preview("Unavailable.Failure") {
    UnavailableView.failure {
        
    }
}

#Preview("Unavailable.Offline") {
    UnavailableView.offline {
        
    }
}

#Preview("Unavailable.Empty") {
    UnavailableView.empty {
        
    }
}
