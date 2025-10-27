# 🧪 FocusCore — Testing & QA Plan

**Version**: 1.0  
**Date**: October 26, 2025  
**Author**: Development Team  
**Status**: Draft

---

## 1. Overview

### 1.1 Purpose
This document defines the comprehensive testing strategy for FocusCore, ensuring quality, reliability, and user satisfaction before launch.

### 1.2 Testing Objectives
- **Functional Correctness**: All features work as specified in SRS
- **Data Integrity**: No data loss, accurate credit calculations
- **Performance**: Meet NFRs (app start <3s, UI <100ms)
- **Accessibility**: VoiceOver, Dynamic Type, color contrast
- **Security**: Data encryption, privacy compliance
- **User Experience**: Smooth interactions, helpful error messages

### 1.3 Quality Targets

| Metric                  | Target      | Measurement                    |
|-------------------------|-------------|--------------------------------|
| Unit Test Coverage      | ≥ 80%       | Xcode Code Coverage            |
| UI Test Coverage        | ≥ 60%       | Critical user flows            |
| Crash-Free Rate         | ≥ 99.5%     | Xcode Organizer / TestFlight   |
| App Launch Time         | < 3s        | Instruments Time Profiler      |
| UI Response Time        | < 100ms     | Manual testing + Instruments   |
| Beta User Satisfaction  | ≥ 4.5/5     | TestFlight feedback            |
| Accessibility Score     | 100%        | Xcode Accessibility Inspector  |

---

## 2. Test Pyramid Strategy

```
         ┌─────────────┐
         │  Manual QA  │ (5%)
         │  Exploratory│
         └─────────────┘
              ▲
       ┌──────┴──────┐
       │  UI Tests   │ (15%)
       │  End-to-End │
       └─────────────┘
              ▲
       ┌──────┴──────────┐
       │ Integration Tests│ (20%)
       │  Service Layer  │
       └─────────────────┘
              ▲
       ┌──────┴───────────────┐
       │    Unit Tests        │ (60%)
       │  Models, ViewModels  │
       │  Repositories, etc.  │
       └──────────────────────┘
```

---

## 3. Unit Testing

### 3.1 Test Coverage Plan

| Component                | Coverage Target | Priority |
|--------------------------|----------------|----------|
| HabitManager             | 90%            | Critical |
| CreditEngine             | 95%            | Critical |
| InterventionController   | 85%            | Critical |
| AppMonitor               | 80%            | High     |
| MoodAnalyzer             | 80%            | Medium   |
| Repositories             | 90%            | High     |
| ViewModels               | 85%            | High     |
| Utilities                | 70%            | Low      |

### 3.2 Unit Test Structure

