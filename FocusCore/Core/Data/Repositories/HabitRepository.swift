//
//  HabitRepository.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import Foundation
import CoreData

/// Repository for managing Habit entities
final class HabitRepository: HabitRepositoryProtocol {
    
    // MARK: - Properties
    
    private let context: NSManagedObjectContext
    private let creditEngine: CreditEngine
    
    // MARK: - Initialization
    
    init(context: NSManagedObjectContext? = nil,
         creditEngine: CreditEngine? = nil) {
        self.context = context ?? CoreDataStack.shared.viewContext
        self.creditEngine = creditEngine ?? CreditEngine.shared
    }
    
    // MARK: - Fetch Operations
    
    func fetchAll() -> [Habit] {
        let request: NSFetchRequest<Habit> = Habit.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Habit.createdAt, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            Logger.error("Failed to fetch all habits: \(error)", category: "Data")
            return []
        }
    }
    
    func fetchActive() -> [Habit] {
        let request: NSFetchRequest<Habit> = Habit.fetchRequest()
        request.predicate = NSPredicate(format: "isActive == %@", NSNumber(value: true))
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Habit.createdAt, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            Logger.error("Failed to fetch active habits: \(error)", category: "Data")
            return []
        }
    }
    
    func fetch(by id: UUID) -> Habit? {
        let request: NSFetchRequest<Habit> = Habit.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            Logger.error("Failed to fetch habit by id: \(error)", category: "Data")
            return nil
        }
    }
    
    // MARK: - Create/Update/Delete
    
    func create(
        name: String,
        frequency: String,
        creditValue: Int,
        iconName: String,
        colorHex: String,
        requiresPhoto: Bool
    ) -> Habit {
        let habit = Habit(context: context)
        habit.id = UUID()
        habit.name = name
        habit.frequency = frequency
        habit.creditValue = Int16(creditValue)
        habit.iconName = iconName
        habit.colorHex = colorHex
        habit.requiresPhotoProof = requiresPhoto
        habit.isActive = true
        habit.currentStreak = 0
        habit.longestStreak = 0
        habit.totalCompletions = 0
        habit.createdAt = Date()
        
        saveContext()
        Logger.info("Created habit: \(name)", category: "Data")
        
        return habit
    }
    
    func update(_ habit: Habit) {
        saveContext()
        Logger.info("Updated habit: \(habit.name ?? "unknown")", category: "Data")
    }
    
    func delete(_ habit: Habit) {
        let name = habit.name ?? "unknown"
        context.delete(habit)
        saveContext()
        Logger.info("Deleted habit: \(name)", category: "Data")
    }
    
    // MARK: - Habit Completion
    
    @discardableResult
    func completeHabit(
        _ habit: Habit,
        photoProof: Data?,
        creditsEarned: Int
    ) -> HabitLog {
        // Calculate credits with streak bonus using CreditEngine
        let calculatedCredits = creditEngine.calculateCredits(
            baseValue: Int(habit.creditValue),
            streak: Int(habit.currentStreak)
        )
        
        // Award credits (respects daily cap)
        let (success, actualCreditsAwarded) = creditEngine.awardCredits(
            amount: calculatedCredits,
            habitID: habit.id!,
            habitName: habit.name!
        )
        
        // Create completion log
        let log = HabitLog(context: context)
        log.id = UUID()
        log.completedAt = Date()
        log.creditsEarned = Int16(actualCreditsAwarded)
        log.photoProof = photoProof
        log.streakAtCompletion = habit.currentStreak
        log.habit = habit
        
        // Update habit stats
        habit.lastCompletedAt = Date()
        habit.totalCompletions += 1
        
        saveContext()
        
        if success {
            Logger.info("Completed habit: \(habit.name ?? "unknown"), earned \(actualCreditsAwarded) credits", category: "Data")
        } else {
            Logger.info("Completed habit: \(habit.name ?? "unknown"), but daily cap reached (0 credits)", category: "Data")
        }
        
        return log
    }
    
    func isCompletedToday(_ habit: Habit) -> Bool {
        guard let lastCompleted = habit.lastCompletedAt else {
            return false
        }
        return Calendar.current.isDateInToday(lastCompleted)
    }
    
    func fetchLogs(for habit: Habit, limit: Int = 30) -> [HabitLog] {
        let request: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        request.predicate = NSPredicate(format: "habit == %@", habit)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \HabitLog.completedAt, ascending: false)]
        request.fetchLimit = limit
        
        do {
            return try context.fetch(request)
        } catch {
            Logger.error("Failed to fetch habit logs: \(error)", category: "Data")
            return []
        }
    }
    
    // MARK: - Private Helpers
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            Logger.error("Failed to save context in HabitRepository: \(error)", category: "Data")
        }
    }
}
