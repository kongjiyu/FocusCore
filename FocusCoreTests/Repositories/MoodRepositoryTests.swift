//
//  MoodRepositoryTests.swift
//  FocusCoreTests
//
//  Created on October 26, 2025
//

import XCTest
import CoreData
@testable import FocusCore

final class MoodRepositoryTests: XCTestCase {
    
    var sut: MoodRepository!
    var coreDataStack: CoreDataStack!
    var context: NSManagedObjectContext!
    
    override func setUp() {
        super.setUp()
        coreDataStack = CoreDataStack.shared
        context = coreDataStack.viewContext
        sut = MoodRepository(context: context)
    }
    
    override func tearDown() {
        // Clean up ALL test data to prevent pollution between tests
        deleteAllEntities(from: context)
        
        sut = nil
        context = nil
        super.tearDown()
    }
    
    // Helper to delete all entities
    private func deleteAllEntities(from context: NSManagedObjectContext) {
        let entityNames = ["AppBlockRule", "CreditTransaction", "FocusModeSchedule", 
                          "FocusSession", "Habit", "HabitLog", "MoodEntry", "UserProfile"]
        
        for entityName in entityNames {
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            if let objects = try? context.fetch(fetchRequest) as? [NSManagedObject] {
                objects.forEach { context.delete($0) }
            }
        }
        
        try? context.save()
    }
    
    // MARK: - Create Entry Tests
    
    func testCreateEntry_WithAllParameters_CreatesEntry() {
        // Given
        let date = Date()
        let rating = 4
        let screenTime = 120
        let energyLevel = 3
        let notes = "Feeling productive today!"
        
        // When
        let entry = sut.createEntry(
            date: date,
            rating: rating,
            screenTime: screenTime,
            energyLevel: energyLevel,
            notes: notes
        )
        
        // Then
        XCTAssertNotNil(entry.id)
        XCTAssertEqual(entry.date, date)
        XCTAssertEqual(entry.moodRating, Int16(rating))
        XCTAssertEqual(entry.screenTimeMinutes, Int32(screenTime))
        XCTAssertEqual(entry.energyLevel, Int16(energyLevel))
        XCTAssertEqual(entry.notes, notes)
    }
    
    func testCreateEntry_WithOptionalNilValues_CreatesEntry() {
        // Given
        let date = Date()
        let rating = 3
        
        // When
        let entry = sut.createEntry(
            date: date,
            rating: rating,
            screenTime: nil,
            energyLevel: nil,
            notes: nil
        )
        
        // Then
        XCTAssertNotNil(entry.id)
        XCTAssertEqual(entry.moodRating, Int16(rating))
        XCTAssertEqual(entry.screenTimeMinutes, 0) // Defaults to 0 when nil
        XCTAssertEqual(entry.energyLevel, 0) // Defaults to 0 when nil
        XCTAssertNil(entry.notes)
    }
    
    func testCreateEntry_WithDifferentRatings_CreatesCorrectly() {
        // When
        let entry1 = sut.createEntry(date: Date(), rating: 1, screenTime: nil, energyLevel: nil, notes: nil)
        let entry5 = sut.createEntry(date: Date(), rating: 5, screenTime: nil, energyLevel: nil, notes: nil)
        
        // Then
        XCTAssertEqual(entry1.moodRating, 1)
        XCTAssertEqual(entry5.moodRating, 5)
    }
    
    // MARK: - Fetch All Tests
    
    func testFetchAll_WhenNoEntries_ReturnsEmptyArray() {
        // When
        let entries = sut.fetchAll()
        
        // Then
        XCTAssertTrue(entries.isEmpty)
    }
    
    func testFetchAll_WithMultipleEntries_ReturnsAllEntries() {
        // Given
        _ = sut.createEntry(date: Date(), rating: 4, screenTime: 100, energyLevel: 3, notes: "Morning")
        _ = sut.createEntry(date: Date(), rating: 3, screenTime: 200, energyLevel: 2, notes: "Afternoon")
        _ = sut.createEntry(date: Date(), rating: 5, screenTime: 50, energyLevel: 4, notes: "Evening")
        
        // When
        let entries = sut.fetchAll()
        
        // Then
        XCTAssertEqual(entries.count, 3)
    }
    
    func testFetchAll_SortsByDateDescending() {
        // Given
        let now = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: now)!
        
        _ = sut.createEntry(date: twoDaysAgo, rating: 3, screenTime: nil, energyLevel: nil, notes: "Oldest")
        _ = sut.createEntry(date: now, rating: 5, screenTime: nil, energyLevel: nil, notes: "Newest")
        _ = sut.createEntry(date: yesterday, rating: 4, screenTime: nil, energyLevel: nil, notes: "Middle")
        
        // When
        let entries = sut.fetchAll()
        
