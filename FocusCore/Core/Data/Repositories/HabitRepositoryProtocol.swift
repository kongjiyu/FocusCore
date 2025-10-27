//
//  HabitRepositoryProtocol.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import Foundation
import CoreData

/// Protocol defining habit data access operations
protocol HabitRepositoryProtocol {
    /// Fetches all habits from storage
    /// - Returns: Array of all habit entities
    func fetchAll() -> [Habit]
    
    /// Fetches only active habits
    /// - Returns: Array of active habits
    func fetchActive() -> [Habit]
    
    /// Fetches a specific habit by ID
    /// - Parameter id: The unique identifier
    /// - Returns: The habit if found, nil otherwise
    func fetch(by id: UUID) -> Habit?
    
    /// Creates a new habit
    /// - Parameters:
    ///   - name: Habit name
    ///   - frequency: How often (daily, weekly, custom)
    ///   - creditValue: Credits earned on completion
    ///   - iconName: SF Symbol name
    ///   - colorHex: Hex color string
    ///   - requiresPhoto: Whether photo proof is required
    /// - Returns: The created habit entity
    func create(
        name: String,
        frequency: String,
        creditValue: Int,
        iconName: String,
        colorHex: String,
        requiresPhoto: Bool
    ) -> Habit
    
    /// Updates an existing habit
    /// - Parameter habit: The habit to update
    func update(_ habit: Habit)
    
    /// Deletes a habit
    /// - Parameter habit: The habit to delete (will cascade delete logs)
    func delete(_ habit: Habit)
    
    /// Marks a habit as completed for today
    /// - Parameters:
    ///   - habit: The habit to complete
    ///   - photoProof: Optional photo data
    ///   - creditsEarned: Credits awarded
    /// - Returns: The created habit log
    @discardableResult
    func completeHabit(
        _ habit: Habit,
        photoProof: Data?,
        creditsEarned: Int
    ) -> HabitLog
    
    /// Checks if habit was completed today
    /// - Parameter habit: The habit to check
    /// - Returns: True if completed today
    func isCompletedToday(_ habit: Habit) -> Bool
    
    /// Fetches habit logs for a specific habit
    /// - Parameters:
    ///   - habit: The habit
    ///   - limit: Maximum number of logs to return
    /// - Returns: Array of habit logs, most recent first
    func fetchLogs(for habit: Habit, limit: Int) -> [HabitLog]
}