```swift
// Tests/FocusCoreTests/Services/HabitManagerTests.swift

import XCTest
@testable import FocusCore

final class HabitManagerTests: XCTestCase {
    var sut: HabitManager!
    var mockRepository: MockHabitRepository!
    var mockCreditEngine: MockCreditEngine!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockHabitRepository()
        mockCreditEngine = MockCreditEngine()
        sut = HabitManager(
            repository: mockRepository,
            creditEngine: mockCreditEngine
        )
    }
    
    override func tearDown() {
        sut = nil
        mockRepository = nil
        mockCreditEngine = nil
        super.tearDown()
    }
    
    // MARK: - Create Habit Tests
    
    func testCreateHabit_WithValidData_CreatesSuccessfully() async throws {
        // Given
        let name = "Morning Run"
        let frequency = HabitFrequency.daily
        let creditValue = 15
        
        // When
        let habit = try await sut.createHabit(
            name: name,
            frequency: frequency,
            creditValue: creditValue
        )
        
        // Then
        XCTAssertEqual(habit.name, name)
        XCTAssertEqual(habit.frequency, frequency.rawValue)
        XCTAssertEqual(habit.creditValue, Int16(creditValue))
        XCTAssertTrue(mockRepository.createWasCalled)
    }
    
    func testCreateHabit_WithEmptyName_ThrowsError() async {
        // Given
        let name = ""
        
        // When/Then
        await XCTAssertThrowsError(
            try await sut.createHabit(name: name, frequency: .daily, creditValue: 10)
        ) { error in
            XCTAssertEqual(error as? HabitError, .invalidName)
        }
    }
    
    func testCreateHabit_WithInvalidCreditValue_ThrowsError() async {
        // Given
        let creditValue = 100 // Exceeds max (50)
        
        // When/Then
        await XCTAssertThrowsError(
            try await sut.createHabit(name: "Test", frequency: .daily, creditValue: creditValue)
        ) { error in
            XCTAssertEqual(error as? HabitError, .invalidCreditValue)
        }
    }
    
    // MARK: - Complete Habit Tests
    
    func testCompleteHabit_FirstTime_IncrementsStreak() async throws {
        // Given
        let habit = mockRepository.createTestHabit(name: "Reading", streak: 0)
        mockCreditEngine.balance = 50
        
        // When
        let creditsEarned = try await sut.completeHabit(habit, proof: nil)
        
        // Then
        XCTAssertEqual(habit.currentStreak, 1)
        XCTAssertEqual(creditsEarned, 10) // Base value
        XCTAssertEqual(mockCreditEngine.balance, 60)
    }
    
    func testCompleteHabit_OnStreakMilestone_EarnsBonusCredits() async throws {
        // Given
        let habit = mockRepository.createTestHabit(name: "Meditation", streak: 4)
        mockCreditEngine.balance = 0
        
        // When
        let creditsEarned = try await sut.completeHabit(habit, proof: nil)
        
        // Then
        XCTAssertEqual(habit.currentStreak, 5)
        XCTAssertGreaterThan(creditsEarned, Int(habit.creditValue)) // Bonus applied
    }
    
    func testCompleteHabit_AlreadyCompletedToday_ThrowsError() async throws {
        // Given
        let habit = mockRepository.createTestHabit(name: "Exercise", streak: 5)
        habit.lastCompletedAt = Date() // Today
        
        // When/Then
        await XCTAssertThrowsError(
            try await sut.completeHabit(habit, proof: nil)
        ) { error in
            XCTAssertEqual(error as? HabitError, .alreadyCompleted)
        }
    }
    
    func testCompleteHabit_WithPhoto_SavesProof() async throws {
        // Given
        let habit = mockRepository.createTestHabit(name: "Workout", streak: 0)
        habit.requiresProof = true
        let testImage = UIImage(systemName: "star")!
        
        // When
        _ = try await sut.completeHabit(habit, proof: testImage)
        
        // Then
        XCTAssertNotNil(habit.logs.first?.photoProof)
    }
    
    // MARK: - Streak Validation Tests
    
    func testValidateStreak_CompletedYesterday_MaintainsStreak() {
        // Given
        let habit = mockRepository.createTestHabit(name: "Reading", streak: 10)
        habit.lastCompletedAt = Calendar.current.date(byAdding: .day, value: -1, to: Date())
        
        // When
        let isValid = sut.validateStreak(for: habit)
        
        // Then
        XCTAssertTrue(isValid)
        XCTAssertEqual(habit.currentStreak, 10) // Unchanged
    }
    
    func testValidateStreak_MissedDay_ResetsStreak() {
        // Given
        let habit = mockRepository.createTestHabit(name: "Jogging", streak: 15)
        habit.lastCompletedAt = Calendar.current.date(byAdding: .day, value: -3, to: Date())
        
        // When
        let isValid = sut.validateStreak(for: habit)
        
        // Then
        XCTAssertFalse(isValid)
        XCTAssertEqual(habit.currentStreak, 0) // Reset
    }
}
```

### 3.3 Mock Objects

```swift
// Tests/FocusCoreTests/Mocks/MockHabitRepository.swift

class MockHabitRepository: HabitRepositoryProtocol {
    var createWasCalled = false
    var updateWasCalled = false
    var deleteWasCalled = false
    var habits: [Habit] = []
    
    func fetchAll() -> [Habit] {
        return habits
    }
    
    func fetch(id: UUID) -> Habit? {
        habits.first { $0.id == id }
    }
    
    func create(_ model: HabitModel) -> Habit {
        createWasCalled = true
        let habit = Habit(context: TestCoreDataStack.context)
        habit.id = model.id
        habit.name = model.name
        habits.append(habit)
        return habit
    }
    
    func update(_ habit: Habit, with model: HabitModel) {
        updateWasCalled = true
        habit.name = model.name
    }
    
    func delete(_ habit: Habit) {
        deleteWasCalled = true
        habits.removeAll { $0.id == habit.id }
    }
    
    // Test helpers
    func createTestHabit(name: String, streak: Int16) -> Habit {
        let habit = Habit(context: TestCoreDataStack.context)
        habit.id = UUID()
        habit.name = name
        habit.creditValue = 10
        habit.currentStreak = streak
        habit.isActive = true
        habits.append(habit)
        return habit
    }
}
```

