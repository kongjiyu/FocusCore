//
//  Logger.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import Foundation
import OSLog

/// Centralized logging utility using OSLog
enum Logger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.focuscore.app"
    
    /// Log informational messages
    static func info(_ message: String, category: String = "General") {
        let logger = OSLog(subsystem: subsystem, category: category)
        os_log(.info, log: logger, "%{public}@", message)
    }
    
    /// Log error messages
    static func error(_ message: String, category: String = "General") {
        let logger = OSLog(subsystem: subsystem, category: category)
        os_log(.error, log: logger, "%{public}@", message)
    }
    
    /// Log debug messages (only in DEBUG builds)
    static func debug(_ message: String, category: String = "General") {
        #if DEBUG
        let logger = OSLog(subsystem: subsystem, category: category)
        os_log(.debug, log: logger, "%{public}@", message)
        #endif
    }
    
    /// Log warnings
    static func warning(_ message: String, category: String = "General") {
        let logger = OSLog(subsystem: subsystem, category: category)
        os_log(.default, log: logger, "⚠️ %{public}@", message)
    }
}