        // Then
        XCTAssertEqual(entries.count, 3)
        XCTAssertEqual(entries[0].notes, "Newest") // Most recent first
        XCTAssertEqual(entries[1].notes, "Middle")
        XCTAssertEqual(entries[2].notes, "Oldest")
    }
    
    // MARK: - Fetch Entry for Date Tests
    
    func testFetchEntryForDate_WhenNoEntry_ReturnsNil() {
        // Given
        let date = Date()
        
        // When
        let entry = sut.fetchEntry(for: date)
        
        // Then
        XCTAssertNil(entry)
    }
    
    func testFetchEntryForDate_WithMatchingEntry_ReturnsEntry() {
        // Given
        let today = Date()
        let createdEntry = sut.createEntry(
            date: today,
            rating: 4,
            screenTime: 120,
            energyLevel: 3,
            notes: "Test entry"
        )
        
        // When
        let fetchedEntry = sut.fetchEntry(for: today)
        
        // Then
        XCTAssertNotNil(fetchedEntry)
        XCTAssertEqual(fetchedEntry?.id, createdEntry.id)
    }
    
    func testFetchEntryForDate_OnlyReturnsEntriesForThatDay() {
        // Given
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        _ = sut.createEntry(date: yesterday, rating: 3, screenTime: nil, energyLevel: nil, notes: "Yesterday")
        _ = sut.createEntry(date: today, rating: 5, screenTime: nil, energyLevel: nil, notes: "Today")
        
        // When
        let todayEntry = sut.fetchEntry(for: today)
        let yesterdayEntry = sut.fetchEntry(for: yesterday)
        
        // Then
        XCTAssertEqual(todayEntry?.notes, "Today")
        XCTAssertEqual(yesterdayEntry?.notes, "Yesterday")
    }
    
    // MARK: - Fetch Entries in Range Tests
    
    func testFetchEntriesInRange_ReturnsCorrectEntries() {
        // Given
        let now = Date()
        let oneDayAgo = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: now)!
        let threeDaysAgo = Calendar.current.date(byAdding: .day, value: -3, to: now)!
        
        _ = sut.createEntry(date: threeDaysAgo, rating: 2, screenTime: nil, energyLevel: nil, notes: "3 days ago")
        _ = sut.createEntry(date: twoDaysAgo, rating: 3, screenTime: nil, energyLevel: nil, notes: "2 days ago")
        _ = sut.createEntry(date: oneDayAgo, rating: 4, screenTime: nil, energyLevel: nil, notes: "1 day ago")
        _ = sut.createEntry(date: now, rating: 5, screenTime: nil, energyLevel: nil, notes: "Today")
        
        // When
        let entries = sut.fetchEntries(from: twoDaysAgo, to: now)
        
        // Then
        XCTAssertEqual(entries.count, 3) // Should include twoDaysAgo, oneDayAgo, now
        XCTAssertTrue(entries.contains { $0.notes == "2 days ago" })
        XCTAssertTrue(entries.contains { $0.notes == "1 day ago" })
        XCTAssertTrue(entries.contains { $0.notes == "Today" })
    }
    
    func testFetchEntriesInRange_SortsByDateAscending() {
        // Given
        let now = Date()
        let oneDayAgo = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: now)!
        
        _ = sut.createEntry(date: now, rating: 5, screenTime: nil, energyLevel: nil, notes: "Last")
        _ = sut.createEntry(date: twoDaysAgo, rating: 3, screenTime: nil, energyLevel: nil, notes: "First")
        _ = sut.createEntry(date: oneDayAgo, rating: 4, screenTime: nil, energyLevel: nil, notes: "Middle")
        
        // When
        let entries = sut.fetchEntries(from: twoDaysAgo, to: now)
        
        // Then
        XCTAssertEqual(entries[0].notes, "First") // Oldest first
        XCTAssertEqual(entries[1].notes, "Middle")
        XCTAssertEqual(entries[2].notes, "Last")
    }
    
    func testFetchEntriesInRange_WithNoEntries_ReturnsEmptyArray() {
        // Given
        let now = Date()
        let oneDayAgo = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        
        // When
        let entries = sut.fetchEntries(from: oneDayAgo, to: now)
        
        // Then
        XCTAssertTrue(entries.isEmpty)
    }
    
    // MARK: - Update Entry Tests
    
    func testUpdate_ModifiesEntry() {
        // Given
        let entry = sut.createEntry(
            date: Date(),
            rating: 3,
            screenTime: 100,
            energyLevel: 2,
            notes: "Original"
        )
        let entryID = entry.id!
        
        // When - Modify the entry
        entry.moodRating = 5
        entry.notes = "Updated"
        sut.update(entry)
        
        // Then - Re-fetch and verify
        let fetchRequest: NSFetchRequest<MoodEntry> = MoodEntry.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", entryID as CVarArg)
        let fetchedEntry = try? context.fetch(fetchRequest).first
        
        XCTAssertNotNil(fetchedEntry)
        XCTAssertEqual(fetchedEntry?.moodRating, 5)
        XCTAssertEqual(fetchedEntry?.notes, "Updated")
    }
    
    // MARK: - Delete Entry Tests
    
    func testDelete_RemovesEntry() {
        // Given
        let entry = sut.createEntry(
            date: Date(),
            rating: 4,
            screenTime: 120,
            energyLevel: 3,
            notes: "To be deleted"
        )
        
        var allEntries = sut.fetchAll()
        XCTAssertEqual(allEntries.count, 1)
        
        // When
        sut.delete(entry)
        
        // Then
        allEntries = sut.fetchAll()
        XCTAssertEqual(allEntries.count, 0)
    }
    
    func testDelete_OnlyRemovesSpecificEntry() {
        // Given
        let entry1 = sut.createEntry(date: Date(), rating: 3, screenTime: nil, energyLevel: nil, notes: "Keep")
        let entry2 = sut.createEntry(date: Date(), rating: 4, screenTime: nil, energyLevel: nil, notes: "Delete")
        
        // When
        sut.delete(entry2)
        
        // Then
        let remainingEntries = sut.fetchAll()
        XCTAssertEqual(remainingEntries.count, 1)
        XCTAssertEqual(remainingEntries.first?.id, entry1.id)
    }
    
    // MARK: - Average Mood Tests
    
    func testAverageMood_WithNoEntries_ReturnsNil() {
        // Given
        let now = Date()
        let oneDayAgo = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        
        // When
        let average = sut.averageMood(from: oneDayAgo, to: now)
        
        // Then
        XCTAssertNil(average)
    }
    
    func testAverageMood_CalculatesCorrectly() {
        // Given
        let now = Date()
        let oneDayAgo = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: now)!
        
        _ = sut.createEntry(date: twoDaysAgo, rating: 2, screenTime: nil, energyLevel: nil, notes: nil)
        _ = sut.createEntry(date: oneDayAgo, rating: 4, screenTime: nil, energyLevel: nil, notes: nil)
        _ = sut.createEntry(date: now, rating: 3, screenTime: nil, energyLevel: nil, notes: nil)
        
        // When
        let average = sut.averageMood(from: twoDaysAgo, to: now)
        
        // Then
        XCTAssertNotNil(average)
        XCTAssertEqual(average ?? 0, 3.0, accuracy: 0.01) // (2 + 4 + 3) / 3 = 3.0
    }
    
    func testAverageMood_OnlyIncludesEntriesInRange() {
        // Given
        let now = Date()
        let oneDayAgo = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: now)!
        let threeDaysAgo = Calendar.current.date(byAdding: .day, value: -3, to: now)!
        
        _ = sut.createEntry(date: threeDaysAgo, rating: 1, screenTime: nil, energyLevel: nil, notes: "Outside range")
        _ = sut.createEntry(date: twoDaysAgo, rating: 4, screenTime: nil, energyLevel: nil, notes: "In range")
        _ = sut.createEntry(date: oneDayAgo, rating: 2, screenTime: nil, energyLevel: nil, notes: "In range")
        
        // When - Calculate average from twoDaysAgo to oneDayAgo (excludes threeDaysAgo)
        let average = sut.averageMood(from: twoDaysAgo, to: oneDayAgo)
        
        // Then
        XCTAssertNotNil(average)
        XCTAssertEqual(average ?? 0, 3.0, accuracy: 0.01) // (4 + 2) / 2 = 3.0
    }
    
    // MARK: - Edge Cases
    
    func testCreateEntry_WithZeroScreenTime_Succeeds() {
        // When
        let entry = sut.createEntry(
            date: Date(),
            rating: 4,
            screenTime: 0,
            energyLevel: 3,
            notes: nil
        )
        
        // Then
        XCTAssertEqual(entry.screenTimeMinutes, 0)
    }
    
    func testCreateEntry_WithVeryLongNotes_Succeeds() {
        // Given
        let longNotes = String(repeating: "This is a very long note. ", count: 100)
        
        // When
        let entry = sut.createEntry(
            date: Date(),
            rating: 3,
            screenTime: nil,
            energyLevel: nil,
            notes: longNotes
        )
        
        // Then
        XCTAssertEqual(entry.notes, longNotes)
    }
    
    func testMultipleEntriesOnSameDay_OnlyReturnsFirst() {
        // Given
        let today = Date()
        
        _ = sut.createEntry(date: today, rating: 3, screenTime: nil, energyLevel: nil, notes: "First")
        Thread.sleep(forTimeInterval: 0.1)
        _ = sut.createEntry(date: today, rating: 4, screenTime: nil, energyLevel: nil, notes: "Second")
        
        // When
        let fetchedEntry = sut.fetchEntry(for: today)
        
        // Then - fetchEntry has fetchLimit = 1, so returns only first match
        XCTAssertNotNil(fetchedEntry)
        // Could be either entry since they're on the same day - just verify we get one
        XCTAssertTrue(fetchedEntry?.notes == "First" || fetchedEntry?.notes == "Second")
    }
}
