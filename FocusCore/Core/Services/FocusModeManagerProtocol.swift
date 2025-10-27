//
//  FocusModeManagerProtocol.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import Foundation

/// Protocol for focus mode management and app blocking
protocol FocusModeManagerProtocol {
    // MARK: - Focus Mode State
    
    /// Check if focus mode is currently active
    var isFocusModeActive: Bool { get }
    
    /// Get current focus session if active
    var currentFocusSession: FocusSession? { get }
    
    // MARK: - Focus Mode Control
    
    /// Start focus mode with app access
    /// - Parameters:
    ///   - appID: App bundle identifier
    ///   - appName: Display name of app
    ///   - duration: Session duration in minutes
    ///   - creditsToSpend: Credits to deduct
    /// - Returns: Result with session or error
    func startFocusMode(
        appID: String,
        appName: String,
        duration: Int,
        creditsToSpend: Int
    ) -> Result<FocusSession, FocusModeError>
    
    /// End focus mode early
    /// - Parameter reflect: Whether user chose to reflect
    /// - Returns: Session duration in minutes
    @discardableResult
    func endFocusMode(reflect: Bool) -> Int
    
    /// Check if focus mode has expired
    /// - Returns: True if expired
    func hasFocusModeExpired() -> Bool
    
    /// Get remaining time in current focus session
    /// - Returns: Remaining seconds, or 0 if no active session
    func getRemainingTime() -> TimeInterval
    
    // MARK: - App Blocking
    
    /// Check if an app is currently blocked
    /// - Parameter appID: App bundle identifier
    /// - Returns: True if app is blocked
    func isAppBlocked(_ appID: String) -> Bool
    
    /// Check if user has credits for app access
    /// - Parameters:
    ///   - appID: App bundle identifier
    ///   - duration: Intended duration in minutes
    /// - Returns: True if user can afford it
    func canAffordApp(_ appID: String, duration: Int) -> Bool
    
    /// Get time until app is available again
    /// - Parameter appID: App bundle identifier
    /// - Returns: Seconds until available, or 0 if available now
    func getTimeUntilAvailable(for appID: String) -> TimeInterval
}

/// Focus mode errors
enum FocusModeError: LocalizedError {
    case alreadyActive
    case insufficientCredits
    case invalidDuration
    case sessionCreationFailed
    case noActiveSession
    
    var errorDescription: String? {
        switch self {
        case .alreadyActive:
            return "Focus mode is already active"
        case .insufficientCredits:
            return "Insufficient credits for this session"
        case .invalidDuration:
            return "Session duration must be between 1 and 180 minutes"
        case .sessionCreationFailed:
            return "Failed to create focus session"
        case .noActiveSession:
            return "No active focus session"
        }
    }
}
