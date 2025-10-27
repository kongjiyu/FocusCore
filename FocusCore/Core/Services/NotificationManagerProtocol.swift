//
//  NotificationManagerProtocol.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import Foundation

/// Protocol for managing local notifications
protocol NotificationManagerProtocol {
    // MARK: - Permission
    
    /// Request notification permission from user
    /// - Returns: True if granted
    func requestPermission() async -> Bool
    
    /// Check if notifications are authorized
    /// - Returns: True if authorized
    func isAuthorized() async -> Bool
    
    // MARK: - Habit Reminders
    
    /// Schedule daily reminder for a habit
    /// - Parameters:
    ///   - habit: The habit to remind about
    ///   - time: Time of day for reminder
    func scheduleHabitReminder(for habit: Habit, at time: Date)
    
    /// Cancel reminder for a habit
    /// - Parameter habit: The habit to cancel
    func cancelHabitReminder(for habit: Habit)
    
    /// Update reminder time for a habit
    /// - Parameters:
    ///   - habit: The habit to update
    ///   - time: New time of day
    func updateHabitReminder(for habit: Habit, to time: Date)
    
    // MARK: - Focus Session Notifications
    
    /// Schedule notification for when focus session ends
    /// - Parameters:
    ///   - session: The focus session
    ///   - appName: Name of the app
    func scheduleFocusEndNotification(for session: FocusSession, appName: String)
    
    /// Cancel focus session end notification
    /// - Parameter session: The session to cancel
    func cancelFocusEndNotification(for session: FocusSession)
    
    // MARK: - Achievement Notifications
    
    /// Show notification for streak milestone
    /// - Parameters:
    ///   - habit: The habit with streak
    ///   - days: Number of streak days
    func notifyStreakMilestone(for habit: Habit, days: Int)
    
    /// Show notification for credit milestone
    /// - Parameter credits: Total credits earned
    func notifyCreditMilestone(credits: Int)
    
    // MARK: - Management
    
    /// Cancel all pending notifications
    func cancelAllNotifications()
    
    /// Get count of pending notifications
    /// - Returns: Number of scheduled notifications
    func getPendingNotificationCount() async -> Int
}
