//
//  HabitRepositoryTests.swift
//  FocusCoreTests
//
//  Created on October 26, 2025
//

import XCTest
import CoreData
@testable import FocusCore

final class HabitRepositoryTests: XCTestCase {
    
    var sut: HabitRepository!
    var coreDataStack: CoreDataStack!
    var context: NSManagedObjectContext!
    var testDefaults: UserDefaults!
    var testCreditEngine: CreditEngine!
    var suiteName: String!
    
    override func setUp() {
        super.setUp()
        
        // Use unique test UserDefaults suite for each test
        suiteName = "HabitRepositoryTests-\(UUID().uuidString)"
        testDefaults = UserDefaults(suiteName: suiteName)!
        
        coreDataStack = CoreDataStack.shared
        context = coreDataStack.viewContext
        
        testCreditEngine = CreditEngine(userDefaults: testDefaults, context: context)
        sut = HabitRepository(context: context, creditEngine: testCreditEngine)
    }
    
    override func tearDown() {
        // Clean up ALL test data to prevent pollution between tests
        deleteAllEntities(from: context)
        
        // Clear the suite manually
        if suiteName != nil {
            testDefaults.dictionaryRepresentation().keys.forEach { key in
                testDefaults.removeObject(forKey: key)
            }
            testDefaults.synchronize()
        }
        
        sut = nil
        context = nil
        testDefaults = nil
        testCreditEngine = nil
        suiteName = nil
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
    
    // MARK: - Create Habit Tests
    
    func testCreate_WithAllParameters_CreatesHabit() {
        // Given
        let name = "Morning Exercise"
        let frequency = "daily"
        let creditValue = 10
        let iconName = "figure.run"
        let colorHex = "#FF5733"
        let requiresPhoto = true
        
        // When
        let habit = sut.create(
            name: name,
            frequency: frequency,
            creditValue: creditValue,
            iconName: iconName,
            colorHex: colorHex,
            requiresPhoto: requiresPhoto
        )
        
        // Then
        XCTAssertNotNil(habit.id)
        XCTAssertEqual(habit.name, name)
        XCTAssertEqual(habit.frequency, frequency)
        XCTAssertEqual(habit.creditValue, Int16(creditValue))
        XCTAssertEqual(habit.iconName, iconName)
        XCTAssertEqual(habit.colorHex, colorHex)
        XCTAssertEqual(habit.requiresPhotoProof, requiresPhoto)
        XCTAssertTrue(habit.isActive)
        XCTAssertEqual(habit.currentStreak, 0)
        XCTAssertEqual(habit.longestStreak, 0)
        XCTAssertEqual(habit.totalCompletions, 0)
        XCTAssertNotNil(habit.createdAt)
    }
    
    func testCreate_WithoutPhotoRequirement_CreatesCorrectly() {
        // When
        let habit = sut.create(
            name: "Read 30 minutes",
            frequency: "daily",
            creditValue: 5,
            iconName: "book",
            colorHex: "#4287f5",
            requiresPhoto: false
        )
        
        // Then
        XCTAssertFalse(habit.requiresPhotoProof)
    }
    
    // MARK: - Fetch All Tests
    
    func testFetchAll_WhenNoHabits_ReturnsEmptyArray() {
        // When
        let habits = sut.fetchAll()
        
        // Then
        XCTAssertTrue(habits.isEmpty)
    }
    
    func testFetchAll_WithMultipleHabits_ReturnsAllHabits() {
        // Given
        _ = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: true)
        _ = sut.create(name: "Meditate", frequency: "daily", creditValue: 5, iconName: "brain", colorHex: "#33FF57", requiresPhoto: false)
        _ = sut.create(name: "Read", frequency: "daily", creditValue: 5, iconName: "book", colorHex: "#3357FF", requiresPhoto: false)
        
        // When
        let habits = sut.fetchAll()
        
        // Then
        XCTAssertEqual(habits.count, 3)
    }
    
    func testFetchAll_SortsByCreatedAtDescending() {
        // Given
        _ = sut.create(name: "First", frequency: "daily", creditValue: 5, iconName: "1.circle", colorHex: "#111111", requiresPhoto: false)
        Thread.sleep(forTimeInterval: 0.1)
        _ = sut.create(name: "Second", frequency: "daily", creditValue: 5, iconName: "2.circle", colorHex: "#222222", requiresPhoto: false)
        Thread.sleep(forTimeInterval: 0.1)
        _ = sut.create(name: "Third", frequency: "daily", creditValue: 5, iconName: "3.circle", colorHex: "#333333", requiresPhoto: false)
        
        // When
        let habits = sut.fetchAll()
        
        // Then
        XCTAssertEqual(habits.count, 3)
        XCTAssertEqual(habits[0].name, "Third") // Most recent first
        XCTAssertEqual(habits[1].name, "Second")
        XCTAssertEqual(habits[2].name, "First")
    }
    
    // MARK: - Fetch Active Tests
    
