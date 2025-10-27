//
//  Constants.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import Foundation

/// App-wide constants
enum Constants {
    
    // MARK: - Credits
    enum Credits {
        static let maxDailyEarnings = 100
        static let streakBonusInterval = 5 // Every 5 days
        static let streakBonusPercentage = 10 // 10% bonus
        static let reflectExitBonus = 2
    }
    
    // MARK: - Habits
    enum Habits {
        static let maxNameLength = 50
        static let minCreditValue = 1
        static let maxCreditValue = 50
        static let defaultCreditValue = 10
        static let maxPhotoProofSize = 2 * 1024 * 1024 // 2MB
    }
    
    // MARK: - Unlock Options
    enum Unlock {
        static let shortDuration: TimeInterval = 5 * 60 // 5 minutes
        static let mediumDuration: TimeInterval = 15 * 60 // 15 minutes
        static let longDuration: TimeInterval = 30 * 60 // 30 minutes
        
        static let shortCost = 3
        static let mediumCost = 8
        static let longCost = 15
    }
    
    // MARK: - UserDefaults Keys
    enum UserDefaultsKeys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let creditBalance = "creditBalance"
        static let lastResetDate = "lastResetDate"
        static let creditsEarnedToday = "creditsEarnedToday"
        static let cloudSyncEnabled = "cloudSyncEnabled"
        static let notificationsEnabled = "notificationsEnabled"
        
        // Settings-specific keys
        static let habitRemindersEnabled = "habitRemindersEnabled"
        static let focusEndNotificationsEnabled = "focusEndNotificationsEnabled"
        static let achievementNotificationsEnabled = "achievementNotificationsEnabled"
        static let defaultFocusDuration = "defaultFocusDuration"
        static let breakDuration = "breakDuration"
        static let extendDuration = "extendDuration"
    }
    
    // MARK: - Notification Identifiers
    enum NotificationIdentifiers {
        static let habitReminder = "habit_reminder_"
        static let unlockExpired = "unlock_expired_"
        static let streakMilestone = "streak_milestone_"
        static let dailyReflection = "daily_reflection"
    }
    
    // MARK: - Animation
    enum Animation {
        static let defaultDuration = 0.3
        static let hapticDelay = 0.05
    }
}
