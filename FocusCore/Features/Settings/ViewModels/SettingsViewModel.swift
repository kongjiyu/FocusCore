//
//  SettingsViewModel.swift
//  FocusCore
//
//  Created on 2025-10-27.
//

import SwiftUI
import Combine
import UserNotifications

@MainActor
final class SettingsViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var notificationsEnabled = false
    @Published var habitRemindersEnabled = true
    @Published var focusEndNotificationsEnabled = true
    @Published var achievementNotificationsEnabled = true
    
    @Published var defaultFocusDuration: TimeInterval = 25 * 60 // 25 minutes
    @Published var breakDuration: TimeInterval = 5 * 60 // 5 minutes
    @Published var extendDuration: TimeInterval = 15 * 60 // 15 minutes
    
    @Published var showOnboarding = false
    @Published var isDeletingData = false
    @Published var showDeleteConfirmation = false
    
    // MARK: - Dependencies
    
    private let notificationManager: NotificationManagerProtocol
    private let habitRepository: HabitRepositoryProtocol
    private let creditEngine: CreditEngineProtocol
    
    // MARK: - Initialization
    
    init(
        notificationManager: NotificationManagerProtocol? = nil,
        habitRepository: HabitRepositoryProtocol? = nil,
        creditEngine: CreditEngineProtocol? = nil
    ) {
        self.notificationManager = notificationManager ?? NotificationManager()
        self.habitRepository = habitRepository ?? HabitRepository()
        self.creditEngine = creditEngine ?? CreditEngine()
        
        loadSettings()
    }
    
    // MARK: - Settings Management
    
    func loadSettings() {
        let defaults = UserDefaults.standard
        
        // Load notification preferences
        habitRemindersEnabled = defaults.bool(forKey: Constants.UserDefaultsKeys.habitRemindersEnabled)
        focusEndNotificationsEnabled = defaults.bool(forKey: Constants.UserDefaultsKeys.focusEndNotificationsEnabled)
        achievementNotificationsEnabled = defaults.bool(forKey: Constants.UserDefaultsKeys.achievementNotificationsEnabled)
        
        // Load focus preferences
        defaultFocusDuration = defaults.double(forKey: Constants.UserDefaultsKeys.defaultFocusDuration)
        if defaultFocusDuration == 0 { defaultFocusDuration = 25 * 60 }
        
        breakDuration = defaults.double(forKey: Constants.UserDefaultsKeys.breakDuration)
        if breakDuration == 0 { breakDuration = 5 * 60 }
        
        extendDuration = defaults.double(forKey: Constants.UserDefaultsKeys.extendDuration)
        if extendDuration == 0 { extendDuration = 15 * 60 }
        
        // Check notification authorization
        Task {
            await checkNotificationStatus()
        }
    }
    
    func saveSettings() {
        let defaults = UserDefaults.standard
        
        // Save notification preferences
        defaults.set(habitRemindersEnabled, forKey: Constants.UserDefaultsKeys.habitRemindersEnabled)
        defaults.set(focusEndNotificationsEnabled, forKey: Constants.UserDefaultsKeys.focusEndNotificationsEnabled)
        defaults.set(achievementNotificationsEnabled, forKey: Constants.UserDefaultsKeys.achievementNotificationsEnabled)
        
        // Save focus preferences
        defaults.set(defaultFocusDuration, forKey: Constants.UserDefaultsKeys.defaultFocusDuration)
        defaults.set(breakDuration, forKey: Constants.UserDefaultsKeys.breakDuration)
        defaults.set(extendDuration, forKey: Constants.UserDefaultsKeys.extendDuration)
        
        Logger.info("Settings saved", category: "Settings")
    }
    
    // MARK: - Notification Management
    
    func checkNotificationStatus() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        notificationsEnabled = settings.authorizationStatus == .authorized
    }
    
    func requestNotificationPermission() async {
        let granted = await notificationManager.requestPermission()
        notificationsEnabled = granted
        
        if granted {
            Logger.info("Notification permission granted", category: "Settings")
        } else {
            Logger.warning("Notification permission denied", category: "Settings")
        }
    }
    
    func openNotificationSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
    
    // MARK: - Data Management
    
    func exportData() {
        // TODO: Implement data export (CSV/JSON)
        Logger.info("Data export requested", category: "Settings")
    }
    
    func deleteAllData() {
        isDeletingData = true
        
        Task {
            // Delete all habits
            let habits = habitRepository.fetchAll()
            for habit in habits {
                habitRepository.delete(habit)
            }
            
            // Reset credits by spending all remaining balance
            let currentBalance = creditEngine.currentBalance
            if currentBalance > 0 {
                _ = creditEngine.spendCredits(
                    amount: currentBalance,
                    appID: "system",
                    appName: "Data Reset"
                )
            }
            
            Logger.info("All data deleted successfully", category: "Settings")
            isDeletingData = false
            showDeleteConfirmation = false
        }
    }
    
    // MARK: - Onboarding
    
    func resetOnboarding() {
        UserDefaults.standard.set(false, forKey: Constants.UserDefaultsKeys.hasCompletedOnboarding)
        showOnboarding = true
        Logger.info("Onboarding reset", category: "Settings")
    }
    
    // MARK: - App Info
    
    var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    
    var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
    
    var formattedVersion: String {
        "\(appVersion) (\(buildNumber))"
    }
}
