//
//  Logging.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import Foundation
import OSLog

enum Logging {
    private static let subsystem = "dev.appfellows.NewsAPI"
    static let loader = Logger(subsystem: subsystem, category: "Loader")
    static let network = Logger(subsystem: subsystem, category: "Network")
}