    func testFetchActive_OnlyReturnsActiveHabits() {
        // Given
        let active1 = sut.create(name: "Active1", frequency: "daily", creditValue: 5, iconName: "icon1", colorHex: "#111111", requiresPhoto: false)
        let active2 = sut.create(name: "Active2", frequency: "daily", creditValue: 5, iconName: "icon2", colorHex: "#222222", requiresPhoto: false)
        let inactive = sut.create(name: "Inactive", frequency: "daily", creditValue: 5, iconName: "icon3", colorHex: "#333333", requiresPhoto: false)
        
        // Mark one as inactive
        inactive.isActive = false
        sut.update(inactive)
        
        // When
        let activeHabits = sut.fetchActive()
        
        // Then
        XCTAssertEqual(activeHabits.count, 2)
        XCTAssertTrue(activeHabits.contains { $0.id == active1.id })
        XCTAssertTrue(activeHabits.contains { $0.id == active2.id })
        XCTAssertFalse(activeHabits.contains { $0.id == inactive.id })
    }
    
    func testFetchActive_WhenNoActiveHabits_ReturnsEmptyArray() {
        // Given
        let habit = sut.create(name: "Inactive", frequency: "daily", creditValue: 5, iconName: "icon", colorHex: "#111111", requiresPhoto: false)
        habit.isActive = false
        sut.update(habit)
        
        // When
        let activeHabits = sut.fetchActive()
        
        // Then
        XCTAssertTrue(activeHabits.isEmpty)
    }
    
    // MARK: - Fetch By ID Tests
    
    func testFetchByID_WithValidID_ReturnsHabit() {
        // Given
        let habit = sut.create(name: "Test", frequency: "daily", creditValue: 5, iconName: "icon", colorHex: "#111111", requiresPhoto: false)
        let habitID = habit.id!
        
        // When
        let fetchedHabit = sut.fetch(by: habitID)
        
        // Then
        XCTAssertNotNil(fetchedHabit)
        XCTAssertEqual(fetchedHabit?.id, habitID)
        XCTAssertEqual(fetchedHabit?.name, "Test")
    }
    
    func testFetchByID_WithInvalidID_ReturnsNil() {
        // Given
        let randomID = UUID()
        
        // When
        let fetchedHabit = sut.fetch(by: randomID)
        
        // Then
        XCTAssertNil(fetchedHabit)
    }
    
    // MARK: - Update Habit Tests
    
    func testUpdate_ModifiesHabit() {
        // Given
        let habit = sut.create(name: "Original", frequency: "daily", creditValue: 5, iconName: "icon", colorHex: "#111111", requiresPhoto: false)
        let habitID = habit.id!
        
        // When - Modify the habit
        habit.name = "Updated"
        habit.creditValue = 10
        sut.update(habit)
        
        // Then - Re-fetch and verify
        let fetchedHabit = sut.fetch(by: habitID)
        XCTAssertEqual(fetchedHabit?.name, "Updated")
        XCTAssertEqual(fetchedHabit?.creditValue, 10)
    }
    
    // MARK: - Delete Habit Tests
    
    func testDelete_RemovesHabit() {
        // Given
        let habit = sut.create(name: "To Delete", frequency: "daily", creditValue: 5, iconName: "icon", colorHex: "#111111", requiresPhoto: false)
        var allHabits = sut.fetchAll()
        XCTAssertEqual(allHabits.count, 1)
        
        // When
        sut.delete(habit)
        
        // Then
        allHabits = sut.fetchAll()
        XCTAssertEqual(allHabits.count, 0)
    }
    
    func testDelete_OnlyRemovesSpecificHabit() {
        // Given
        let habit1 = sut.create(name: "Keep", frequency: "daily", creditValue: 5, iconName: "icon1", colorHex: "#111111", requiresPhoto: false)
        let habit2 = sut.create(name: "Delete", frequency: "daily", creditValue: 5, iconName: "icon2", colorHex: "#222222", requiresPhoto: false)
        
        // When
        sut.delete(habit2)
        
        // Then
        let remainingHabits = sut.fetchAll()
        XCTAssertEqual(remainingHabits.count, 1)
        XCTAssertEqual(remainingHabits.first?.id, habit1.id)
    }
    
    // MARK: - Complete Habit Tests
    
    func testCompleteHabit_CreatesHabitLog() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        let creditsEarned = 10
        
        // When
        let log = sut.completeHabit(habit, photoProof: nil, creditsEarned: creditsEarned)
        