### 3.4 CreditEngine Test Cases

```swift
final class CreditEngineTests: XCTestCase {
    var sut: CreditEngine!
    
    override func setUp() {
        super.setUp()
        sut = CreditEngine()
        sut.resetBalance() // Start fresh
    }
    
    func testCalculateCredits_NoStreak_ReturnsBaseValue() {
        // Given
        let baseValue = 10
        let streak = 0
        
        // When
        let credits = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(credits, 10)
    }
    
    func testCalculateCredits_StreakMilestone5_AppliesBonus() {
        // Given
        let baseValue = 10
        let streak = 5
        
        // When
        let credits = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(credits, 11) // +10% bonus
    }
    
    func testCalculateCredits_StreakMilestone10_AppliesDoubleBonus() {
        // Given
        let baseValue = 10
        let streak = 10
        
        // When
        let credits = sut.calculateCredits(baseValue: baseValue, streak: streak)
        
        // Then
        XCTAssertEqual(credits, 12) // +20% bonus
    }
    
    func testAddCredits_UpdatesBalance() {
        // Given
        sut.currentBalance = 50
        
        // When
        sut.addCredits(25)
        
        // Then
        XCTAssertEqual(sut.currentBalance, 75)
    }
    
    func testSpendCredits_SufficientBalance_Succeeds() throws {
        // Given
        sut.currentBalance = 50
        
        // When
        try sut.spendCredits(20)
        
        // Then
        XCTAssertEqual(sut.currentBalance, 30)
    }
    
    func testSpendCredits_InsufficientBalance_ThrowsError() {
        // Given
        sut.currentBalance = 10
        
        // When/Then
        XCTAssertThrowsError(try sut.spendCredits(20)) { error in
            XCTAssertEqual(error as? CreditError, .insufficientBalance)
        }
    }
    
    func testDailyCap_ExceedsLimit_CapsCredits() {
        // Given
        sut.creditsEarnedToday = 95
        
        // When
        let credits = sut.calculateCredits(baseValue: 20, streak: 0)
        
        // Then
        XCTAssertEqual(credits, 5) // Capped at 100 total
    }
}
```

### 3.5 ViewModel Test Example

```swift
final class HabitListViewModelTests: XCTestCase {
    var sut: HabitListViewModel!
    var mockHabitManager: MockHabitManager!
    
    override func setUp() {
        super.setUp()
        mockHabitManager = MockHabitManager()
        sut = HabitListViewModel(habitManager: mockHabitManager)
    }
    
    func testLoadHabits_EmptyList_ShowsEmptyState() {
        // Given
        mockHabitManager.habits = []
        
        // When
        sut.send(.loadHabits)
        
        // Then
        if case .loaded(let habits) = sut.state {
            XCTAssertTrue(habits.isEmpty)
        } else {
            XCTFail("Expected loaded state")
        }
    }
    
    func testLoadHabits_WithHabits_UpdatesState() {
        // Given
        mockHabitManager.habits = [
            createTestHabit(name: "Reading"),
            createTestHabit(name: "Exercise")
        ]
        
        // When
        sut.send(.loadHabits)
        
        // Then
        if case .loaded(let habits) = sut.state {
            XCTAssertEqual(habits.count, 2)
        } else {
            XCTFail("Expected loaded state")
        }
    }
    
    func testCompleteHabit_Success_ShowsSuccessFeedback() async {
        // Given
        let habitID = UUID()
        mockHabitManager.shouldSucceed = true
        
        // When
        sut.send(.completeHabit(habitID, nil))
        
        // Wait for async completion
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        // Then
        XCTAssertTrue(mockHabitManager.completeWasCalled)
    }
}
```

---

## 4. Integration Testing

### 4.1 CoreData Integration Tests

