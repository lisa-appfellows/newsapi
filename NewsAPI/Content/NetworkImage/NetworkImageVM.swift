//
//  NetworkImageVM.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import UIKit

enum NetworkImageState: Equatable { case loading, image(UIImage), failure }

@Observable
final class NetworkImageVM {
    var state = NetworkImageState.loading

    func load(
        _ loader: FeedImageLoader,
        urlString: String?,
        width: CGFloat? = nil,
        height: CGFloat? = nil,
        scale: CGFloat
    ) async {
        guard let urlString else {
            state = .failure
            return
        }

        state = .loading

        do {
            guard let uiImage = try await loader.load(
                urlString: urlString,
                width: width,
                height: height,
                scale: scale
            ) else {
                state = .failure
                return
            }
            state = .image(uiImage)
        } catch {
            state = .failure
        }
    }
}
