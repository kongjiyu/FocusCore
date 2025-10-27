//
//  HabitManager.swift
//  FocusCore
//
//  Created on October 26, 2025
//

import Foundation
import CryptoKit
import CoreData

/// Service for managing habit lifecycle and validation
final class HabitManager: HabitManagerProtocol {
    
    // MARK: - Constants
    
    private enum Constants {
        static let minNameLength = 1
        static let maxNameLength = 50
        static let minCreditValue = 10
        static let maxCreditValue = 100
        static let validFrequencies = ["daily", "weekly", "custom"]
        static let encryptionKey = "HabitManagerEncryptionKey"
    }
    
    // MARK: - Properties
    
    static let shared = HabitManager()
    
    private let habitRepository: HabitRepositoryProtocol
    private let creditEngine: CreditEngineProtocol
    private let encryptionKey: SymmetricKey
    
    // MARK: - Initialization
    
    init(habitRepository: HabitRepositoryProtocol = HabitRepository(),
         creditEngine: CreditEngineProtocol = CreditEngine.shared) {
        self.habitRepository = habitRepository
        self.creditEngine = creditEngine
        
        // In production, this key should be stored in Keychain
        // For now, use a deterministic key for testing (exactly 32 bytes)
        var keyData = "FocusCoreEncryptionKey123456".data(using: .utf8)!
        // Pad or truncate to exactly 32 bytes
        if keyData.count < 32 {
            keyData.append(Data(repeating: 0, count: 32 - keyData.count))
        } else if keyData.count > 32 {
            keyData = keyData.prefix(32)
        }
        self.encryptionKey = SymmetricKey(data: keyData)
    }
    
    // MARK: - Habit Management
    
    func createHabit(
        name: String,
        frequency: String,
        creditValue: Int,
        iconName: String?,
        colorHex: String?,
        requiresPhoto: Bool
    ) throws -> Habit {
        // Validate inputs
        guard validateHabitName(name) else {
            if name.isEmpty {
                throw HabitValidationError.nameEmpty
            } else if name.count > Constants.maxNameLength {
                throw HabitValidationError.nameTooLong
            } else {
                throw HabitValidationError.nameInvalid
            }
        }
        
        guard validateCreditValue(creditValue) else {
            if creditValue < Constants.minCreditValue {
                throw HabitValidationError.creditValueTooLow
            } else {
                throw HabitValidationError.creditValueTooHigh
            }
        }
        
        guard Constants.validFrequencies.contains(frequency) else {
            throw HabitValidationError.invalidFrequency
        }
        
        // Create habit using repository
        let habit = habitRepository.create(
            name: name,
            frequency: frequency,
            creditValue: creditValue,
            iconName: iconName ?? "",
            colorHex: colorHex ?? "#007AFF",
            requiresPhoto: requiresPhoto
        )
        
        Logger.info("Created habit: \(name) with \(creditValue) credits", category: "HabitManager")
        return habit
    }
    
    func updateHabit(_ habit: Habit) throws {
        // Validate habit data
        guard let name = habit.name, validateHabitName(name) else {
            throw HabitValidationError.nameInvalid
        }
        
        guard validateCreditValue(Int(habit.creditValue)) else {
            throw HabitValidationError.creditValueTooLow
        }
        
        habitRepository.update(habit)
        Logger.info("Updated habit: \(name)", category: "HabitManager")
    }
    
    func deleteHabit(_ habit: Habit) {
        let name = habit.name ?? "unknown"
        habitRepository.delete(habit)
        Logger.info("Deleted habit: \(name)", category: "HabitManager")
    }
    
    // MARK: - Habit Completion
    
    func completeHabit(_ habit: Habit, photoData: Data?) throws -> HabitCompletionResult {
        // Check if photo is required but not provided
        if habit.requiresPhotoProof && photoData == nil {
            throw HabitValidationError.photoRequired
        }
        
        // Check if already completed today
        if isCompletedToday(habit) {
            return HabitCompletionResult(
                success: false,
                creditsEarned: 0,
                newStreak: Int(habit.currentStreak),
                message: "Already completed today"
            )
        }
        
        // Encrypt photo if provided
        var encryptedPhoto: Data?
        if let photoData = photoData {
            encryptedPhoto = try encryptPhoto(photoData)
        }
        
        // Update streak before completion
        updateStreak(for: habit)
        
        // Calculate credits with current streak
        let calculatedCredits = creditEngine.calculateCredits(
            baseValue: Int(habit.creditValue),
            streak: Int(habit.currentStreak)
        )
        
        // Complete habit (this also awards credits)
        _ = habitRepository.completeHabit(
            habit,
            photoProof: encryptedPhoto,
            creditsEarned: calculatedCredits
        )
        
        // Get actual credits awarded (may be capped)
        let transactions = creditEngine.fetchRecentTransactions(limit: 1)
        let actualCreditsEarned = transactions.first?.amount ?? 0
        
        let message: String
        if actualCreditsEarned < calculatedCredits {
            message = "Completed! Earned \(actualCreditsEarned) credits (daily cap reached)"
        } else {
            message = "Completed! Earned \(actualCreditsEarned) credits"
        }
        
        Logger.info("Completed habit: \(habit.name ?? "unknown"), streak: \(habit.currentStreak)", category: "HabitManager")
        
        return HabitCompletionResult(
            success: true,
            creditsEarned: Int(actualCreditsEarned),
            newStreak: Int(habit.currentStreak),
            message: message
        )
    }
    
