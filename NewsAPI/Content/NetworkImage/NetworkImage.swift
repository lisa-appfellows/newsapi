//
//  NetworkImage.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import SwiftUI

struct NetworkImage: View {
    @Environment(\.displayScale) private var scale
    @Environment(\.feedImageLoader) private var loader

    let urlString: String?
    let width: CGFloat?
    let height: CGFloat?

    @State private var vm = NetworkImageVM()

    init(urlString: String?, width: CGFloat? = nil, height: CGFloat? = nil) {
        self.urlString = urlString
        self.width = width
        self.height = height
    }

    var body: some View {
        Group {
            switch vm.state {
            case .loading:
                ImageLoadingView(width: width, height: height)
            case .image(let uiImage):
                ImageView(uiImage: uiImage, width: width, height: height)
            case .failure:
                ImagePlaceholder(width: width, height: height)
            }
        }
        .task(id: urlString) {
            await vm.load(
                loader,
                urlString: urlString, 
                width: width,
                height: height,
                scale: scale
            )
        }
    }
}

private struct ImageLoadingView: View {
    let width: CGFloat?
    let height: CGFloat?

    var body: some View {
        ImagePlaceholder(width: width, height: height)
            .shimmer()
    }
}

private struct ImageView: View {
    let uiImage: UIImage
    let width: CGFloat?
    let height: CGFloat?

    var body: some View {
        Color.clear
            .frame(width: width, height: height)
            .frame(
                maxWidth: width == nil ? .infinity : nil,
                maxHeight: height == nil ? .infinity : nil
            )
            .overlay {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
    }
}

private struct ImagePlaceholder: View {
    let width: CGFloat?
    let height: CGFloat?

    var body: some View {
        Color(.systemGray5)
            .frame(width: width, height: height)
            .frame(
                maxWidth: width == nil ? .infinity : nil,
                maxHeight: height == nil ? .infinity : nil
            )
    }
}
