//
//  HabitsViewModel.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import Foundation
import Combine

/// View model for the Habits view
@MainActor
final class HabitsViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var habits: [Habit] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showingCreateHabit = false
    @Published var selectedHabit: Habit?
    
    // MARK: - Dependencies
    
    private let habitManager: HabitManagerProtocol
    private let habitRepository: HabitRepositoryProtocol
    private let notificationManager: NotificationManagerProtocol
    
    // MARK: - Initialization
    
    init(
        habitManager: HabitManagerProtocol? = nil,
        habitRepository: HabitRepositoryProtocol? = nil,
        notificationManager: NotificationManagerProtocol? = nil
    ) {
        self.habitManager = habitManager ?? HabitManager.shared
        self.habitRepository = habitRepository ?? HabitRepository()
        self.notificationManager = notificationManager ?? NotificationManager.shared
        
        loadHabits()
    }
    
    // MARK: - Data Loading
    
    func loadHabits() {
        isLoading = true
        errorMessage = nil
        
        habits = habitRepository.fetchAll()
        
        isLoading = false
    }
    
    // MARK: - Habit Creation
    
    func createHabit(
        name: String,
        frequency: String,
        creditValue: Int,
        iconName: String?,
        colorHex: String?,
        requiresPhoto: Bool
    ) {
        do {
            _ = try habitManager.createHabit(
                name: name,
                frequency: frequency,
                creditValue: creditValue,
                iconName: iconName,
                colorHex: colorHex,
                requiresPhoto: requiresPhoto
            )
            
            loadHabits()
            showingCreateHabit = false
            
            Logger.info("Created habit: \(name)", category: "HabitsViewModel")
        } catch {
            errorMessage = error.localizedDescription
            Logger.error("Failed to create habit: \(error)", category: "HabitsViewModel")
        }
    }
    
    // MARK: - Habit Updates
    
    func updateHabit(_ habit: Habit) {
        do {
            try habitManager.updateHabit(habit)
            loadHabits()
            
            Logger.info("Updated habit: \(habit.name ?? "unknown")", category: "HabitsViewModel")
        } catch {
            errorMessage = error.localizedDescription
            Logger.error("Failed to update habit: \(error)", category: "HabitsViewModel")
        }
    }
    
    func deleteHabit(_ habit: Habit) {
        habitManager.deleteHabit(habit)
        loadHabits()
        
        // Cancel notifications
        notificationManager.cancelHabitReminder(for: habit)
        
        Logger.info("Deleted habit: \(habit.name ?? "unknown")", category: "HabitsViewModel")
    }
    
    // MARK: - Habit Completion
    
    func completeHabit(_ habit: Habit, photoData: Data? = nil) {
        do {
            let result = try habitManager.completeHabit(habit, photoData: photoData)
            loadHabits()
            
            // Show streak milestone if applicable
            if result.newStreak % 5 == 0 && result.newStreak > 0 {
                notificationManager.notifyStreakMilestone(for: habit, days: result.newStreak)
            }
            
            Logger.info("Completed habit: \(habit.name ?? "unknown"), earned \(result.creditsEarned) credits", category: "HabitsViewModel")
        } catch {
            errorMessage = error.localizedDescription
            Logger.error("Failed to complete habit: \(error)", category: "HabitsViewModel")
        }
    }
    
    // MARK: - Helper Methods
    
    func isCompletedToday(_ habit: Habit) -> Bool {
        return habitManager.isCompletedToday(habit)
    }
    
    func getStreak(for habit: Habit) -> Int {
        return habitManager.calculateStreak(for: habit)
    }
    
    func getTodaysHabits() -> [Habit] {
        let calendar = Calendar.current
        let today = calendar.component(.weekday, from: Date())
        
        return habits.filter { habit in
            guard let frequency = habit.frequency else { return false }
            
            switch frequency {
            case "daily":
                return true
            case "weekly":
                // Show weekly habits once per week
                return today == 1 // Sunday
            case "custom":
                // Custom frequency logic would go here
                return true
            default:
                return true
            }
        }
    }
    
    func getActiveHabits() -> [Habit] {
        return habits // All habits are active since isArchived doesn't exist
    }
    
    func getArchivedHabits() -> [Habit] {
        return [] // No archived habits since isArchived doesn't exist
    }
}
