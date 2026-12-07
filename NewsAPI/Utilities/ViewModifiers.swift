//
//  ViewModifiers.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-07.
//

import SwiftUI

extension View {
    func listRowStyle(
        background: Color = .clear,
        separatorVisibility: Visibility = .hidden
    ) -> some View {
        modifier(ListRowStyleModifier(
            background: background,
            separatorVisibility: separatorVisibility
        ))
    }

    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}

private struct ListRowStyleModifier: ViewModifier {
    let background: Color
    let separatorVisibility: Visibility

    func body(content: Content) -> some View {
        content
            .listRowBackground(background)
            .listRowSeparator(separatorVisibility)
    }
}

private struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    let w = proxy.size.width
                    let band = w * 0.4

                    LinearGradient(
                        colors: [.clear, .primary.opacity(0.15), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: band)
                    .offset(x: phase * (w + band) - band)
                }
            }
            .mask { content }
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 1.2)
                    .repeatForever(autoreverses: false)
                ) {
                    phase = 1
                }
            }
    }
}
