//
//  NotificationManager.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import Foundation
import UserNotifications

/// Service for managing local notifications
final class NotificationManager: NotificationManagerProtocol {
    
    // MARK: - Constants
    
    private enum NotificationCategory {
        static let habitReminder = "HABIT_REMINDER"
        static let focusEnd = "FOCUS_END"
        static let achievement = "ACHIEVEMENT"
    }
    
    private enum NotificationIdentifier {
        static func habitReminder(_ habitID: UUID) -> String {
            return "habit_reminder_\(habitID.uuidString)"
        }
        
        static func focusEnd(_ sessionID: UUID) -> String {
            return "focus_end_\(sessionID.uuidString)"
        }
        
        static func achievement(_ type: String) -> String {
            return "achievement_\(type)"
        }
    }
    
    // MARK: - Properties
    
    static let shared = NotificationManager()
    
    private let center = UNUserNotificationCenter.current()
    
    // MARK: - Initialization
    
    init() {
        setupCategories()
    }
    
    // MARK: - Setup
    
    private func setupCategories() {
        let categories: Set<UNNotificationCategory> = [
            UNNotificationCategory(
                identifier: NotificationCategory.habitReminder,
                actions: [],
                intentIdentifiers: [],
                options: []
            ),
            UNNotificationCategory(
                identifier: NotificationCategory.focusEnd,
                actions: [],
                intentIdentifiers: [],
                options: []
            ),
            UNNotificationCategory(
                identifier: NotificationCategory.achievement,
                actions: [],
                intentIdentifiers: [],
                options: []
            )
        ]
        
        center.setNotificationCategories(categories)
    }
    
    // MARK: - Permission
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            Logger.info("Notification permission: \(granted)", category: "NotificationManager")
            return granted
        } catch {
            Logger.error("Failed to request notification permission: \(error)", category: "NotificationManager")
            return false
        }
    }
    
    func isAuthorized() async -> Bool {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus == .authorized
    }
    
    // MARK: - Habit Reminders
    
    func scheduleHabitReminder(for habit: Habit, at time: Date) {
        guard let habitID = habit.id,
              let habitName = habit.name else {
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = "Habit Reminder"
        content.body = "Time to complete: \(habitName)"
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.habitReminder
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)
        
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: components,
            repeats: true
        )
        
        let identifier = NotificationIdentifier.habitReminder(habitID)
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                Logger.error("Failed to schedule habit reminder: \(error)", category: "NotificationManager")
            } else {
                Logger.info("Scheduled habit reminder: \(habitName)", category: "NotificationManager")
            }
        }
    }
    
    func cancelHabitReminder(for habit: Habit) {
        guard let habitID = habit.id else { return }
        
        let identifier = NotificationIdentifier.habitReminder(habitID)
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        
        Logger.info("Cancelled habit reminder: \(habit.name ?? "unknown")", category: "NotificationManager")
    }
    
    func updateHabitReminder(for habit: Habit, to time: Date) {
        cancelHabitReminder(for: habit)
        scheduleHabitReminder(for: habit, at: time)
    }
    
    // MARK: - Focus Session Notifications
    
    func scheduleFocusEndNotification(for session: FocusSession, appName: String) {
        guard let sessionID = session.id,
              let expiresAt = session.expiresAt else {
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = "Focus Session Complete"
        content.body = "Your \(appName) session has ended. Time to reflect!"
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.focusEnd
        
        let timeInterval = expiresAt.timeIntervalSinceNow
        guard timeInterval > 0 else { return }
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: timeInterval,
            repeats: false
        )
        
        let identifier = NotificationIdentifier.focusEnd(sessionID)
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        center.add(request) { error in
            if let error = error {
                Logger.error("Failed to schedule focus end notification: \(error)", category: "NotificationManager")
            } else {
                Logger.info("Scheduled focus end notification for \(appName)", category: "NotificationManager")
            }
        }
    }
    
    func cancelFocusEndNotification(for session: FocusSession) {
        guard let sessionID = session.id else { return }
        
        let identifier = NotificationIdentifier.focusEnd(sessionID)
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        
        Logger.info("Cancelled focus end notification", category: "NotificationManager")
    }
    
    // MARK: - Achievement Notifications
    
    func notifyStreakMilestone(for habit: Habit, days: Int) {
        guard let habitName = habit.name else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "🔥 Streak Milestone!"
        content.body = "\(days)-day streak for \(habitName)! Keep it up!"
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.achievement
        
        let identifier = NotificationIdentifier.achievement("streak_\(days)")
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: nil // Immediate
        )
        
        center.add(request) { error in
            if let error = error {
                Logger.error("Failed to show streak notification: \(error)", category: "NotificationManager")
            }
        }
    }
    
    func notifyCreditMilestone(credits: Int) {
        let content = UNMutableNotificationContent()
        content.title = "🌟 Credit Milestone!"
        content.body = "You've earned \(credits) total credits! Amazing progress!"
        content.sound = .default
        content.categoryIdentifier = NotificationCategory.achievement
        
        let identifier = NotificationIdentifier.achievement("credits_\(credits)")
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: nil // Immediate
        )
        
        center.add(request) { error in
            if let error = error {
                Logger.error("Failed to show credit notification: \(error)", category: "NotificationManager")
            }
        }
    }
    
    // MARK: - Management
    
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
        Logger.info("Cancelled all notifications", category: "NotificationManager")
    }
    
    func getPendingNotificationCount() async -> Int {
        let requests = await center.pendingNotificationRequests()
        return requests.count
    }
}
