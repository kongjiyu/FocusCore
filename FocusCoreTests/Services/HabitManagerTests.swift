//
//  HabitManagerTests.swift
//  FocusCoreTests
//
//  Created on October 26, 2025
//

import XCTest
import CoreData
@testable import FocusCore

@MainActor
final class HabitManagerTests: XCTestCase {
    
    var sut: HabitManager!
    var testContext: NSManagedObjectContext!
    var testDefaults: UserDefaults!
    var testHabitRepository: HabitRepository!
    var testCreditEngine: CreditEngine!
    var suiteName: String!
    
    override func setUp() {
        super.setUp()
        
        // Set up test dependencies with unique suite name
        suiteName = "HabitManagerTests-\(UUID().uuidString)"
        testDefaults = UserDefaults(suiteName: suiteName)!
        
        testContext = CoreDataStack.shared.viewContext
        
        testCreditEngine = CreditEngine(userDefaults: testDefaults, context: testContext)
        testHabitRepository = HabitRepository(context: testContext, creditEngine: testCreditEngine)
        
        sut = HabitManager(habitRepository: testHabitRepository, creditEngine: testCreditEngine)
    }
    
    override func tearDown() {
        deleteAllEntities(from: testContext)
        
        // Clear the suite manually
        if suiteName != nil {
            testDefaults.dictionaryRepresentation().keys.forEach { key in
                testDefaults.removeObject(forKey: key)
            }
            testDefaults.synchronize()
        }
        
        sut = nil
        testHabitRepository = nil
        testCreditEngine = nil
        testContext = nil
        testDefaults = nil
        suiteName = nil
        
        super.tearDown()
    }
    
    private func deleteAllEntities(from context: NSManagedObjectContext) {
        let entityNames = ["Habit", "HabitLog", "CreditTransaction"]
        
        for entityName in entityNames {
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            if let objects = try? context.fetch(fetchRequest) as? [NSManagedObject] {
                objects.forEach { context.delete($0) }
            }
        }
        
        try? context.save()
    }
    
    // MARK: - Habit Creation Tests
    
    func testCreateHabit_ValidData_Succeeds() throws {
        // When
        let habit = try sut.createHabit(
            name: "Morning Exercise",
            frequency: "daily",
            creditValue: 50,
            iconName: "figure.run",
            colorHex: "#FF5733",
            requiresPhoto: false
        )
        
        // Then
        XCTAssertNotNil(habit.id)
        XCTAssertEqual(habit.name, "Morning Exercise")
        XCTAssertEqual(habit.frequency, "daily")
        XCTAssertEqual(habit.creditValue, 50)
        XCTAssertEqual(habit.iconName, "figure.run")
        XCTAssertEqual(habit.colorHex, "#FF5733")
        XCTAssertFalse(habit.requiresPhotoProof)
        XCTAssertTrue(habit.isActive)
        XCTAssertEqual(habit.currentStreak, 0)
    }
    
    func testCreateHabit_EmptyName_ThrowsError() {
        // When/Then
        XCTAssertThrowsError(try sut.createHabit(
            name: "",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )) { error in
            XCTAssertEqual(error as? HabitValidationError, .nameEmpty)
        }
    }
    
    func testCreateHabit_NameTooLong_ThrowsError() {
        // Given
        let longName = String(repeating: "a", count: 51)
        
        // When/Then
        XCTAssertThrowsError(try sut.createHabit(
            name: longName,
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )) { error in
            XCTAssertEqual(error as? HabitValidationError, .nameTooLong)
        }
    }
    