```swift
final class HabitRepositoryIntegrationTests: XCTestCase {
    var repository: HabitRepository!
    var context: NSManagedObjectContext!
    
    override func setUp() {
        super.setUp()
        context = TestCoreDataStack.createInMemoryContext()
        repository = HabitRepository(context: context)
    }
    
    override func tearDown() {
        context = nil
        repository = nil
        super.tearDown()
    }
    
    func testCreateAndFetch_PersistsData() {
        // Given
        let model = HabitModel(
            id: UUID(),
            name: "Morning Yoga",
            frequency: .daily,
            creditValue: 15
        )
        
        // When
        let created = repository.create(model)
        let fetched = repository.fetch(id: created.id!)
        
        // Then
        XCTAssertNotNil(fetched)
        XCTAssertEqual(fetched?.name, "Morning Yoga")
    }
    
    func testUpdate_ModifiesExistingHabit() {
        // Given
        let habit = repository.create(HabitModel(name: "Reading"))
        let updatedModel = HabitModel(name: "Deep Reading", creditValue: 20)
        
        // When
        repository.update(habit, with: updatedModel)
        let fetched = repository.fetch(id: habit.id!)
        
        // Then
        XCTAssertEqual(fetched?.name, "Deep Reading")
        XCTAssertEqual(fetched?.creditValue, 20)
    }
    
    func testDelete_RemovesHabit() {
        // Given
        let habit = repository.create(HabitModel(name: "Meditation"))
        let habitID = habit.id!
        
        // When
        repository.delete(habit)
        let fetched = repository.fetch(id: habitID)
        
        // Then
        XCTAssertNil(fetched)
    }
    
    func testCascadeDelete_RemovesLogs() {
        // Given
        let habit = repository.create(HabitModel(name: "Exercise"))
        let log = HabitLog(context: context)
        log.habit = habit
        try? context.save()
        
        // When
        repository.delete(habit)
        
        // Then
        let request: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        let logs = try? context.fetch(request)
        XCTAssertTrue(logs?.isEmpty ?? true)
    }
}
```

### 4.2 CloudKit Sync Tests

```swift
final class CloudSyncIntegrationTests: XCTestCase {
    var syncService: CloudSyncService!
    
    override func setUp() {
        super.setUp()
        syncService = CloudSyncService()
    }
    
    func testSync_CreatesRecordInCloud() async throws {
        // Given
        let habit = Habit(context: CoreDataStack.shared.viewContext)
        habit.id = UUID()
        habit.name = "Cloud Test Habit"
        
        // When
        try await syncService.syncToCloud(habit)
        
        // Then
        let fetched = try await syncService.fetchFromCloud(id: habit.id!)
        XCTAssertNotNil(fetched)
    }
    
    func testConflictResolution_MostRecentWins() async throws {
        // Given
        let localHabit = createLocalHabit(name: "Local", updatedAt: Date())
        let remoteHabit = createRemoteHabit(name: "Remote", updatedAt: Date().addingTimeInterval(60))
        
        // When
        let resolved = try await syncService.resolveConflict(local: localHabit, remote: remoteHabit)
        
        // Then
        XCTAssertEqual(resolved.name, "Remote") // Newer wins
    }
}
```

---

## 5. UI Testing

### 5.1 Critical User Flows

#### Flow 1: Onboarding

```swift
final class OnboardingUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UI-Testing"]
        app.launch()
    }
    
    func testOnboarding_CompleteFlow_NavigatesToHome() {
        // Given: First launch
        XCTAssertTrue(app.staticTexts["Welcome to FocusCore"].exists)
        
        // When: Tap through onboarding
        app.buttons["Next"].tap()
        app.buttons["Next"].tap()
        app.buttons["Get Started"].tap()
        
        // Then: Home screen appears
        XCTAssertTrue(app.navigationBars["Home"].exists)
    }
}
```

#### Flow 2: Create & Complete Habit

```swift
final class HabitFlowUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        app = XCUIApplication()
        app.launchArguments = ["UI-Testing", "Skip-Onboarding"]
        app.launch()
    }
    
    func testCreateHabit_FillForm_SavesSuccessfully() {
        // Navigate to habit creation
        app.tabBars.buttons["Habits"].tap()
        app.navigationBars.buttons["plus"].tap()
        
        // Fill form
        let nameField = app.textFields["Habit Name"]
        nameField.tap()
        nameField.typeText("Morning Run")
        
        app.buttons["Daily"].tap()
        app.steppers["Credit Value"].buttons["Increment"].tap() // 15 credits
        
        // Save
        app.buttons["Save"].tap()
        
        // Verify
        XCTAssertTrue(app.staticTexts["Morning Run"].exists)
    }
    
    func testCompleteHabit_WithPhoto_EarnsCredits() {
        // Given: Habit exists
        createTestHabit(name: "Workout")
        
        // When: Complete with photo
        app.buttons["Complete Workout"].tap()
        app.buttons["Add Photo"].tap()
        // (Photo picker interaction)
        app.buttons["Confirm"].tap()
        
        // Then: Success feedback + credits updated
        XCTAssertTrue(app.alerts["Habit Completed!"].exists)
        XCTAssertTrue(app.staticTexts["Credits: 15"].exists)
    }
}
```

