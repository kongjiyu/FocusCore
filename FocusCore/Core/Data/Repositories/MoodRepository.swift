//
//  MoodRepository.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import Foundation
import CoreData

/// Repository for managing MoodEntry entities
final class MoodRepository: MoodRepositoryProtocol {
    
    // MARK: - Properties
    
    private let context: NSManagedObjectContext
    
    // MARK: - Initialization
    
    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }
    
    // MARK: - Fetch Operations
    
    func fetchAll() -> [MoodEntry] {
        let request: NSFetchRequest<MoodEntry> = MoodEntry.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \MoodEntry.date, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            Logger.error("Failed to fetch all mood entries: \(error)", category: "Data")
            return []
        }
    }
    
    func fetchEntry(for date: Date) -> MoodEntry? {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let request: NSFetchRequest<MoodEntry> = MoodEntry.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            Logger.error("Failed to fetch mood entry for date: \(error)", category: "Data")
            return nil
        }
    }
    
    func fetchEntries(from startDate: Date, to endDate: Date) -> [MoodEntry] {
        let request: NSFetchRequest<MoodEntry> = MoodEntry.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@ AND date <= %@", startDate as NSDate, endDate as NSDate)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \MoodEntry.date, ascending: true)]
        
        do {
            return try context.fetch(request)
        } catch {
            Logger.error("Failed to fetch mood entries in range: \(error)", category: "Data")
            return []
        }
    }
    
    // MARK: - Create/Update/Delete
    
    func createEntry(
        date: Date,
        rating: Int,
        screenTime: Int?,
        energyLevel: Int?,
        notes: String?
    ) -> MoodEntry {
        let entry = MoodEntry(context: context)
        entry.id = UUID()
        entry.date = date
        entry.moodRating = Int16(rating)
        entry.screenTimeMinutes = screenTime.map { Int32($0) } ?? 0
        entry.energyLevel = energyLevel.map { Int16($0) } ?? 0
        entry.notes = notes
        
        saveContext()
        Logger.info("Created mood entry for \(date.formatted())", category: "Data")
        
        return entry
    }
    
    func update(_ entry: MoodEntry) {
        saveContext()
        Logger.info("Updated mood entry for \(entry.date?.formatted() ?? "unknown")", category: "Data")
    }
    
    func delete(_ entry: MoodEntry) {
        let date = entry.date?.formatted() ?? "unknown"
        context.delete(entry)
        saveContext()
        Logger.info("Deleted mood entry for \(date)", category: "Data")
    }
    
    // MARK: - Analytics
    
    func averageMood(from startDate: Date, to endDate: Date) -> Double? {
        let entries = fetchEntries(from: startDate, to: endDate)
        guard !entries.isEmpty else { return nil }
        
        let sum = entries.reduce(0) { $0 + Int($1.moodRating) }
        return Double(sum) / Double(entries.count)
    }
    
    // MARK: - Private Helpers
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            Logger.error("Failed to save context in MoodRepository: \(error)", category: "Data")
        }
    }
}
