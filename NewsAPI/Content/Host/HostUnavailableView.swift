//
//  HostUnavailableView.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import SwiftUI

struct HostUnavailableView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            UnavailableView.host { dismiss() }
                .toolbar {
                    ToolbarButton.close {
                        dismiss()
                    }
                }
        }
    }
}

#Preview {
    HostUnavailableView()
}