#### Flow 3: Unlock App with Credits

```swift
final class InterventionUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        app = XCUIApplication()
        app.launchArguments = ["UI-Testing", "Mock-Intervention"]
        app.launch()
    }
    
    func testIntervention_SpendCredits_UnlocksApp() {
        // Trigger intervention (mocked)
        app.buttons["Simulate Instagram Open"].tap()
        
        // Intervention appears
        XCTAssertTrue(app.staticTexts["Take a Mindful Pause"].exists)
        
        // Select unlock option
        app.buttons["15 minutes (8 credits)"].tap()
        app.buttons["Unlock"].tap()
        
        // Verify unlock
        XCTAssertTrue(app.staticTexts["Unlocked until"].exists)
        XCTAssertTrue(app.staticTexts["Credits: 42"].exists) // 50 - 8
    }
    
    func testIntervention_ReflectAndExit_EarnsBonusCredits() {
        // Trigger intervention
        app.buttons["Simulate Twitter Open"].tap()
        
        // Choose reflection
        app.buttons["Reflect & Exit"].tap()
        
        // Verify bonus
        XCTAssertTrue(app.alerts["Great Willpower!"].exists)
        XCTAssertTrue(app.staticTexts["Credits: 52"].exists) // 50 + 2 bonus
    }
}
```

#### Flow 4: Analytics View

```swift
final class AnalyticsUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        app = XCUIApplication()
        app.launchArguments = ["UI-Testing", "Mock-Analytics-Data"]
        app.launch()
    }
    
    func testAnalytics_ShowsWeeklyTrends() {
        // Navigate to analytics
        app.tabBars.buttons["Analytics"].tap()
        
        // Verify charts exist
        XCTAssertTrue(app.otherElements["Credit Trend Chart"].exists)
        XCTAssertTrue(app.otherElements["Mood vs Screen Time Chart"].exists)
        
        // Verify stats
        XCTAssertTrue(app.staticTexts["7 Day Streak"].exists)
        XCTAssertTrue(app.staticTexts["2.5 hours saved"].exists)
    }
}
```

### 5.2 UI Test Helpers

```swift
extension XCUIApplication {
    func skipOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
    }
    
    func setCredits(_ amount: Int) {
        launchArguments.append("--credits=\(amount)")
    }
    
    func createMockHabit(name: String) {
        launchArguments.append("--mock-habit=\(name)")
    }
}
```

---

## 6. Performance Testing

### 6.1 App Launch Performance

```swift
final class LaunchPerformanceTests: XCTestCase {
    func testLaunchPerformance() {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
```

**Target**: < 3 seconds cold launch on iPhone 13

### 6.2 CoreData Query Performance

```swift
final class QueryPerformanceTests: XCTestCase {
    var repository: HabitRepository!
    
    override func setUp() {
        super.setUp()
        repository = HabitRepository()
        // Seed 1000 habits
        (0..<1000).forEach { i in
            repository.create(HabitModel(name: "Habit \(i)"))
        }
    }
    
    func testFetchAllHabits_Performance() {
        measure {
            _ = repository.fetchAll()
        }
    }
}
```

**Target**: < 100ms for 1000 records

### 6.3 UI Responsiveness

```swift
final class ScrollPerformanceTests: XCTestCase {
    func testHabitListScroll_60FPS() {
        let app = XCUIApplication()
        app.launch()
        
        let habitList = app.tables["Habit List"]
        
        measure(metrics: [XCTOSSignpostMetric.scrollDecelerationMetric]) {
            habitList.swipeUp(velocity: .fast)
        }
    }
}
```

**Target**: Maintain 60 FPS during scroll

---

## 7. Accessibility Testing

