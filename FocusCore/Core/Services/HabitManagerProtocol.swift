//
//  HabitManagerProtocol.swift
//  FocusCore
//
//  Created on October 26, 2025
//

import Foundation

/// Protocol for habit lifecycle management and validation
protocol HabitManagerProtocol {
    // MARK: - Habit Management
    
    /// Create a new habit with validation
    /// - Parameters:
    ///   - name: Habit name (required, 1-50 characters)
    ///   - frequency: Completion frequency ("daily", "weekly", "custom")
    ///   - creditValue: Base credit value (10-100)
    ///   - iconName: Optional icon identifier
    ///   - colorHex: Optional color hex code
    ///   - requiresPhoto: Whether photo proof is required
    /// - Returns: Created Habit or throws validation error
    func createHabit(
        name: String,
        frequency: String,
        creditValue: Int,
        iconName: String?,
        colorHex: String?,
        requiresPhoto: Bool
    ) throws -> Habit
    
    /// Update an existing habit
    /// - Parameter habit: Habit to update
    /// - Throws: Validation error if invalid
    func updateHabit(_ habit: Habit) throws
    
    /// Delete a habit and all associated logs
    /// - Parameter habit: Habit to delete
    func deleteHabit(_ habit: Habit)
    
    // MARK: - Habit Completion
    
    /// Complete a habit with optional photo proof
    /// - Parameters:
    ///   - habit: Habit to complete
    ///   - photoData: Optional encrypted photo proof
    /// - Returns: Completion result with credits earned
    /// - Throws: Error if completion fails
    func completeHabit(_ habit: Habit, photoData: Data?) throws -> HabitCompletionResult
    
    /// Check if habit was completed today
    /// - Parameter habit: Habit to check
    /// - Returns: True if completed today
    func isCompletedToday(_ habit: Habit) -> Bool
    
    // MARK: - Streak Management
    
    /// Calculate current streak for a habit
    /// - Parameter habit: Habit to calculate streak for
    /// - Returns: Current streak count
    func calculateStreak(for habit: Habit) -> Int
    
    /// Check if streak should be reset due to missed days
    /// - Parameter habit: Habit to check
    /// - Returns: True if streak should be reset
    func shouldResetStreak(for habit: Habit) -> Bool
    
    /// Update streak based on completion history
    /// - Parameter habit: Habit to update streak for
    func updateStreak(for habit: Habit)
    
    // MARK: - Photo Encryption
    
    /// Encrypt photo proof data
    /// - Parameter photoData: Raw photo data
    /// - Returns: Encrypted photo data
    /// - Throws: Encryption error
    func encryptPhoto(_ photoData: Data) throws -> Data
    
    /// Decrypt photo proof data
    /// - Parameter encryptedData: Encrypted photo data
    /// - Returns: Decrypted photo data
    /// - Throws: Decryption error
    func decryptPhoto(_ encryptedData: Data) throws -> Data
    
    // MARK: - Validation
    
    /// Validate habit name
    /// - Parameter name: Habit name to validate
    /// - Returns: True if valid
    func validateHabitName(_ name: String) -> Bool
    
    /// Validate credit value
    /// - Parameter value: Credit value to validate
    /// - Returns: True if valid (10-100)
    func validateCreditValue(_ value: Int) -> Bool
}

/// Result of habit completion
struct HabitCompletionResult {
    let success: Bool
    let creditsEarned: Int
    let newStreak: Int
    let message: String
}

/// Habit validation errors
enum HabitValidationError: Error, LocalizedError {
    case nameEmpty
    case nameTooLong
    case nameInvalid
    case creditValueTooLow
    case creditValueTooHigh
    case invalidFrequency
    case photoRequired
    case encryptionFailed
    case decryptionFailed
    
    var errorDescription: String? {
        switch self {
        case .nameEmpty:
            return "Habit name cannot be empty"
        case .nameTooLong:
            return "Habit name must be 50 characters or less"
        case .nameInvalid:
            return "Habit name contains invalid characters"
        case .creditValueTooLow:
            return "Credit value must be at least 10"
        case .creditValueTooHigh:
            return "Credit value cannot exceed 100"
        case .invalidFrequency:
            return "Invalid frequency. Must be 'daily', 'weekly', or 'custom'"
        case .photoRequired:
            return "Photo proof is required for this habit"
        case .encryptionFailed:
            return "Failed to encrypt photo proof"
        case .decryptionFailed:
            return "Failed to decrypt photo proof"
        }
    }
}
