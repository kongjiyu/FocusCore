  //
  //  CreditEngineTests.swift
  //  FocusCoreTests
  //
  //  Created on October 26, 2025
  //

  import XCTest
  import CoreData
  @testable import FocusCore

final class CreditEngineTests: XCTestCase {
    
    var sut: CreditEngine!
    var testContext: NSManagedObjectContext!
    var testDefaults: UserDefaults!
    var suiteName: String!
    
    override func setUp() {
        super.setUp()
        
        // Use unique test UserDefaults suite for each test
        suiteName = "CreditEngineTests-\(UUID().uuidString)"
        testDefaults = UserDefaults(suiteName: suiteName)!
        
        // Use in-memory CoreData
        testContext = CoreDataStack.shared.viewContext
        
        // Create SUT with test dependencies
        sut = CreditEngine(userDefaults: testDefaults, context: testContext)
    }
    
    override func tearDown() {
        // Clean up test data
        deleteAllEntities(from: testContext)
        
        // Clear the suite manually instead of removing the domain
      if suiteName != nil {
            testDefaults.dictionaryRepresentation().keys.forEach { key in
                testDefaults.removeObject(forKey: key)
            }
            testDefaults.synchronize()
        }
        
        sut = nil
        testContext = nil
        testDefaults = nil
        suiteName = nil
        
        super.tearDown()
    }      // Helper to delete all entities
      private func deleteAllEntities(from context: NSManagedObjectContext) {
          let entityNames = ["CreditTransaction"]
          
          for entityName in entityNames {
              let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
              if let objects = try? context.fetch(fetchRequest) as? [NSManagedObject] {
                  objects.forEach { context.delete($0) }
              }
          }
          
          try? context.save()
      }
      
      // MARK: - Balance Tests
      
      func testInitialBalance_IsZero() {
          // Then
          XCTAssertEqual(sut.currentBalance, 0)
          XCTAssertEqual(sut.fetchBalance(), 0)
      }
      
