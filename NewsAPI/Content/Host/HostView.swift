//
//  HostView.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import SwiftUI

struct HostView: View {
    let urlString: String
    private var url: URL? { URL(string: urlString) }

    var body: some View {
        if let url {
            HostSafariVC(url: url, tintColor: .blue)
                .ignoresSafeArea()
        } else {
            HostUnavailableView()
        }
    }
}

//#Preview("Available") {
//    HostView(urlString: "https://example.com")
//}
//
//#Preview("Unavailable") {
//    HostView(urlString: "")
//}
