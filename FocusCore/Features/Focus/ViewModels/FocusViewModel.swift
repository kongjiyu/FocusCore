//
//  FocusViewModel.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import Foundation
import Combine

/// View model for the Focus Mode view
@MainActor
final class FocusViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var isFocusModeActive = false
    @Published var currentSession: FocusSession?
    @Published var remainingTime: TimeInterval = 0
    @Published var currentBalance = 0
    @Published var errorMessage: String?
    @Published var showingAppPicker = false
    
    // MARK: - Dependencies
    
    private let focusModeManager: FocusModeManagerProtocol
    private let creditEngine: CreditEngineProtocol
    private let appMonitor: AppMonitorProtocol
    private let notificationManager: NotificationManagerProtocol
    
    private var timer: Timer?
    
    // MARK: - Initialization
    
    init(
        focusModeManager: FocusModeManagerProtocol? = nil,
        creditEngine: CreditEngineProtocol? = nil,
        appMonitor: AppMonitorProtocol? = nil,
        notificationManager: NotificationManagerProtocol? = nil
    ) {
        self.focusModeManager = focusModeManager ?? FocusModeManager.shared
        self.creditEngine = creditEngine ?? CreditEngine.shared
        self.appMonitor = appMonitor ?? AppMonitor.shared
        self.notificationManager = notificationManager ?? NotificationManager.shared
        
        updateState()
        startTimer()
    }
    
    deinit {
        timer?.invalidate()
    }
    
    // MARK: - State Management
    
    private func updateState() {
        isFocusModeActive = focusModeManager.isFocusModeActive
        currentSession = focusModeManager.currentFocusSession
        remainingTime = focusModeManager.getRemainingTime()
        currentBalance = creditEngine.currentBalance
        
        // Check if session expired
        if isFocusModeActive && focusModeManager.hasFocusModeExpired() {
            endFocusMode(reflect: false)
        }
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.updateState()
            }
        }
    }
    
    // MARK: - Focus Mode Control
    
    func startFocusMode(appID: String, appName: String, duration: Int) {
        let cost = appMonitor.getCreditCost(for: appID, duration: duration)
        
        let result = focusModeManager.startFocusMode(
            appID: appID,
            appName: appName,
            duration: duration,
            creditsToSpend: cost
        )
        
        switch result {
        case .success(let session):
            updateState()
            showingAppPicker = false
            
            // Schedule notification
            notificationManager.scheduleFocusEndNotification(for: session, appName: appName)
            
            Logger.info("Started focus mode: \(appName)", category: "FocusViewModel")
            
        case .failure(let error):
            errorMessage = error.localizedDescription
            Logger.error("Failed to start focus mode: \(error)", category: "FocusViewModel")
        }
    }
    
    func endFocusMode(reflect: Bool) {
        guard let session = currentSession else { return }
        
        let duration = focusModeManager.endFocusMode(reflect: reflect)
        
        // Cancel notification
        notificationManager.cancelFocusEndNotification(for: session)
        
        updateState()
        
        Logger.info("Ended focus mode, duration: \(duration) min, reflected: \(reflect)", category: "FocusViewModel")
    }
    
    func extendSession(by minutes: Int) {
        // End current and start new with extended time
        guard let session = currentSession,
              let appID = session.appID,
              let appName = session.appName else {
            return
        }
        
        let currentRemaining = Int(remainingTime / 60)
        let newDuration = currentRemaining + minutes
        
        endFocusMode(reflect: false)
        startFocusMode(appID: appID, appName: appName, duration: newDuration)
    }
    
    // MARK: - App Access
    
    func canAccessApp(_ appID: String, duration: Int) -> Bool {
        return focusModeManager.canAffordApp(appID, duration: duration)
    }
    
    func isAppBlocked(_ appID: String) -> Bool {
        return focusModeManager.isAppBlocked(appID)
    }
    
    func getTimeUntilAvailable(for appID: String) -> TimeInterval {
        return focusModeManager.getTimeUntilAvailable(for: appID)
    }
    
    // MARK: - Helper Methods
    
    func formatRemainingTime() -> String {
        let minutes = Int(remainingTime / 60)
        let seconds = Int(remainingTime.truncatingRemainder(dividingBy: 60))
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func getProgressPercentage() -> Double {
        guard let session = currentSession,
              let startedAt = session.startedAt,
              let expiresAt = session.expiresAt else {
            return 0
        }
        
        let totalDuration = expiresAt.timeIntervalSince(startedAt)
        let elapsed = Date().timeIntervalSince(startedAt)
        
        return min(1.0, max(0, elapsed / totalDuration))
    }
}
