//
//  HomeViewModel.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import Foundation
import Combine

/// View model for the Home/Dashboard view
@MainActor
final class HomeViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var currentBalance = 0
    @Published var todayHabits: [Habit] = []
    @Published var completedToday = 0
    @Published var todayScreenTime = 0
    @Published var isFocusModeActive = false
    @Published var longestStreak = 0
    @Published var creditsEarnedToday = 0
    
    // MARK: - Dependencies
    
    private let creditEngine: CreditEngineProtocol
    private let habitRepository: HabitRepositoryProtocol
    private let habitManager: HabitManagerProtocol
    private let appMonitor: AppMonitorProtocol
    private let focusModeManager: FocusModeManagerProtocol
    
    private var timer: Timer?
    
    // MARK: - Initialization
    
    init(
        creditEngine: CreditEngineProtocol? = nil,
        habitRepository: HabitRepositoryProtocol? = nil,
        habitManager: HabitManagerProtocol? = nil,
        appMonitor: AppMonitorProtocol? = nil,
        focusModeManager: FocusModeManagerProtocol? = nil
    ) {
        self.creditEngine = creditEngine ?? CreditEngine.shared
        self.habitRepository = habitRepository ?? HabitRepository()
        self.habitManager = habitManager ?? HabitManager.shared
        self.appMonitor = appMonitor ?? AppMonitor.shared
        self.focusModeManager = focusModeManager ?? FocusModeManager.shared
        
        loadDashboard()
        startPeriodicRefresh()
    }
    
    deinit {
        timer?.invalidate()
    }
    
    // MARK: - Data Loading
    
    func loadDashboard() {
        loadCreditBalance()
        loadTodayHabits()
        loadScreenTime()
        loadFocusMode()
        loadStreaks()
    }
    
    private func loadCreditBalance() {
        currentBalance = creditEngine.currentBalance
        creditsEarnedToday = creditEngine.creditsEarnedToday
    }
    
    private func loadTodayHabits() {
        let allHabits = habitRepository.fetchAll()
        todayHabits = filterTodayHabits(allHabits)
        
        completedToday = todayHabits.filter { habitManager.isCompletedToday($0) }.count
    }
    
    private func loadScreenTime() {
        todayScreenTime = appMonitor.getTodayScreenTime()
    }
    
    private func loadFocusMode() {
        isFocusModeActive = focusModeManager.isFocusModeActive
    }
    
    private func loadStreaks() {
        let allHabits = habitRepository.fetchAll()
        longestStreak = allHabits.map { habitManager.calculateStreak(for: $0) }.max() ?? 0
    }
    
    private func startPeriodicRefresh() {
        // Refresh dashboard every 30 seconds
        timer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.loadDashboard()
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func filterTodayHabits(_ habits: [Habit]) -> [Habit] {
        let calendar = Calendar.current
        let today = calendar.component(.weekday, from: Date())
        
        return habits.filter { habit in
            guard let frequency = habit.frequency else { return false }
            
            switch frequency {
            case "daily":
                return true
            case "weekly":
                return today == 1 // Sunday for weekly review
            case "custom":
                return true
            default:
                return true
            }
        }
    }
    
    func getCompletionPercentage() -> Double {
        guard !todayHabits.isEmpty else { return 0 }
        return Double(completedToday) / Double(todayHabits.count)
    }
    
    func formatScreenTime() -> String {
        let hours = todayScreenTime / 60
        let minutes = todayScreenTime % 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    func getGreeting() -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 0..<12:
            return "Good Morning"
        case 12..<17:
            return "Good Afternoon"
        case 17..<22:
            return "Good Evening"
        default:
            return "Good Night"
        }
    }
    
    func getMotivationalMessage() -> String {
        let percentage = getCompletionPercentage()
        
        switch percentage {
        case 0:
            return "Let's start building great habits today!"
        case 0..<0.5:
            return "Great start! Keep the momentum going!"
        case 0.5..<1.0:
            return "You're doing amazing! Almost there!"
        case 1.0:
            return "Perfect! All habits completed today! 🎉"
        default:
            return "Keep up the great work!"
        }
    }
}
