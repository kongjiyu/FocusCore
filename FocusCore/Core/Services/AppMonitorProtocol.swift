//
//  AppMonitorProtocol.swift
//  FocusCore
//
//  Created on October 26, 2025
//

import Foundation

/// Protocol for app usage monitoring and screen time tracking
protocol AppMonitorProtocol {
    // MARK: - App Usage Tracking
    
    /// Start tracking usage for a specific app
    /// - Parameters:
    ///   - appID: App bundle identifier
    ///   - appName: Display name of the app
    func startTracking(appID: String, appName: String)
    
    /// Stop tracking current app usage
    /// - Returns: Duration in seconds
    @discardableResult
    func stopTracking() -> TimeInterval
    
    /// Get current active tracking session
    /// - Returns: Optional tracking session info
    func getCurrentSession() -> AppTrackingSession?
    
    // MARK: - Screen Time Analytics
    
    /// Get total screen time for today
    /// - Returns: Total minutes of screen time
    func getTodayScreenTime() -> Int
    
    /// Get total screen time for a specific date
    /// - Parameter date: Date to query
    /// - Returns: Total minutes of screen time
    func getScreenTime(for date: Date) -> Int
    
    /// Get screen time for a date range
    /// - Parameters:
    ///   - startDate: Start of range
    ///   - endDate: End of range
    /// - Returns: Total minutes of screen time
    func getScreenTime(from startDate: Date, to endDate: Date) -> Int
    
    /// Get screen time breakdown by app for today
    /// - Returns: Dictionary of app ID to minutes
    func getTodayAppBreakdown() -> [String: Int]
    
    /// Get screen time breakdown by app for a date
    /// - Parameter date: Date to query
    /// - Returns: Dictionary of app ID to minutes
    func getAppBreakdown(for date: Date) -> [String: Int]
    
    // MARK: - Most Used Apps
    
    /// Get most used apps for today
    /// - Parameter limit: Maximum number of apps to return
    /// - Returns: Array of app usage info sorted by time
    func getMostUsedApps(limit: Int) -> [AppUsageInfo]
    
    /// Get most used apps for a date range
    /// - Parameters:
    ///   - startDate: Start of range
    ///   - endDate: End of range
    ///   - limit: Maximum number of apps to return
    /// - Returns: Array of app usage info sorted by time
    func getMostUsedApps(from startDate: Date, to endDate: Date, limit: Int) -> [AppUsageInfo]
    
    // MARK: - Focus Session Integration
    
    /// Check if an app access requires credits
    /// - Parameter appID: App bundle identifier
    /// - Returns: True if app requires credit spending
    func requiresCredits(_ appID: String) -> Bool
    
    /// Get credit cost for app access
    /// - Parameters:
    ///   - appID: App bundle identifier
    ///   - duration: Intended usage duration in minutes
    /// - Returns: Credit cost
    func getCreditCost(for appID: String, duration: Int) -> Int
}

/// Current app tracking session
struct AppTrackingSession {
    let appID: String
    let appName: String
    let startTime: Date
    var duration: TimeInterval {
        return Date().timeIntervalSince(startTime)
    }
}

/// App usage information
struct AppUsageInfo {
    let appID: String
    let appName: String
    let totalMinutes: Int
    let sessionCount: Int
}