    func testBalance_PersistsAcrossInstances() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 50, habitID: habitID, habitName: "Test Habit")
        
        // When - Check that balance is stored in UserDefaults
        let storedBalance = testDefaults.integer(forKey: "creditBalance")
        
        // Then - Balance should persist in UserDefaults
        XCTAssertEqual(storedBalance, 50)
        XCTAssertEqual(sut.currentBalance, 50)
    }
    
    func testBalance_UpdatesCorrectly() {
        // Given
        let habitID = UUID()
        
        // When
        _ = sut.awardCredits(amount: 30, habitID: habitID, habitName: "Habit 1")
        
        // Then
        XCTAssertEqual(sut.currentBalance, 30)
        
        // When
        _ = sut.awardCredits(amount: 20, habitID: habitID, habitName: "Habit 2")
        
        // Then
        XCTAssertEqual(sut.currentBalance, 50)
    }
    
    // MARK: - Credit Calculation Tests
    
    func testCalculateCredits_NoStreak_ReturnsBaseValue() {
        // Given
        let baseValue = 50
        let streak = 0
        
        // When
        let result = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(result, 50)
    }
    
    func testCalculateCredits_Streak5_Returns10PercentBonus() {
        // Given
        let baseValue = 50
        let streak = 5
        
        // When
        let result = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(result, 55) // 50 × 1.10 = 55
    }
    
    func testCalculateCredits_Streak10_Returns20PercentBonus() {
        // Given
        let baseValue = 50
        let streak = 10
        
        // When
        let result = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(result, 60) // 50 × 1.20 = 60
    }
    
    func testCalculateCredits_Streak30_Returns50PercentBonus() {
        // Given
        let baseValue = 50
        let streak = 30
        
        // When
        let result = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(result, 75) // 50 × 1.50 = 75
    }
    
    func testCalculateCredits_ZeroBaseValue_ReturnsZero() {
        // Given
        let baseValue = 0
        let streak = 10
        
        // When
        let result = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(result, 0)
    }
    
    func testCalculateCredits_NegativeBaseValue_ReturnsZero() {
        // Given
        let baseValue = -10
        let streak = 5
        
        // When
        let result = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(result, 0)
    }
    
    func testCalculateCredits_VeryHighStreak_Uses50PercentBonus() {
        // Given
        let baseValue = 40
        let streak = 100
        
        // When
        let result = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(result, 60) // 40 × 1.50 = 60
    }
    
    // MARK: - Award Credits Tests
    
    func testAwardCredits_Successful_ReturnsTrue() {
        // Given
        let habitID = UUID()
        let amount = 50
        
        // When
        let result = sut.awardCredits(amount: amount, habitID: habitID, habitName: "Test Habit")
        
        // Then
        XCTAssertTrue(result.success)
        XCTAssertEqual(result.creditsAwarded, 50)
    }
    
    func testAwardCredits_UpdatesBalance() {
        // Given
        let habitID = UUID()
        
        // When
        _ = sut.awardCredits(amount: 30, habitID: habitID, habitName: "Habit 1")
        
        // Then
        XCTAssertEqual(sut.currentBalance, 30)
        
        // When
        _ = sut.awardCredits(amount: 20, habitID: habitID, habitName: "Habit 2")
        
        // Then
        XCTAssertEqual(sut.currentBalance, 50)
    }
    
    func testAwardCredits_LogsTransaction() {
        // Given
        let habitID = UUID()
        
        // When
        _ = sut.awardCredits(amount: 40, habitID: habitID, habitName: "Test Habit")
        
        // Then
        let transactions = sut.fetchRecentTransactions(limit: 10)
        XCTAssertEqual(transactions.count, 1)
        XCTAssertEqual(transactions.first?.amount, 40)
        XCTAssertEqual(transactions.first?.type, "earned")
        XCTAssertEqual(transactions.first?.metadata, habitID.uuidString)
        XCTAssertEqual(transactions.first?.source, "Test Habit")
        XCTAssertEqual(transactions.first?.balanceAfter, 40)
    }
    
    func testAwardCredits_RespectsDailyCap() {
        // Given
        let habitID = UUID()
        
        // When - Award 80 credits
        let result1 = sut.awardCredits(amount: 80, habitID: habitID, habitName: "Habit 1")
        
        // Then
        XCTAssertTrue(result1.success)
        XCTAssertEqual(result1.creditsAwarded, 80)
        XCTAssertEqual(sut.creditsEarnedToday, 80)
        
        // When - Try to award 30 more (total would be 110, cap is 100)
        let result2 = sut.awardCredits(amount: 30, habitID: habitID, habitName: "Habit 2")
        
        // Then - Only 20 credits awarded (to reach cap of 100)
        XCTAssertTrue(result2.success)
        XCTAssertEqual(result2.creditsAwarded, 20)
        XCTAssertEqual(sut.creditsEarnedToday, 100)
        XCTAssertEqual(sut.currentBalance, 100)
    }
    
    func testAwardCredits_AtCap_ReturnsZero() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 100, habitID: habitID, habitName: "Habit 1")
        
        XCTAssertEqual(sut.creditsEarnedToday, 100)
        
        // When - Try to award more credits
        let result = sut.awardCredits(amount: 10, habitID: habitID, habitName: "Habit 2")
        
        // Then
        XCTAssertFalse(result.success)
        XCTAssertEqual(result.creditsAwarded, 0)
        XCTAssertEqual(sut.currentBalance, 100) // Balance unchanged
    }
    
    func testAwardCredits_NegativeAmount_ReturnsFalse() {
        // Given
        let habitID = UUID()
        
        // When
        let result = sut.awardCredits(amount: -10, habitID: habitID, habitName: "Test")
        
        // Then
        XCTAssertFalse(result.success)
        XCTAssertEqual(result.creditsAwarded, 0)
        XCTAssertEqual(sut.currentBalance, 0)
    }
    
    func testAwardCredits_ZeroAmount_ReturnsFalse() {
        // Given
        let habitID = UUID()
        
        // When
        let result = sut.awardCredits(amount: 0, habitID: habitID, habitName: "Test")
        
        // Then
        XCTAssertFalse(result.success)
        XCTAssertEqual(result.creditsAwarded, 0)
    }
    
    // MARK: - Spend Credits Tests
    
    func testSpendCredits_Successful_ReturnsTrue() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 50, habitID: habitID, habitName: "Habit")
        
        // When
        let result = sut.spendCredits(amount: 20, appID: "com.test.app", appName: "Test App")
        
        // Then
        XCTAssertTrue(result)
        XCTAssertEqual(sut.currentBalance, 30)
    }
    
    func testSpendCredits_UpdatesBalance() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 100, habitID: habitID, habitName: "Habit")
        
        // When
        _ = sut.spendCredits(amount: 30, appID: "com.test.app1", appName: "App 1")
        
        // Then
        XCTAssertEqual(sut.currentBalance, 70)
        
        // When
        _ = sut.spendCredits(amount: 20, appID: "com.test.app2", appName: "App 2")
        
        // Then
        XCTAssertEqual(sut.currentBalance, 50)
    }
    
    func testSpendCredits_LogsTransaction() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 50, habitID: habitID, habitName: "Habit")
        
        // When
        _ = sut.spendCredits(amount: 20, appID: "com.test.app", appName: "Test App")
        
        // Then
        let transactions = sut.fetchRecentTransactions(limit: 10)
        // Find the spend transaction (second one)
        let spendTransaction = transactions.first { $0.type == "spent" }
        
        XCTAssertNotNil(spendTransaction)
        XCTAssertEqual(spendTransaction?.amount, -20)
        XCTAssertEqual(spendTransaction?.type, "spent")
        XCTAssertEqual(spendTransaction?.metadata, "com.test.app")
        XCTAssertEqual(spendTransaction?.source, "Test App")
        XCTAssertEqual(spendTransaction?.balanceAfter, 30)
    }
    
    func testSpendCredits_InsufficientBalance_ReturnsFalse() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 20, habitID: habitID, habitName: "Habit")
        
        // When
        let result = sut.spendCredits(amount: 30, appID: "com.test.app", appName: "Test App")
        
        // Then
        XCTAssertFalse(result)
        XCTAssertEqual(sut.currentBalance, 20) // Balance unchanged
    }
    
    func testSpendCredits_NegativeAmount_ReturnsFalse() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 50, habitID: habitID, habitName: "Habit")
        
        // When
        let result = sut.spendCredits(amount: -10, appID: "com.test.app", appName: "Test")
        
        // Then
        XCTAssertFalse(result)
        XCTAssertEqual(sut.currentBalance, 50) // Balance unchanged
    }
    
    func testSpendCredits_ZeroAmount_ReturnsFalse() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 50, habitID: habitID, habitName: "Habit")
        
        // When
        let result = sut.spendCredits(amount: 0, appID: "com.test.app", appName: "Test")
        
        // Then
        XCTAssertFalse(result)
        XCTAssertEqual(sut.currentBalance, 50)
    }
    
    // MARK: - Transaction History Tests
    
    func testFetchRecentTransactions_ReturnsAllTransactions() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 30, habitID: habitID, habitName: "Habit 1")
        _ = sut.awardCredits(amount: 20, habitID: habitID, habitName: "Habit 2")
        _ = sut.spendCredits(amount: 10, appID: "com.test.app", appName: "App")
        
        // When
        let transactions = sut.fetchRecentTransactions(limit: 10)
        
        // Then
        XCTAssertEqual(transactions.count, 3)
    }
    
    func testFetchRecentTransactions_RespectsLimit() {
        // Given
        let habitID = UUID()
        for i in 1...5 {
            _ = sut.awardCredits(amount: 10, habitID: habitID, habitName: "Habit \(i)")
        }
        
        // When
        let transactions = sut.fetchRecentTransactions(limit: 3)
        
        // Then
        XCTAssertEqual(transactions.count, 3)
    }
    
    func testFetchRecentTransactions_SortedByTimestamp() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 10, habitID: habitID, habitName: "First")
        Thread.sleep(forTimeInterval: 0.01) // Small delay
        _ = sut.awardCredits(amount: 20, habitID: habitID, habitName: "Second")
        Thread.sleep(forTimeInterval: 0.01)
        _ = sut.awardCredits(amount: 30, habitID: habitID, habitName: "Third")
        
        // When
        let transactions = sut.fetchRecentTransactions(limit: 10)
        
        // Then - Most recent first
        XCTAssertEqual(transactions.count, 3)
        XCTAssertEqual(transactions[0].amount, 30)
        XCTAssertEqual(transactions[1].amount, 20)
        XCTAssertEqual(transactions[2].amount, 10)
    }
    
    func testFetchTransactions_InDateRange() {
        // Given
        let habitID = UUID()
        let now = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: now)!
        
        _ = sut.awardCredits(amount: 30, habitID: habitID, habitName: "Today")
        
        // When
        let transactions = sut.fetchTransactions(from: yesterday, to: tomorrow)
        
        // Then
        XCTAssertEqual(transactions.count, 1)
        XCTAssertEqual(transactions.first?.amount, 30)
    }
    
    // MARK: - Daily Reset Tests
    
    func testResetDailyCredits_ClearsEarnedCounter() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 50, habitID: habitID, habitName: "Habit")
        XCTAssertEqual(sut.creditsEarnedToday, 50)
        
        // When
        sut.resetDailyCredits()
        
        // Then
        XCTAssertEqual(sut.creditsEarnedToday, 0)
    }
    
    func testResetDailyCredits_DoesNotAffectBalance() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 50, habitID: habitID, habitName: "Habit")
        let balanceBefore = sut.currentBalance
        
        // When
        sut.resetDailyCredits()
        
        // Then
        XCTAssertEqual(sut.currentBalance, balanceBefore)
        XCTAssertEqual(sut.currentBalance, 50)
    }
    
    func testResetDailyCredits_UpdatesLastResetDate() {
        // Given
        let beforeReset = Date()
        
        // When
        sut.resetDailyCredits()
        
        // Then
        let lastReset = testDefaults.object(forKey: "lastDailyResetDate") as? Date
        XCTAssertNotNil(lastReset)
        XCTAssertGreaterThanOrEqual(lastReset!, beforeReset)
    }
    
    func testCreditsEarnedToday_ResetsOnNewDay() {
        // Given
        let habitID = UUID()
        _ = sut.awardCredits(amount: 50, habitID: habitID, habitName: "Habit")
        XCTAssertEqual(sut.creditsEarnedToday, 50)
        
        // When - Simulate new day by setting last reset to yesterday
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        testDefaults.set(yesterday, forKey: "lastDailyResetDate")
        
        // Access creditsEarnedToday triggers reset check
        let todayCredits = sut.creditsEarnedToday
        
        // Then
        XCTAssertEqual(todayCredits, 0)
        XCTAssertEqual(sut.currentBalance, 50) // Balance not affected
    }
    
    func testDailyCap_ResetsOnNewDay_AllowsNewCredits() {
        // Given - Max out daily cap
        let habitID = UUID()
        _ = sut.awardCredits(amount: 100, habitID: habitID, habitName: "Habit 1")
        XCTAssertEqual(sut.creditsEarnedToday, 100)
        
        // Try to earn more - should fail
        let resultAtCap = sut.awardCredits(amount: 10, habitID: habitID, habitName: "Habit 2")
        XCTAssertFalse(resultAtCap.success)
        
        // When - Simulate new day
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        testDefaults.set(yesterday, forKey: "lastDailyResetDate")
        
        // Then - Should be able to earn credits again
        let resultNewDay = sut.awardCredits(amount: 30, habitID: habitID, habitName: "Habit 3")
        XCTAssertTrue(resultNewDay.success)
        XCTAssertEqual(resultNewDay.creditsAwarded, 30)
        XCTAssertEqual(sut.creditsEarnedToday, 30)
        XCTAssertEqual(sut.currentBalance, 130) // 100 from yesterday + 30 today
    }
}