### 7.1 VoiceOver Tests

```swift
final class VoiceOverTests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        app = XCUIApplication()
        app.launch()
    }
    
    func testHabitCard_HasAccessibilityLabel() {
        let habitCard = app.buttons["Morning Run Habit"]
        XCTAssertEqual(
            habitCard.label,
            "Morning Run, 5 day streak, 15 credits"
        )
    }
    
    func testCreditBadge_AnnouncesValue() {
        let badge = app.staticTexts["Credit Badge"]
        XCTAssertTrue(badge.accessibilityLabel?.contains("credits") ?? false)
    }
    
    func testInterventionView_AnnouncesFocusMode() {
        // Trigger intervention
        app.buttons["Simulate Blocked App"].tap()
        
        // VoiceOver should read
        let announcement = app.staticTexts["Focus Mode Active"]
        XCTAssertTrue(announcement.exists)
    }
}
```

### 7.2 Dynamic Type Tests

```swift
final class DynamicTypeTests: XCTestCase {
    func testHabitList_SupportsLargeText() {
        let app = XCUIApplication()
        app.launchArguments = ["--DynamicType=XXXLarge"]
        app.launch()
        
        // Verify text scales without truncation
        let habitName = app.staticTexts["Morning Run"]
        XCTAssertTrue(habitName.exists)
        XCTAssertFalse(habitName.label.contains("...")) // No truncation
    }
}
```

### 7.3 Color Contrast

**Manual Checklist**:
- [ ] All text has ≥ 4.5:1 contrast ratio (WCAG AA)
- [ ] Interactive elements have ≥ 3:1 contrast
- [ ] Focus indicators visible in high contrast mode
- [ ] Color is not the only indicator (use icons + text)

**Tool**: Xcode Accessibility Inspector → Audit

---

## 8. Security Testing

### 8.1 Data Encryption Validation

```swift
final class EncryptionTests: XCTestCase {
    func testPhotoProof_IsEncrypted() {
        // Given
        let testImage = UIImage(systemName: "star")!
        let habit = Habit(context: context)
        
        // When
        try? habit.savePhotoProof(testImage)
        
        // Then
        let data = habit.photoProof!
        // Verify data is not plain JPEG (should be encrypted)
        XCTAssertNotEqual(data.prefix(2), Data([0xFF, 0xD8])) // JPEG magic bytes
    }
    
    func testCoreData_HasFileProtection() {
        let storeURL = CoreDataStack.shared.persistentContainer
            .persistentStoreDescriptions.first!.url!
        
        let attributes = try? FileManager.default.attributesOfItem(atPath: storeURL.path)
        let protection = attributes?[.protectionKey] as? String
        
        XCTAssertEqual(protection, FileProtectionType.complete.rawValue)
    }
}
```

### 8.2 Permission Tests

```swift
final class PermissionTests: XCTestCase {
    func testNotifications_RequestsPermissionOnDemand() {
        // Verify permission not requested on launch
        XCTAssertFalse(UNUserNotificationCenter.current().authorizationRequested)
        
        // User enables reminders
        app.switches["Habit Reminders"].tap()
        
        // Now permission is requested
        XCTAssertTrue(app.alerts["Allow Notifications"].exists)
    }
}
```

---

## 9. Beta Testing Strategy

### 9.1 TestFlight Phases

#### Phase 1: Internal Testing (Week 1-2)
- **Testers**: Development team (5 people)
- **Focus**: Core functionality, crash testing
- **Build**: Daily builds from `develop` branch
- **Feedback**: Direct Slack channel

#### Phase 2: Closed Beta (Week 3-4)
- **Testers**: Friends & family (20 people)
- **Focus**: User experience, edge cases
- **Build**: Weekly builds
- **Feedback**: TestFlight notes + form

#### Phase 3: Open Beta (Week 5-6)
- **Testers**: Public opt-in (100 people)
- **Focus**: Performance at scale, diverse devices
- **Build**: Bi-weekly builds
- **Feedback**: TestFlight + Discord community

### 9.2 Beta Tester Instructions

