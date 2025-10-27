//
//  CoreDataStackTests.swift
//  FocusCoreTests
//
//  Created on October 26, 2025
//

import XCTest
import CoreData
@testable import FocusCore

final class CoreDataStackTests: XCTestCase {
    
    var sut: CoreDataStack!
    
    override func setUp() {
        super.setUp()
        // Use shared instance (auto-detects test environment and uses in-memory store)
        sut = CoreDataStack.shared
    }
    
    override func tearDown() {
        // Clean up ALL test data from all entities
        let context = sut.viewContext
        
        // Delete all entities to prevent data pollution between tests
        deleteAllEntities(from: context)
        
        sut = nil
        super.tearDown()
    }
    
    // Helper to delete all entities
    private func deleteAllEntities(from context: NSManagedObjectContext) {
        // List of all entity names in the CoreData model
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
    
    // MARK: - Initialization Tests
    
    func testPersistentContainer_Loads_Successfully() {
        // Then
        XCTAssertNotNil(sut.persistentContainer)
        XCTAssertEqual(sut.persistentContainer.name, "FocusCore")
    }
    
    func testViewContext_IsAvailable() {
        // Then
        XCTAssertNotNil(sut.viewContext)
        XCTAssertEqual(sut.viewContext.automaticallyMergesChangesFromParent, true)
    }
    
    // MARK: - Background Context Tests
    
    func testNewBackgroundContext_CreatesNewContext() {
        // When
        let backgroundContext = sut.newBackgroundContext()
        
        // Then
        XCTAssertNotNil(backgroundContext)
        XCTAssertNotEqual(backgroundContext, sut.viewContext)
        XCTAssertEqual(backgroundContext.automaticallyMergesChangesFromParent, true)
    }
    
    // MARK: - Save Context Tests
    
    func testSaveContext_WithNoChanges_DoesNothing() {
        // Given
        XCTAssertFalse(sut.viewContext.hasChanges)
        
        // When/Then
        XCTAssertNoThrow(sut.saveContext())
    }
    
    func testSaveContext_WithChanges_SavesSuccessfully() throws {
        // Given
        let habit = Habit(context: sut.viewContext)
        habit.id = UUID()
        habit.name = "Test Habit"
        habit.frequency = "daily"
        habit.creditValue = 10
        habit.createdAt = Date()
        habit.isActive = true
        habit.currentStreak = 0
        
        XCTAssertTrue(sut.viewContext.hasChanges)
        
        // When
        sut.saveContext()
        
        // Then
        XCTAssertFalse(sut.viewContext.hasChanges)
        
        // Verify it was saved
        let fetchRequest: NSFetchRequest<Habit> = Habit.fetchRequest()
        let results = try sut.viewContext.fetch(fetchRequest)
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "Test Habit")
    }
    
    func testSaveContext_WithInvalidData_HandlesSave() {
        // Given - Create habit without required fields
        let habit = Habit(context: sut.viewContext)
        habit.id = UUID()
        // Missing required fields: name, frequency, etc.
        
        // When - saveContext doesn't throw, it handles errors internally
        sut.saveContext()
        
        // Then - Context should still have changes if save failed
        // Note: CoreDataStack logs errors but doesn't throw them
        XCTAssertTrue(sut.viewContext.hasChanges)
    }
    
    // MARK: - Delete All Data Tests
    
    func testDeleteAllData_RemovesAllEntities() throws {
        // Given - Create test data
        let habit1 = Habit(context: sut.viewContext)
        habit1.id = UUID()
        habit1.name = "Habit 1"
        habit1.frequency = "daily"
        habit1.creditValue = 10
        habit1.createdAt = Date()
        habit1.isActive = true
        habit1.currentStreak = 0
        
        let habit2 = Habit(context: sut.viewContext)
        habit2.id = UUID()
        habit2.name = "Habit 2"
        habit2.frequency = "weekly"
        habit2.creditValue = 15
        habit2.createdAt = Date()
        habit2.isActive = true
        habit2.currentStreak = 5
        
        try sut.viewContext.save()
        
        // Verify data exists
        let fetchRequest: NSFetchRequest<Habit> = Habit.fetchRequest()
        var results = try sut.viewContext.fetch(fetchRequest)
        XCTAssertEqual(results.count, 2)
        
        // When - deleteAllData is async, so we need to wait
        let expectation = XCTestExpectation(description: "Delete all data")
        sut.deleteAllData()
        
        // Wait a bit for background operation to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 2.0)
        
        // Refresh context to see changes
        sut.viewContext.refreshAllObjects()
        
        // Then
        results = try sut.viewContext.fetch(fetchRequest)
        XCTAssertEqual(results.count, 0)
    }
    
    // MARK: - Concurrent Access Tests
    
    func testConcurrentSaves_BothSucceed() throws {
        let expectation1 = XCTestExpectation(description: "Save 1")
        let expectation2 = XCTestExpectation(description: "Save 2")
        
        // When - Save on main context
        DispatchQueue.global().async {
            let habit = Habit(context: self.sut.viewContext)
            habit.id = UUID()
            habit.name = "Main Context Habit"
            habit.frequency = "daily"
            habit.creditValue = 10
            habit.createdAt = Date()
            habit.isActive = true
            habit.currentStreak = 0
            
            self.sut.saveContext()
            expectation1.fulfill()
        }
        
        // Save on background context
        DispatchQueue.global().async {
            let backgroundContext = self.sut.newBackgroundContext()
            let habit = Habit(context: backgroundContext)
            habit.id = UUID()
            habit.name = "Background Context Habit"
            habit.frequency = "weekly"
            habit.creditValue = 15
            habit.createdAt = Date()
            habit.isActive = true
            habit.currentStreak = 0
            
            do {
                try backgroundContext.save()
                expectation2.fulfill()
            } catch {
                XCTFail("Background context save failed: \(error)")
            }
        }
        
        // Then
        wait(for: [expectation1, expectation2], timeout: 5.0)
        
        // Refresh to see all changes
        sut.viewContext.refreshAllObjects()
        
        // Verify both saved
        let fetchRequest: NSFetchRequest<Habit> = Habit.fetchRequest()
        let results = try sut.viewContext.fetch(fetchRequest)
        XCTAssertEqual(results.count, 2)
    }
}
