//
//  AnalyticsViewModel.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import Foundation
import Combine

/// View model for the Analytics view
@MainActor
final class AnalyticsViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var totalCredits = 0
    @Published var todayScreenTime = 0
    @Published var weekScreenTime = 0
    @Published var mostUsedApps: [AppUsageInfo] = []
    @Published var recentTransactions: [CreditTransaction] = []
    @Published var habitCompletionRate: Double = 0
    @Published var selectedTimeRange: TimeRange = .week
    
    // MARK: - Types
    
    enum TimeRange: String, CaseIterable {
        case today = "Today"
        case week = "Week"
        case month = "Month"
        case all = "All Time"
    }
    
    // MARK: - Dependencies
    
    private let creditEngine: CreditEngineProtocol
    private let appMonitor: AppMonitorProtocol
    private let habitRepository: HabitRepositoryProtocol
    
    // MARK: - Initialization
    
    init(
        creditEngine: CreditEngineProtocol? = nil,
        appMonitor: AppMonitorProtocol? = nil,
        habitRepository: HabitRepositoryProtocol? = nil
    ) {
        self.creditEngine = creditEngine ?? CreditEngine.shared
        self.appMonitor = appMonitor ?? AppMonitor.shared
        self.habitRepository = habitRepository ?? HabitRepository()
    }
    
    // MARK: - Data Loading
    
    func loadAnalytics() {
        loadCreditStats()
        loadScreenTimeStats()
        loadHabitStats()
    }
    
    private func loadCreditStats() {
        totalCredits = creditEngine.currentBalance
        recentTransactions = creditEngine.fetchRecentTransactions(limit: 10)
    }
    
    private func loadScreenTimeStats() {
        todayScreenTime = appMonitor.getTodayScreenTime()
        
        let calendar = Calendar.current
        let today = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today)!
        
        weekScreenTime = appMonitor.getScreenTime(from: weekAgo, to: today)
        
        // Load most used apps
        switch selectedTimeRange {
        case .today:
            mostUsedApps = appMonitor.getMostUsedApps(limit: 5)
        case .week:
            mostUsedApps = appMonitor.getMostUsedApps(from: weekAgo, to: today, limit: 5)
        case .month:
            let monthAgo = calendar.date(byAdding: .month, value: -1, to: today)!
            mostUsedApps = appMonitor.getMostUsedApps(from: monthAgo, to: today, limit: 5)
        case .all:
            let yearAgo = calendar.date(byAdding: .year, value: -1, to: today)!
            mostUsedApps = appMonitor.getMostUsedApps(from: yearAgo, to: today, limit: 5)
        }
    }
    
    private func loadHabitStats() {
        let habits = habitRepository.fetchAll()
        guard !habits.isEmpty else {
            habitCompletionRate = 0
            return
        }
        
        let calendar = Calendar.current
        
        var completedCount = 0
        var totalCount = 0
        
        for habit in habits {
            let logs = habitRepository.fetchLogs(for: habit, limit: 1)
            // Check if the most recent log is from today
            if let latestLog = logs.first,
               calendar.isDateInToday(latestLog.completedAt ?? Date.distantPast) {
                completedCount += 1
            }
            totalCount += 1
        }
        
        habitCompletionRate = totalCount > 0 ? Double(completedCount) / Double(totalCount) : 0
    }
    
    // MARK: - Time Range Selection
    
    func selectTimeRange(_ range: TimeRange) {
        selectedTimeRange = range
        loadScreenTimeStats()
    }
    
    // MARK: - Helper Methods
    
    func formatScreenTime(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        
        if hours > 0 {
            return "\(hours)h \(mins)m"
        } else {
            return "\(mins)m"
        }
    }
    
    func getCompletionPercentage() -> String {
        return String(format: "%.0f%%", habitCompletionRate * 100)
    }
    
    func getActiveHabitsCount() -> Int {
        return habitRepository.fetchAll().count
    }
    
    func getScreenTimeData() -> [(String, Int)] {
        let calendar = Calendar.current
        var data: [(String, Int)] = []
        
        switch selectedTimeRange {
        case .today:
            // Hourly data for today
            for hour in 0..<24 {
                let hourStart = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: Date())!
                let hourEnd = calendar.date(byAdding: .hour, value: 1, to: hourStart)!
                let minutes = appMonitor.getScreenTime(from: hourStart, to: hourEnd)
                data.append(("\(hour):00", minutes))
            }
            
        case .week:
            // Daily data for past 7 days
            for day in 0..<7 {
                let date = calendar.date(byAdding: .day, value: -day, to: Date())!
                let dayStart = calendar.startOfDay(for: date)
                let minutes = appMonitor.getScreenTime(for: dayStart)
                let formatter = DateFormatter()
                formatter.dateFormat = "EEE"
                data.append((formatter.string(from: date), minutes))
            }
            
        case .month:
            // Weekly data for past 4 weeks
            for week in 0..<4 {
                let weekStart = calendar.date(byAdding: .weekOfYear, value: -week, to: Date())!
                let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart)!
                let minutes = appMonitor.getScreenTime(from: weekStart, to: weekEnd)
                data.append(("Week \(4-week)", minutes))
            }
            
        case .all:
            // Monthly data for past year
            for month in 0..<12 {
                let monthStart = calendar.date(byAdding: .month, value: -month, to: Date())!
                let monthEnd = calendar.date(byAdding: .month, value: 1, to: monthStart)!
                let minutes = appMonitor.getScreenTime(from: monthStart, to: monthEnd)
                let formatter = DateFormatter()
                formatter.dateFormat = "MMM"
                data.append((formatter.string(from: monthStart), minutes))
            }
        }
        
        return data.reversed()
    }
    
    // MARK: - Chart Data Methods
    
    func getCreditTrendData() -> [ChartDataPoint] {
        let calendar = Calendar.current
        var data: [ChartDataPoint] = []
        
        switch selectedTimeRange {
        case .today:
            // Hourly credits for today (not typical, return empty)
            return []
            
        case .week:
            // Daily credits for past 7 days
            for day in (0..<7).reversed() {
                let date = calendar.date(byAdding: .day, value: -day, to: Date())!
                let dayStart = calendar.startOfDay(for: date)
                let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart)!
                
                // Get transactions for this day
                let transactions = creditEngine.fetchRecentTransactions(limit: 100)
                    .filter { transaction in
                        guard let timestamp = transaction.timestamp else { return false }
                        return timestamp >= dayStart && timestamp < dayEnd
                    }
                
                let credits = transactions
                    .filter { $0.type == "earn" }
                    .reduce(0) { $0 + Int($1.amount) }
                
                let formatter = DateFormatter()
                formatter.dateFormat = "EEE"
                data.append(ChartDataPoint(
                    label: formatter.string(from: date),
                    value: Double(credits),
                    date: date
                ))
            }
            
        case .month:
            // Weekly credits for past 4 weeks
            for week in (0..<4).reversed() {
                let weekStart = calendar.date(byAdding: .weekOfYear, value: -week, to: Date())!
                let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart)!
                
                let transactions = creditEngine.fetchRecentTransactions(limit: 100)
                    .filter { transaction in
                        guard let timestamp = transaction.timestamp else { return false }
                        return timestamp >= weekStart && timestamp < weekEnd
                    }
                
                let credits = transactions
                    .filter { $0.type == "earn" }
                    .reduce(0) { $0 + Int($1.amount) }
                
                data.append(ChartDataPoint(
                    label: "Week \(4-week)",
                    value: Double(credits),
                    date: weekStart
                ))
            }
            
        case .all:
            // Monthly credits for past 6 months
            for month in (0..<6).reversed() {
                let monthStart = calendar.date(byAdding: .month, value: -month, to: Date())!
                let monthEnd = calendar.date(byAdding: .month, value: 1, to: monthStart)!
                
                let transactions = creditEngine.fetchRecentTransactions(limit: 200)
                    .filter { transaction in
                        guard let timestamp = transaction.timestamp else { return false }
                        return timestamp >= monthStart && timestamp < monthEnd
                    }
                
                let credits = transactions
                    .filter { $0.type == "earn" }
                    .reduce(0) { $0 + Int($1.amount) }
                
                let formatter = DateFormatter()
                formatter.dateFormat = "MMM"
                data.append(ChartDataPoint(
                    label: formatter.string(from: monthStart),
                    value: Double(credits),
                    date: monthStart
                ))
            }
        }
        
        return data
    }
    
    func getHabitCompletionData() -> [ChartDataPoint] {
        let habits = habitRepository.fetchAll()
        var data: [ChartDataPoint] = []
        
        for habit in habits.prefix(10) {  // Top 10 habits
            let logs = habitRepository.fetchLogs(for: habit, limit: 100)
            data.append(ChartDataPoint(
                label: habit.name ?? "Unknown",
                value: Double(logs.count)
            ))
        }
        
        return data.sorted { $0.value > $1.value }
    }
    
    func getScreenTimeBreakdownData() -> [ChartDataPoint] {
        return mostUsedApps.map { app in
            ChartDataPoint(
                label: app.appName,
                value: Double(app.totalMinutes)
            )
        }
    }
    
    func getWeeklyScreenTimeData() -> [ChartDataPoint] {
        let calendar = Calendar.current
        var data: [ChartDataPoint] = []
        
        for day in (0..<7).reversed() {
            let date = calendar.date(byAdding: .day, value: -day, to: Date())!
            let dayStart = calendar.startOfDay(for: date)
            let minutes = appMonitor.getScreenTime(for: dayStart)
            
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"
            data.append(ChartDataPoint(
                label: formatter.string(from: date),
                value: Double(minutes),
                date: date
            ))
        }
        
        return data
    }
}