```markdown
# FocusCore Beta Test Guide

## What to Test
1. **Onboarding**: Is it clear and motivating?
2. **Habit Tracking**: Try creating 5+ habits, complete them daily
3. **Soft-Blocking**: Add Instagram/Twitter, test intervention
4. **Mood Tracking**: Log mood 2x/day for a week
5. **Analytics**: Check if charts are accurate

## How to Report Bugs
- **In-App**: Shake device → "Report Bug"
- **TestFlight**: Leave feedback after each session
- **Critical Bugs**: Email bugs@focuscore.app

## What We're Looking For
- Crashes (auto-reported, but note steps to reproduce)
- Confusing UI/UX
- Incorrect credit calculations
- Performance issues (laggy UI, battery drain)

## Bonus Tasks
- Test with VoiceOver enabled
- Try on different iPhone models (Mini, Pro Max)
- Use for 7+ consecutive days (streak testing)
```

### 9.3 Beta Feedback Form

**Survey after 1 week**:
1. How likely are you to recommend FocusCore? (0-10)
2. What feature do you use most?
3. What's confusing or frustrating?
4. Did you experience any bugs? (Yes/No + details)
5. Performance rating (1-5 stars)
6. Would you pay $4.99/month for premium? (Yes/No)

---

## 10. Regression Testing

### 10.1 Smoke Test Suite (15 minutes)

**Run before every release**:
- [ ] App launches without crash
- [ ] Onboarding completes
- [ ] Create new habit
- [ ] Complete habit, earn credits
- [ ] Trigger intervention, unlock app
- [ ] Log mood entry
- [ ] View analytics
- [ ] Settings save correctly
- [ ] No memory leaks (Instruments Leaks)

### 10.2 Full Regression Suite (2 hours)

**Run before App Store submission**:
- All unit tests pass (≥ 80% coverage)
- All UI tests pass
- Performance benchmarks met
- Accessibility audit 100%
- Security scan (no vulnerabilities)
- Privacy manifest valid
- TestFlight beta feedback addressed

---

## 11. Edge Cases & Error Scenarios

### 11.1 Network Conditions

```swift
final class NetworkTests: XCTestCase {
    func testCloudSync_NoInternet_ShowsOfflineMode() {
        // Simulate offline
        app.launchArguments = ["--network=offline"]
        app.launch()
        
        // Enable iCloud sync
        app.switches["iCloud Sync"].tap()
        
        // Verify alert
        XCTAssertTrue(app.alerts["No Internet Connection"].exists)
    }
    
    func testCloudSync_SlowNetwork_ShowsProgress() {
        // Simulate slow 3G
        app.launchArguments = ["--network=3g"]
        app.launch()
        
        // Trigger sync
        app.buttons["Sync Now"].tap()
        
        // Verify progress indicator
        XCTAssertTrue(app.activityIndicators["Syncing"].exists)
    }
}
```

### 11.2 Data Edge Cases

**Test Scenarios**:
- [ ] 0 credits, try to unlock app → Show error
- [ ] 1000+ habits → Performance acceptable
- [ ] Habit with 365+ day streak → Display correctly
- [ ] Complete same habit 10 times in 1 second → Debounce
- [ ] Delete habit with 1000+ logs → Cascade works
- [ ] Photo proof > 2MB → Reject with error
- [ ] Negative credit values → Validation prevents
- [ ] Date changes (timezone, DST) → Streaks valid

### 11.3 Device-Specific Tests

**Test Matrix**:

| Device        | iOS Version | Test Focus                      |
|---------------|-------------|---------------------------------|
| iPhone SE (2022) | iOS 17.0 | Small screen, performance     |
| iPhone 15 Pro | iOS 17.5    | Dynamic Island, latest features |
| iPhone 15 Pro Max | iOS 18.0 | Large screen, beta OS         |

---

## 12. Automated CI/CD Testing

### 12.1 GitHub Actions Workflow

```yaml
# .github/workflows/test.yml
name: Test Suite

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  test:
    runs-on: macos-14
    steps:
      - uses: actions/checkout@v4
      
      - name: Select Xcode
        run: sudo xcode-select -s /Applications/Xcode_15.4.app
      
      - name: Run Unit Tests
        run: |
          xcodebuild test \
            -scheme FocusCore \
            -destination 'platform=iOS Simulator,name=iPhone 15' \
            -enableCodeCoverage YES \
            | xcpretty
      
      - name: Check Code Coverage
        run: |
          xcov --scheme FocusCore --minimum_coverage_percentage 80
      
      - name: Run UI Tests
        run: |
          xcodebuild test \
            -scheme FocusCoreUITests \
            -destination 'platform=iOS Simulator,name=iPhone 15' \
            | xcpretty
      
      - name: Upload Coverage
        uses: codecov/codecov-action@v3
        with:
          files: ./coverage.xml
```

