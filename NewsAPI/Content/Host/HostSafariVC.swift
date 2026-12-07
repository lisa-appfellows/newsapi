//
//  HostSafariVC.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import SafariServices
import SwiftUI

struct HostSafariVC: UIViewControllerRepresentable {
    let url: URL
    let tintColor: Color

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let vc = SFSafariViewController(url: url)
        vc.preferredControlTintColor = UIColor(tintColor)
        return vc
    }
    
    func updateUIViewController(
        _ uiViewController: SFSafariViewController,
        context: Context
    ) {
        uiViewController.preferredControlTintColor = UIColor(tintColor)
    }
}