        // Then
        XCTAssertNotNil(log.id)
        XCTAssertNotNil(log.completedAt)
        XCTAssertEqual(log.creditsEarned, Int16(creditsEarned))
        XCTAssertNil(log.photoProof)
        XCTAssertEqual(log.habit, habit)
    }
    
    func testCompleteHabit_WithPhotoProof_SavesPhoto() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: true)
        let photoData = "fake photo data".data(using: .utf8)!
        
        // When
        let log = sut.completeHabit(habit, photoProof: photoData, creditsEarned: 10)
        
        // Then
        XCTAssertNotNil(log.photoProof)
        XCTAssertEqual(log.photoProof, photoData)
    }
    
    func testCompleteHabit_UpdatesHabitStats() {
        // Given
        let habit = sut.create(name: "Meditate", frequency: "daily", creditValue: 5, iconName: "brain", colorHex: "#33FF57", requiresPhoto: false)
        XCTAssertEqual(habit.totalCompletions, 0)
        XCTAssertNil(habit.lastCompletedAt)
        
        // When
        sut.completeHabit(habit, photoProof: nil, creditsEarned: 5)
        
        // Then
        XCTAssertEqual(habit.totalCompletions, 1)
        XCTAssertNotNil(habit.lastCompletedAt)
    }
    
    func testCompleteHabit_RecordsStreakAtCompletion() {
        // Given
        let habit = sut.create(name: "Read", frequency: "daily", creditValue: 5, iconName: "book", colorHex: "#3357FF", requiresPhoto: false)
        habit.currentStreak = 5
        sut.update(habit)
        
        // When
        let log = sut.completeHabit(habit, photoProof: nil, creditsEarned: 5)
        
        // Then
        XCTAssertEqual(log.streakAtCompletion, 5)
    }
    
    // MARK: - Is Completed Today Tests
    
    func testIsCompletedToday_WhenCompletedToday_ReturnsTrue() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        sut.completeHabit(habit, photoProof: nil, creditsEarned: 10)
        
        // When
        let isCompleted = sut.isCompletedToday(habit)
        
        // Then
        XCTAssertTrue(isCompleted)
    }
    
    func testIsCompletedToday_WhenNotCompleted_ReturnsFalse() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        
        // When
        let isCompleted = sut.isCompletedToday(habit)
        
        // Then
        XCTAssertFalse(isCompleted)
    }
    
    func testIsCompletedToday_WhenCompletedYesterday_ReturnsFalse() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        habit.lastCompletedAt = yesterday
        sut.update(habit)
        
        // When
        let isCompleted = sut.isCompletedToday(habit)
        
        // Then
        XCTAssertFalse(isCompleted)
    }
    
    // MARK: - Fetch Logs Tests
    
    func testFetchLogs_ReturnsLogsForHabit() {
        // Given
        let habit1 = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        let habit2 = sut.create(name: "Read", frequency: "daily", creditValue: 5, iconName: "book", colorHex: "#3357FF", requiresPhoto: false)
        
        sut.completeHabit(habit1, photoProof: nil, creditsEarned: 10)
        sut.completeHabit(habit1, photoProof: nil, creditsEarned: 10)
        sut.completeHabit(habit2, photoProof: nil, creditsEarned: 5)
        
        // When
        let logs = sut.fetchLogs(for: habit1)
        
        // Then
        XCTAssertEqual(logs.count, 2)
        XCTAssertTrue(logs.allSatisfy { $0.habit == habit1 })
    }
    
    func testFetchLogs_SortsByCompletedAtDescending() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        
        let log1 = sut.completeHabit(habit, photoProof: nil, creditsEarned: 10)
        Thread.sleep(forTimeInterval: 0.1)
        let log2 = sut.completeHabit(habit, photoProof: nil, creditsEarned: 10)
        
        // When
        let logs = sut.fetchLogs(for: habit)
        
        // Then
        XCTAssertEqual(logs.count, 2)
        XCTAssertEqual(logs[0].id, log2.id) // Most recent first
        XCTAssertEqual(logs[1].id, log1.id)
    }
    
    func testFetchLogs_RespectsLimit() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        
        // Create 5 logs
        for _ in 1...5 {
            sut.completeHabit(habit, photoProof: nil, creditsEarned: 10)
        }
        
        // When - Fetch with limit of 3
        let logs = sut.fetchLogs(for: habit, limit: 3)
        
        // Then
        XCTAssertEqual(logs.count, 3)
    }
    
    func testFetchLogs_WhenNoLogs_ReturnsEmptyArray() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        
        // When
        let logs = sut.fetchLogs(for: habit)
        
        // Then
        XCTAssertTrue(logs.isEmpty)
    }
    
    // MARK: - Edge Cases
    
    func testMultipleCompletions_IncrementsTotal() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        
        // When - Complete 3 times
        sut.completeHabit(habit, photoProof: nil, creditsEarned: 10)
        sut.completeHabit(habit, photoProof: nil, creditsEarned: 10)
        sut.completeHabit(habit, photoProof: nil, creditsEarned: 10)
        
        // Then
        XCTAssertEqual(habit.totalCompletions, 3)
    }
    
    func testDelete_CascadesLogsAutomatically() {
        // Given
        let habit = sut.create(name: "Exercise", frequency: "daily", creditValue: 10, iconName: "figure.run", colorHex: "#FF5733", requiresPhoto: false)
        sut.completeHabit(habit, photoProof: nil, creditsEarned: 10)
        
        let logs = sut.fetchLogs(for: habit)
        XCTAssertEqual(logs.count, 1)
        
        // When - Delete the habit
        sut.delete(habit)
        
        // Then - Logs should be deleted due to cascade rule
        let fetchRequest: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        let allLogs = try? context.fetch(fetchRequest)
        XCTAssertEqual(allLogs?.count, 0)
    }
}