### 12.2 Pre-Release Checklist

**Automated**:
- ✅ All tests pass (unit, integration, UI)
- ✅ Code coverage ≥ 80%
- ✅ SwiftLint warnings = 0
- ✅ Build succeeds on Xcode Cloud
- ✅ No compiler warnings

**Manual**:
- [ ] Changelog updated
- [ ] Version number incremented
- [ ] Screenshots updated (if UI changed)
- [ ] Privacy manifest validated
- [ ] App Store description reviewed

---

## 13. Known Issues & Workarounds

### 13.1 Current Limitations

| Issue                              | Workaround                          | Fix Planned |
|-----------------------------------|-------------------------------------|-------------|
| Intervention lag on first trigger | Pre-load view in background         | v1.1        |
| CloudKit sync conflicts rare      | Manual sync button                  | v1.2        |
| Photo proofs increase app size    | Compression + cleanup old proofs    | v1.1        |

### 13.2 iOS Bugs to Monitor

- **iOS 17.0 bug**: ScenePhase not firing reliably → Test on 17.1+
- **Xcode 15.4 bug**: SwiftUI previews crash → Use device builds

---

## 14. Success Criteria

### 14.1 Release Readiness

**Must Have** (Blockers):
- ✅ Zero crash-on-launch bugs
- ✅ Core features work (habits, credits, intervention)
- ✅ Data persistence verified
- ✅ Privacy manifest approved
- ✅ App Store guidelines compliant

**Should Have** (High Priority):
- ✅ ≥ 80% unit test coverage
- ✅ ≥ 4.0/5 beta satisfaction
- ✅ Performance benchmarks met
- ✅ Accessibility audit passed

**Nice to Have** (Polish):
- Animations smooth on all devices
- Analytics edge cases handled
- Localization for 2+ languages

### 14.2 Post-Launch Monitoring

**Metrics to Track**:
- Crash-free rate (target: ≥ 99.5%)
- DAU/MAU retention
- Feature adoption (% using interventions)
- App Store rating (target: ≥ 4.5/5)
- Support ticket volume

**Tools**:
- Xcode Organizer (crashes, energy)
- App Store Connect Analytics
- TestFlight feedback

---

## 15. Test Schedule

### 15.1 Development Phase

| Week | Testing Activities                                |
|------|---------------------------------------------------|
| 1-2  | Unit tests written alongside features            |
| 3-4  | Integration tests for CoreData + CloudKit         |
| 5    | UI tests for critical flows                       |
| 6    | Performance testing + optimization                |
| 7    | Accessibility audit + fixes                       |
| 8    | Internal beta (dev team)                          |
| 9-10 | Closed beta (20 testers)                          |
| 11-12| Open beta (100 testers) + bug fixes              |
| 13   | Final regression + App Store submission prep      |

### 15.2 Daily Testing Routine

**Developer Workflow**:
1. Write unit tests for new code (TDD approach)
2. Run tests locally before commit (`Cmd+U`)
3. CI runs full suite on push
4. Fix failures immediately (no broken builds)
5. Weekly: Run UI tests manually
6. Monthly: Performance profiling

---

## 16. Appendix

### 16.1 Test Data Generators

Located in `Tests/FocusCoreTests/Utilities/TestDataGenerator.swift`

### 16.2 Testing Tools

- **Xcode Instruments**: Leaks, Time Profiler, Allocations
- **Charles Proxy**: Network request simulation
- **Accessibility Inspector**: VoiceOver, contrast checks
- **Xcode Cloud**: CI/CD automation
- **TestFlight**: Beta distribution

### 16.3 Useful Commands

```bash
# Run all tests
xcodebuild test -scheme FocusCore -destination 'platform=iOS Simulator,name=iPhone 15'

# Generate code coverage report
xcov --scheme FocusCore --html

# Run specific test class
xcodebuild test -scheme FocusCore -only-testing:FocusCoreTests/HabitManagerTests

# Run UI tests with screenshots
xcodebuild test -scheme FocusCoreUITests -resultBundlePath TestResults
```

---

**End of Testing & QA Plan**