    func testCreateHabit_CreditValueTooLow_ThrowsError() {
        // When/Then
        XCTAssertThrowsError(try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 5,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )) { error in
            XCTAssertEqual(error as? HabitValidationError, .creditValueTooLow)
        }
    }
    
    func testCreateHabit_CreditValueTooHigh_ThrowsError() {
        // When/Then
        XCTAssertThrowsError(try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 150,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )) { error in
            XCTAssertEqual(error as? HabitValidationError, .creditValueTooHigh)
        }
    }
    
    func testCreateHabit_InvalidFrequency_ThrowsError() {
        // When/Then
        XCTAssertThrowsError(try sut.createHabit(
            name: "Test Habit",
            frequency: "monthly",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )) { error in
            XCTAssertEqual(error as? HabitValidationError, .invalidFrequency)
        }
    }
    
    // MARK: - Habit Update Tests
    
    func testUpdateHabit_ValidData_Succeeds() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Original Name",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        // When
        habit.name = "Updated Name"
        habit.creditValue = 60
        try sut.updateHabit(habit)
        
        // Then
        XCTAssertEqual(habit.name, "Updated Name")
        XCTAssertEqual(habit.creditValue, 60)
    }
    
    func testUpdateHabit_InvalidName_ThrowsError() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Valid Name",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        // When
        habit.name = ""
        
        // Then
        XCTAssertThrowsError(try sut.updateHabit(habit)) { error in
            XCTAssertEqual(error as? HabitValidationError, .nameInvalid)
        }
    }
    
    // MARK: - Habit Deletion Tests
    
    func testDeleteHabit_RemovesHabit() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        let allHabits = testHabitRepository.fetchAll()
        XCTAssertEqual(allHabits.count, 1)
        
        // When
        sut.deleteHabit(habit)
        
        // Then
        let habitsAfterDeletion = testHabitRepository.fetchAll()
        XCTAssertEqual(habitsAfterDeletion.count, 0)
    }
    
    // MARK: - Habit Completion Tests
    
    func testCompleteHabit_WithoutPhoto_Succeeds() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        // When
        let result = try sut.completeHabit(habit, photoData: nil)
        
        // Then
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.creditsEarned, 50)
        XCTAssertEqual(result.newStreak, 1)
        XCTAssertTrue(result.message.contains("50 credits"))
    }
    
    func testCompleteHabit_PhotoRequired_NoPhoto_ThrowsError() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: true
        )
        
        // When/Then
        XCTAssertThrowsError(try sut.completeHabit(habit, photoData: nil)) { error in
            XCTAssertEqual(error as? HabitValidationError, .photoRequired)
        }
    }
    
    func testCompleteHabit_WithPhoto_EncryptsPhoto() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: true
        )
        
        let photoData = "Test Photo Data".data(using: .utf8)!
        
        // When
        let result = try sut.completeHabit(habit, photoData: photoData)
        
        // Then
        XCTAssertTrue(result.success)
        
        // Verify photo was stored (encrypted)
        let logs = testHabitRepository.fetchLogs(for: habit, limit: 1)
        XCTAssertEqual(logs.count, 1)
        XCTAssertNotNil(logs.first?.photoProof)
        
        // Photo should be encrypted (different from original)
        XCTAssertNotEqual(logs.first?.photoProof, photoData)
    }
    
    func testCompleteHabit_AlreadyCompletedToday_ReturnsFalse() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        // Complete once
        _ = try sut.completeHabit(habit, photoData: nil)
        
        // When - Try to complete again
        let result = try sut.completeHabit(habit, photoData: nil)
        
        // Then
        XCTAssertFalse(result.success)
        XCTAssertEqual(result.creditsEarned, 0)
        XCTAssertTrue(result.message.contains("Already completed"))
    }
    
    func testCompleteHabit_UpdatesStreak() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        XCTAssertEqual(habit.currentStreak, 0)
        
        // When
        let result = try sut.completeHabit(habit, photoData: nil)
        
        // Then
        XCTAssertEqual(result.newStreak, 1)
        XCTAssertEqual(habit.currentStreak, 1)
    }
    
    func testCompleteHabit_WithStreak_EarnsBonus() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        // Set up a 5-day streak
        habit.currentStreak = 4
        testHabitRepository.update(habit)
        
        // When - Complete for 5th day
        let result = try sut.completeHabit(habit, photoData: nil)
        
        // Then - Should get 10% bonus (50 × 1.1 = 55)
        XCTAssertEqual(result.creditsEarned, 55)
        XCTAssertEqual(result.newStreak, 5)
    }
    
    // MARK: - IsCompletedToday Tests
    
    func testIsCompletedToday_NotCompleted_ReturnsFalse() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        // When
        let isCompleted = sut.isCompletedToday(habit)
        
        // Then
        XCTAssertFalse(isCompleted)
    }
    
    func testIsCompletedToday_Completed_ReturnsTrue() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        _ = try sut.completeHabit(habit, photoData: nil)
        
        // When
        let isCompleted = sut.isCompletedToday(habit)
        
        // Then
        XCTAssertTrue(isCompleted)
    }
    
    // MARK: - Streak Calculation Tests
    
    func testCalculateStreak_NoCompletions_ReturnsZero() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        // When
        let streak = sut.calculateStreak(for: habit)
        
        // Then
        XCTAssertEqual(streak, 0)
    }
    
    func testCalculateStreak_OneCompletion_ReturnsOne() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        _ = try sut.completeHabit(habit, photoData: nil)
        
        // When
        let streak = sut.calculateStreak(for: habit)
        
        // Then
        XCTAssertEqual(streak, 1)
    }
    
    // MARK: - Streak Reset Tests
    
    func testShouldResetStreak_NeverCompleted_ReturnsFalse() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        // When
        let shouldReset = sut.shouldResetStreak(for: habit)
        
        // Then
        XCTAssertFalse(shouldReset)
    }
    
    func testShouldResetStreak_CompletedToday_ReturnsFalse() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        _ = try sut.completeHabit(habit, photoData: nil)
        
        // When
        let shouldReset = sut.shouldResetStreak(for: habit)
        
        // Then
        XCTAssertFalse(shouldReset)
    }
    
    func testShouldResetStreak_MissedOneDay_ReturnsTrue() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        // Set last completed to 2 days ago
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: Date())!
        habit.lastCompletedAt = twoDaysAgo
        
        // When
        let shouldReset = sut.shouldResetStreak(for: habit)
        
        // Then
        XCTAssertTrue(shouldReset)
    }
    
    func testUpdateStreak_ResetsIfNeeded() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        habit.currentStreak = 5
        habit.lastCompletedAt = Calendar.current.date(byAdding: .day, value: -3, to: Date())!
        
        // When
        sut.updateStreak(for: habit)
        
        // Then - Streak should be reset to 1 (0 + 1 for current completion)
        XCTAssertEqual(habit.currentStreak, 1)
    }
    
    func testUpdateStreak_IncrementsStreak() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        habit.currentStreak = 4
        habit.lastCompletedAt = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        
        // When
        sut.updateStreak(for: habit)
        
        // Then
        XCTAssertEqual(habit.currentStreak, 5)
    }
    
    func testUpdateStreak_UpdatesLongestStreak() throws {
        // Given
        let habit = try sut.createHabit(
            name: "Test Habit",
            frequency: "daily",
            creditValue: 50,
            iconName: nil,
            colorHex: nil,
            requiresPhoto: false
        )
        
        habit.currentStreak = 9
        habit.longestStreak = 5
        habit.lastCompletedAt = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        
        // When
        sut.updateStreak(for: habit)
        
        // Then
        XCTAssertEqual(habit.currentStreak, 10)
        XCTAssertEqual(habit.longestStreak, 10)
    }
    
    // MARK: - Photo Encryption Tests
    
    func testEncryptPhoto_ProducesEncryptedData() throws {
        // Given
        let originalData = "Test Photo Data".data(using: .utf8)!
        
        // When
        let encryptedData = try sut.encryptPhoto(originalData)
        
        // Then
        XCTAssertNotEqual(encryptedData, originalData)
        XCTAssertGreaterThan(encryptedData.count, 0)
    }
    
    func testDecryptPhoto_RestoresOriginalData() throws {
        // Given
        let originalData = "Test Photo Data".data(using: .utf8)!
        let encryptedData = try sut.encryptPhoto(originalData)
        
        // When
        let decryptedData = try sut.decryptPhoto(encryptedData)
        
        // Then
        XCTAssertEqual(decryptedData, originalData)
    }
    
    func testDecryptPhoto_InvalidData_ThrowsError() {
        // Given
        let invalidData = "Invalid Encrypted Data".data(using: .utf8)!
        
        // When/Then
        XCTAssertThrowsError(try sut.decryptPhoto(invalidData)) { error in
            XCTAssertEqual(error as? HabitValidationError, .decryptionFailed)
        }
    }
    
    // MARK: - Validation Tests
    
    func testValidateHabitName_ValidName_ReturnsTrue() {
        XCTAssertTrue(sut.validateHabitName("Morning Exercise"))
        XCTAssertTrue(sut.validateHabitName("Read 30 minutes"))
        XCTAssertTrue(sut.validateHabitName("Meditation!"))
    }
    
    func testValidateHabitName_EmptyName_ReturnsFalse() {
        XCTAssertFalse(sut.validateHabitName(""))
        XCTAssertFalse(sut.validateHabitName("   "))
    }
    
    func testValidateHabitName_TooLong_ReturnsFalse() {
        let longName = String(repeating: "a", count: 51)
        XCTAssertFalse(sut.validateHabitName(longName))
    }
    
    func testValidateCreditValue_ValidValue_ReturnsTrue() {
        XCTAssertTrue(sut.validateCreditValue(10))
        XCTAssertTrue(sut.validateCreditValue(50))
        XCTAssertTrue(sut.validateCreditValue(100))
    }
    
    func testValidateCreditValue_TooLow_ReturnsFalse() {
        XCTAssertFalse(sut.validateCreditValue(5))
        XCTAssertFalse(sut.validateCreditValue(0))
        XCTAssertFalse(sut.validateCreditValue(-10))
    }
    
    func testValidateCreditValue_TooHigh_ReturnsFalse() {
        XCTAssertFalse(sut.validateCreditValue(101))
        XCTAssertFalse(sut.validateCreditValue(200))
    }
}
