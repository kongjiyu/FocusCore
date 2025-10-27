//
//  AppMonitor.swift
//  FocusCore
//
//  Created on October 26, 2025
//

import Foundation
import CoreData

/// Service for monitoring app usage and screen time
final class AppMonitor: AppMonitorProtocol {
    
    // MARK: - Constants
    
    private enum Constants {
        static let creditCostPerMinute = 1
        static let restrictedApps = [
            "com.facebook.Facebook",
            "com.instagram.app",
            "com.twitter.twitter",
            "com.tiktok.TikTok",
            "com.snapchat.Snapchat",
            "com.reddit.Reddit"
        ]
    }
    
    // MARK: - Properties
    
    static let shared = AppMonitor()
    
    private let focusSessionRepository: FocusSessionRepositoryProtocol
    private var currentSession: AppTrackingSession?
    
    // MARK: - Initialization
    
    init(focusSessionRepository: FocusSessionRepositoryProtocol = FocusSessionRepository()) {
        self.focusSessionRepository = focusSessionRepository
    }
    
    // MARK: - App Usage Tracking
    
    func startTracking(appID: String, appName: String) {
        // Stop any existing session first
        if currentSession != nil {
            stopTracking()
        }
        
        // Start new tracking session
        currentSession = AppTrackingSession(
            appID: appID,
            appName: appName,
            startTime: Date()
        )
        
        Logger.info("Started tracking app: \(appName)", category: "AppMonitor")
    }
    
    @discardableResult
    func stopTracking() -> TimeInterval {
        guard let session = currentSession else {
            return 0
        }
        
        let duration = session.duration
        
        // Create focus session record
        _ = focusSessionRepository.createSession(
            appID: session.appID,
            appName: session.appName,
            duration: duration,
            creditsSpent: 0 // Credits spent separately via CreditEngine
        )
        
        let durationMinutes = Int(duration / 60)
        Logger.info("Stopped tracking app: \(session.appName), duration: \(durationMinutes) min", category: "AppMonitor")
        
        // Clear current session
        currentSession = nil
        
        return duration
    }
    
    func getCurrentSession() -> AppTrackingSession? {
        return currentSession
    }
    
    // MARK: - Screen Time Analytics
    
    func getTodayScreenTime() -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return getScreenTime(for: today)
    }
    
    func getScreenTime(for date: Date) -> Int {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        return getScreenTime(from: startOfDay, to: endOfDay)
    }
    
    func getScreenTime(from startDate: Date, to endDate: Date) -> Int {
        let sessions = focusSessionRepository.fetchSessions(from: startDate, to: endDate)
        
        let totalMinutes = sessions.reduce(0) { total, session in
            // Convert seconds to minutes
            return total + Int(session.duration / 60)
        }
        
        return totalMinutes
    }
    
    func getTodayAppBreakdown() -> [String: Int] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return getAppBreakdown(for: today)
    }
    
    func getAppBreakdown(for date: Date) -> [String: Int] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let sessions = focusSessionRepository.fetchSessions(from: startOfDay, to: endOfDay)
        
        var breakdown: [String: Int] = [:]
        
        for session in sessions {
            guard let appID = session.appID else { continue }
            let minutes = Int(session.duration / 60)
            breakdown[appID, default: 0] += minutes
        }
        
        return breakdown
    }
    
    // MARK: - Most Used Apps
    
    func getMostUsedApps(limit: Int) -> [AppUsageInfo] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        
        return getMostUsedApps(from: today, to: tomorrow, limit: limit)
    }
    
    func getMostUsedApps(from startDate: Date, to endDate: Date, limit: Int) -> [AppUsageInfo] {
        let sessions = focusSessionRepository.fetchSessions(from: startDate, to: endDate)
        
        // Group by app ID
        var appStats: [String: (name: String, totalMinutes: Int, sessionCount: Int)] = [:]
        
        for session in sessions {
            guard let appID = session.appID,
                  let appName = session.appName else { continue }
            
            let minutes = Int(session.duration / 60)
            
            if var stats = appStats[appID] {
                stats.totalMinutes += minutes
                stats.sessionCount += 1
                appStats[appID] = stats
            } else {
                appStats[appID] = (appName, minutes, 1)
            }
        }
        
        // Convert to AppUsageInfo and sort by total minutes
        let usageInfo = appStats.map { appID, stats in
            AppUsageInfo(
                appID: appID,
                appName: stats.name,
                totalMinutes: stats.totalMinutes,
                sessionCount: stats.sessionCount
            )
        }
        
        return Array(usageInfo.sorted { $0.totalMinutes > $1.totalMinutes }.prefix(limit))
    }
    
    // MARK: - Focus Session Integration
    
    func requiresCredits(_ appID: String) -> Bool {
        return Constants.restrictedApps.contains(appID)
    }
    
    func getCreditCost(for appID: String, duration: Int) -> Int {
        guard requiresCredits(appID) else {
            return 0
        }
        
        return duration * Constants.creditCostPerMinute
    }
}