    func isCompletedToday(_ habit: Habit) -> Bool {
        return habitRepository.isCompletedToday(habit)
    }
    
    // MARK: - Streak Management
    
    func calculateStreak(for habit: Habit) -> Int {
        let logs = habitRepository.fetchLogs(for: habit, limit: 365)
        
        guard !logs.isEmpty else {
            return 0
        }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var currentStreak = 0
        var checkDate = today
        
        // Check backwards from today
        for _ in 0..<365 {
            let logsOnDate = logs.filter { log in
                guard let completedAt = log.completedAt else { return false }
                return calendar.isDate(completedAt, inSameDayAs: checkDate)
            }
            
            if logsOnDate.isEmpty {
                // No completion on this date
                if currentStreak == 0 && calendar.isDate(checkDate, inSameDayAs: today) {
                    // Today not completed yet, check yesterday
                    checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
                    continue
                } else {
                    // Streak broken
                    break
                }
            } else {
                // Completed on this date
                currentStreak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            }
        }
        
        return currentStreak
    }
    
    func shouldResetStreak(for habit: Habit) -> Bool {
        guard let lastCompleted = habit.lastCompletedAt else {
            // Never completed, no streak to reset
            return false
        }
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let lastCompletedDay = calendar.startOfDay(for: lastCompleted)
        
        // Calculate days since last completion
        let daysSince = calendar.dateComponents([.day], from: lastCompletedDay, to: today).day ?? 0
        
        // For daily habits: reset if more than 1 day has passed
        // (allows completing today if yesterday was completed)
        if habit.frequency == "daily" {
            return daysSince > 1
        }
        
        // For weekly habits: reset if more than 7 days
        if habit.frequency == "weekly" {
            return daysSince > 7
        }
        
        // For custom habits: reset if more than 1 day (conservative)
        return daysSince > 1
    }
    
    func updateStreak(for habit: Habit) {
        // Check if streak should be reset
        if shouldResetStreak(for: habit) {
            habit.currentStreak = 0
            Logger.info("Reset streak for habit: \(habit.name ?? "unknown")", category: "HabitManager")
        }
        
        // Increment streak for this completion
        habit.currentStreak += 1
        
        // Update longest streak if current exceeds it
        if habit.currentStreak > habit.longestStreak {
            habit.longestStreak = habit.currentStreak
        }
        
        habitRepository.update(habit)
    }
    
    // MARK: - Photo Encryption
    
    func encryptPhoto(_ photoData: Data) throws -> Data {
        do {
            // Use AES-GCM for encryption with instance key
            let sealedBox = try AES.GCM.seal(photoData, using: encryptionKey)
            
            guard let encryptedData = sealedBox.combined else {
                throw HabitValidationError.encryptionFailed
            }
            
            return encryptedData
        } catch {
            Logger.error("Photo encryption failed: \(error)", category: "HabitManager")
            throw HabitValidationError.encryptionFailed
        }
    }
    
    func decryptPhoto(_ encryptedData: Data) throws -> Data {
        do {
            // Use AES-GCM for decryption with instance key
            let sealedBox = try AES.GCM.SealedBox(combined: encryptedData)
            let decryptedData = try AES.GCM.open(sealedBox, using: encryptionKey)
            
            return decryptedData
        } catch {
            Logger.error("Photo decryption failed: \(error)", category: "HabitManager")
            throw HabitValidationError.decryptionFailed
        }
    }
    
    // MARK: - Validation
    
    func validateHabitName(_ name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmed.isEmpty else {
            return false
        }
        
        guard trimmed.count <= Constants.maxNameLength else {
            return false
        }
        
        // Check for invalid characters (allow letters, numbers, spaces, and common punctuation)
        let allowedCharacters = CharacterSet.alphanumerics
            .union(.whitespaces)
            .union(CharacterSet(charactersIn: ".,!?'-"))
        
        return trimmed.unicodeScalars.allSatisfy { allowedCharacters.contains($0) }
    }
    
    func validateCreditValue(_ value: Int) -> Bool {
        return value >= Constants.minCreditValue && value <= Constants.maxCreditValue
    }
}
