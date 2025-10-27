//
//  FocusModeManager.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import Foundation

/// Service for managing focus mode sessions and app blocking
final class FocusModeManager: FocusModeManagerProtocol {
    
    // MARK: - Constants
    
    private enum Constants {
        static let minDuration = 1 // minutes
        static let maxDuration = 180 // 3 hours
    }
    
    // MARK: - Properties
    
    static let shared = FocusModeManager()
    
    private let focusSessionRepository: FocusSessionRepositoryProtocol
    private let creditEngine: CreditEngineProtocol
    private let appMonitor: AppMonitorProtocol
    
    // MARK: - Initialization
    
    init(
        focusSessionRepository: FocusSessionRepositoryProtocol = FocusSessionRepository(),
        creditEngine: CreditEngineProtocol = CreditEngine.shared,
        appMonitor: AppMonitorProtocol = AppMonitor.shared
    ) {
        self.focusSessionRepository = focusSessionRepository
        self.creditEngine = creditEngine
        self.appMonitor = appMonitor
    }
    
    // MARK: - Focus Mode State
    
    var isFocusModeActive: Bool {
        return currentFocusSession != nil
    }
    
    var currentFocusSession: FocusSession? {
        return focusSessionRepository.fetchActiveSession()
    }
    
    // MARK: - Focus Mode Control
    
    func startFocusMode(
        appID: String,
        appName: String,
        duration: Int,
        creditsToSpend: Int
    ) -> Result<FocusSession, FocusModeError> {
        // Check if already active
        if isFocusModeActive {
            return .failure(.alreadyActive)
        }
        
        // Validate duration
        guard duration >= Constants.minDuration && duration <= Constants.maxDuration else {
            return .failure(.invalidDuration)
        }
        
        // Check credits
        let currentBalance = creditEngine.currentBalance
        if creditsToSpend > currentBalance {
            return .failure(.insufficientCredits)
        }
        
        // Spend credits
        let spendSuccess = creditEngine.spendCredits(
            amount: creditsToSpend,
            appID: appID,
            appName: appName
        )
        
        guard spendSuccess else {
            return .failure(.insufficientCredits)
        }
        
        // Create focus session
        let durationSeconds = TimeInterval(duration * 60)
        let session = focusSessionRepository.createSession(
            appID: appID,
            appName: appName,
            duration: durationSeconds,
            creditsSpent: creditsToSpend
        )
        
        // Start app tracking
        appMonitor.startTracking(appID: appID, appName: appName)
        
        Logger.info("Started focus mode: \(appName) for \(duration) min", category: "FocusModeManager")
        
        return .success(session)
    }
    
    @discardableResult
    func endFocusMode(reflect: Bool) -> Int {
        guard let session = currentFocusSession else {
            return 0
        }
        
        // Stop app tracking
        let actualDuration = appMonitor.stopTracking()
        
        // End session
        focusSessionRepository.endSession(session)
        
        // Mark as reflected if chosen
        if reflect {
            focusSessionRepository.markAsReflected(session)
        }
        
        let durationMinutes = Int(actualDuration / 60)
        Logger.info("Ended focus mode: \(session.appName ?? "unknown"), duration: \(durationMinutes) min, reflected: \(reflect)", category: "FocusModeManager")
        
        return durationMinutes
    }
    
    func hasFocusModeExpired() -> Bool {
        guard let session = currentFocusSession,
              let expiresAt = session.expiresAt else {
            return false
        }
        
        return Date() >= expiresAt
    }
    
    func getRemainingTime() -> TimeInterval {
        guard let session = currentFocusSession,
              let expiresAt = session.expiresAt else {
            return 0
        }
        
        let remaining = expiresAt.timeIntervalSince(Date())
        return max(0, remaining)
    }
    
    // MARK: - App Blocking
    
    func isAppBlocked(_ appID: String) -> Bool {
        // App is blocked if:
        // 1. Focus mode is active AND
        // 2. The active app is different from the requested app
        
        guard let session = currentFocusSession else {
            // No focus mode active - check if app requires credits
            return appMonitor.requiresCredits(appID)
        }
        
        // If focus mode is active, only the current app is unblocked
        return session.appID != appID
    }
    
    func canAffordApp(_ appID: String, duration: Int) -> Bool {
        let cost = appMonitor.getCreditCost(for: appID, duration: duration)
        let balance = creditEngine.currentBalance
        
        return balance >= cost
    }
    
    func getTimeUntilAvailable(for appID: String) -> TimeInterval {
        // If no focus mode active, app is available now
        guard let session = currentFocusSession else {
            return 0
        }
        
        // If this is the active app, it's available now
        if session.appID == appID {
            return 0
        }
        
        // Otherwise, need to wait until current session expires
        return getRemainingTime()
    }
}
