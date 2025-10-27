# 🚀 Quick Start Guide - Next Session

## 📍 Where We Are

**Completed**: Day 1-2 (Foundation Setup)  
# 🚀 Next Session: Day 6-7 - CreditEngine Implementation

**Date**: To be scheduled  
**Duration**: 12 hours  
**Priority**: 🔥 CRITICAL - Rewards system foundation

---

## ✅ Previous Session Recap (Day 5)

**Completed**:
- ✅ 70 unit tests written for data layer
- ✅ All tests passing (100% success rate)
- ✅ Fixed NSBatchDeleteRequest for in-memory stores
- ✅ Fixed background context merging
- ✅ Achieved ≥80% test coverage

**Achievement**: 🎉 Complete data layer test coverage!

---

## 🎯 Session Objectives

### Primary Goal
Implement the **CreditEngine** service - the core rewards system that calculates and manages credits for habit completion.

### Success Criteria
- [x] CreditEngine service class implemented
- [x] Credit calculation with streak bonuses working
- [x] Daily cap system (100 credits/day) enforced
- [x] Balance persistence with UserDefaults
- [x] Transaction logging with CoreData
- [x] 20+ unit tests written
- [x] ≥95% test coverage achieved

---

## 📋 Step-by-Step Implementation Guide

### Phase 1: Protocol & Service Setup (2 hours)

#### Step 1.1: Create CreditEngineProtocol
**File**: `Core/Services/CreditEngineProtocol.swift`

```swift
import Foundation

/// Protocol for the credit calculation and management system
protocol CreditEngineProtocol {
    // MARK: - Balance Management
    
    /// Current credit balance
    var currentBalance: Int { get }
    
    /// Credits earned today
    var creditsEarnedToday: Int { get }
    
    /// Fetch current credit balance
    func fetchBalance() -> Int
    
    // MARK: - Credit Operations
    
    /// Calculate credits for completing a habit
    /// - Parameters:
    ///   - baseValue: Base credit value of the habit
    ///   - streak: Current streak count
    /// - Returns: Total credits to award (base + streak bonus)
    func calculateCredits(baseValue: Int, streak: Int) -> Int
    
    /// Award credits for habit completion
    /// - Parameters:
    ///   - amount: Credits to award
    ///   - habitID: ID of the habit being completed
    ///   - habitName: Name of the habit
    /// - Returns: Success status and actual credits awarded (may be capped)
    @discardableResult
    func awardCredits(amount: Int, habitID: UUID, habitName: String) -> (success: Bool, creditsAwarded: Int)
    
    /// Spend credits for app usage
    /// - Parameters:
    ///   - amount: Credits to spend
    ///   - appID: App bundle identifier
    ///   - appName: Display name of the app
    /// - Returns: Success status
    @discardableResult
    func spendCredits(amount: Int, appID: String, appName: String) -> Bool
    
    // MARK: - Transaction History
    
    /// Fetch recent transactions
    /// - Parameter limit: Maximum number of transactions to return
    /// - Returns: Array of credit transactions
    func fetchRecentTransactions(limit: Int) -> [CreditTransaction]
    
    /// Fetch transactions for a specific date range
    /// - Parameters:
    ///   - startDate: Start of date range
    ///   - endDate: End of date range
    /// - Returns: Array of credit transactions in range
    func fetchTransactions(from startDate: Date, to endDate: Date) -> [CreditTransaction]
    
    // MARK: - Daily Reset
    
    /// Reset daily credit counter (called at midnight)
    func resetDailyCredits()
}
```

#### Step 1.2: Create CreditEngine Service
**File**: `Core/Services/CreditEngine.swift`

```swift
import Foundation
import CoreData

/// Service for managing credit calculations and transactions
final class CreditEngine: CreditEngineProtocol {
    
    // MARK: - Constants
    
    private enum Constants {
        static let dailyCreditCap = 100
        static let balanceKey = "creditBalance"
        static let dailyEarnedKey = "creditsEarnedToday"
        static let lastResetDateKey = "lastDailyResetDate"
        
        // Streak bonus multipliers
        static let streak5Bonus = 1.10  // +10%
        static let streak10Bonus = 1.20 // +20%
        static let streak30Bonus = 1.50 // +50%
    }
    
    // MARK: - Properties
    
    static let shared = CreditEngine()
    
    private let userDefaults: UserDefaults
    private let context: NSManagedObjectContext
    
    var currentBalance: Int {
        return fetchBalance()
    }
    
    var creditsEarnedToday: Int {
        checkAndResetDaily()
        return userDefaults.integer(forKey: Constants.dailyEarnedKey)
    }
    
    // MARK: - Initialization
    
    init(userDefaults: UserDefaults = .standard,
         context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.userDefaults = userDefaults
        self.context = context
        
        // Check if daily reset is needed on init
        checkAndResetDaily()
    }
    
    // MARK: - Balance Management
    
    func fetchBalance() -> Int {
        return userDefaults.integer(forKey: Constants.balanceKey)
    }
    
    private func updateBalance(_ newBalance: Int) {
        userDefaults.set(newBalance, forKey: Constants.balanceKey)
    }
    
    // MARK: - Credit Calculation
    
    func calculateCredits(baseValue: Int, streak: Int) -> Int {
        guard baseValue > 0 else { return 0 }
        
        let multiplier: Double
        
        switch streak {
        case 30...:
            multiplier = Constants.streak30Bonus
        case 10..<30:
            multiplier = Constants.streak10Bonus
        case 5..<10:
            multiplier = Constants.streak5Bonus
        default:
            multiplier = 1.0
        }
        
        let calculatedCredits = Int(Double(baseValue) * multiplier)
        return calculatedCredits
    }
    
    // MARK: - Credit Operations
    
    @discardableResult
    func awardCredits(amount: Int, habitID: UUID, habitName: String) -> (success: Bool, creditsAwarded: Int) {
        guard amount > 0 else {
            return (false, 0)
        }
        
        checkAndResetDaily()
        
        let currentDaily = creditsEarnedToday
        let remainingDailyCapacity = Constants.dailyCreditCap - currentDaily
        
        // Cap credits if exceeds daily limit
        let creditsToAward = min(amount, remainingDailyCapacity)
        
        guard creditsToAward > 0 else {
            // Daily cap reached
            return (false, 0)
        }
        
        // Update balance
        let newBalance = currentBalance + creditsToAward
        updateBalance(newBalance)
        
        // Update daily earned
        let newDailyEarned = currentDaily + creditsToAward
        userDefaults.set(newDailyEarned, forKey: Constants.dailyEarnedKey)
        
        // Log transaction
        logTransaction(
            amount: creditsToAward,
            type: "earned",
            relatedID: habitID.uuidString,
            relatedName: habitName,
            balanceAfter: newBalance
        )
        
        return (true, creditsToAward)
    }
    
    @discardableResult
    func spendCredits(amount: Int, appID: String, appName: String) -> Bool {
        guard amount > 0 else { return false }
        
        let balance = currentBalance
        guard balance >= amount else {
            // Insufficient balance
            return false
        }
        
        let newBalance = balance - amount
        updateBalance(newBalance)
        
        // Log transaction
        logTransaction(
            amount: -amount,
            type: "spent",
            relatedID: appID,
            relatedName: appName,
            balanceAfter: newBalance
        )
        
        return true
    }
    
    // MARK: - Transaction Logging
    
    private func logTransaction(amount: Int, type: String, relatedID: String, relatedName: String, balanceAfter: Int) {
        let transaction = CreditTransaction(context: context)
        transaction.id = UUID()
        transaction.amount = Int32(amount)
        transaction.type = type
        transaction.relatedEntityID = relatedID
        transaction.relatedEntityName = relatedName
        transaction.timestamp = Date()
        transaction.balanceAfter = Int32(balanceAfter)
        
        CoreDataStack.shared.saveContext()
    }
    
    func fetchRecentTransactions(limit: Int) -> [CreditTransaction] {
        let fetchRequest: NSFetchRequest<CreditTransaction> = CreditTransaction.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        fetchRequest.fetchLimit = limit
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            Logger.shared.error("Failed to fetch transactions: \(error)")
            return []
        }
    }
    
    func fetchTransactions(from startDate: Date, to endDate: Date) -> [CreditTransaction] {
        let fetchRequest: NSFetchRequest<CreditTransaction> = CreditTransaction.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "timestamp >= %@ AND timestamp <= %@",
            startDate as NSDate,
            endDate as NSDate
        )
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            Logger.shared.error("Failed to fetch transactions: \(error)")
            return []
        }
    }
    
    // MARK: - Daily Reset
    
    func resetDailyCredits() {
        userDefaults.set(0, forKey: Constants.dailyEarnedKey)
        userDefaults.set(Date(), forKey: Constants.lastResetDateKey)
    }
    
    private func checkAndResetDaily() {
        let calendar = Calendar.current
        let now = Date()
        
        if let lastReset = userDefaults.object(forKey: Constants.lastResetDateKey) as? Date {
            // Check if it's a new day
            if !calendar.isDate(lastReset, inSameDayAs: now) {
                resetDailyCredits()
            }
        } else {
            // First time - initialize reset date
            resetDailyCredits()
        }
    }
}
```

**Test Step 1**: Create basic tests to verify protocol conformance

---

### Phase 2: Unit Tests (6 hours)

#### Step 2.1: Create Test File
**File**: `FocusCoreTests/Services/CreditEngineTests.swift`

Create comprehensive tests covering:

1. **Balance Tests** (3 tests)
   - Initial balance is zero
   - Balance persists across instances
   - Balance updates correctly

2. **Credit Calculation Tests** (7 tests)
   - Base value calculation (no streak)
   - 5-day streak bonus (+10%)
   - 10-day streak bonus (+20%)
   - 30-day streak bonus (+50%)
   - Edge case: 0 base value
   - Edge case: negative base value
   - Edge case: very high streak

3. **Award Credits Tests** (6 tests)
   - Award credits successfully
   - Award credits updates balance
   - Award credits logs transaction
   - Award credits respects daily cap
   - Award credits when at cap returns 0
   - Award credits partial amount when near cap

4. **Spend Credits Tests** (5 tests)
   - Spend credits successfully
   - Spend credits updates balance
   - Spend credits logs transaction
   - Cannot spend more than balance
   - Cannot spend negative amount

5. **Transaction History Tests** (4 tests)
   - Fetch recent transactions
   - Fetch transactions with limit
   - Fetch transactions in date range
   - Transactions sorted by timestamp

6. **Daily Reset Tests** (5 tests)
   - Daily credits reset at midnight
   - Reset doesn't affect balance
   - Reset clears daily earned counter
   - Multiple resets in same day don't duplicate
   - Reset updates last reset date

**Total**: 30+ tests for ≥95% coverage

#### Step 2.2: Test Implementation Template

```swift
import XCTest
import CoreData
@testable import FocusCore

final class CreditEngineTests: XCTestCase {
    
    var sut: CreditEngine!
    var testContext: NSManagedObjectContext!
    var testDefaults: UserDefaults!
    
    override func setUp() {
        super.setUp()
        
        // Use test UserDefaults
        testDefaults = UserDefaults(suiteName: "CreditEngineTests")!
        testDefaults.removePersistentDomain(forName: "CreditEngineTests")
        
        // Use in-memory CoreData
        testContext = CoreDataStack.shared.viewContext
        
        // Create SUT with test dependencies
        sut = CreditEngine(userDefaults: testDefaults, context: testContext)
    }
    
    override func tearDown() {
        // Clean up test data
        deleteAllEntities(from: testContext)
        testDefaults.removePersistentDomain(forName: "CreditEngineTests")
        
        sut = nil
        testContext = nil
        testDefaults = nil
        
        super.tearDown()
    }
    
    // Test methods here...
}
```

---

### Phase 3: Integration & Documentation (4 hours)

#### Step 3.1: Integration with HabitRepository
Update `HabitRepository.completeHabit()` to use CreditEngine:

```swift
func completeHabit(_ habit: Habit, photoProof: Data?, creditsEarned: Int) -> Result<HabitLog, Error> {
    // ... existing code ...
    
    // Award credits using CreditEngine
    let credits = CreditEngine.shared.calculateCredits(
        baseValue: Int(habit.creditValue),
        streak: Int(habit.currentStreak)
    )
    
    let (success, awarded) = CreditEngine.shared.awardCredits(
        amount: credits,
        habitID: habit.id!,
        habitName: habit.name!
    )
    
    if success {
        log.creditsEarned = Int32(awarded)
    }
    
    // ... rest of code ...
}
```

#### Step 3.2: Create Service Documentation
**File**: `Core/Services/README.md`

Document:
- CreditEngine architecture
- Credit calculation formulas
- Daily cap behavior
- Transaction logging
- Testing strategy

#### Step 3.3: Update PROGRESS.md
Mark Day 6-7 as complete with:
- Implementation summary
- Test results
- Code coverage
- Integration status

---

## ✅ Definition of Done

- [x] CreditEngineProtocol defined
- [x] CreditEngine implemented with all methods
- [x] 30+ unit tests written and passing
- [x] Test coverage ≥95%
- [x] Integration with HabitRepository complete
- [x] Documentation updated
- [x] No compiler warnings
- [x] No SwiftLint violations
- [x] All tests pass on first run

---

## 📊 Expected Metrics

### Files to Create
- `Core/Services/CreditEngineProtocol.swift` (~60 lines)
- `Core/Services/CreditEngine.swift` (~200 lines)
- `Core/Services/README.md` (~100 lines)
- `FocusCoreTests/Services/CreditEngineTests.swift` (~500 lines)

### Test Coverage Goal
- **Target**: ≥95% for CreditEngine
- **Tests**: 30+ comprehensive unit tests
- **Edge Cases**: All boundary conditions covered

### Code Quality
- 0 compiler warnings
- 0 SwiftLint violations
- All tests green on first run

---

## 🎯 Quick Start Checklist

When you start Day 6-7, follow these steps in order:

1. [ ] Create `Core/Services/` directory
2. [ ] Create CreditEngineProtocol.swift
3. [ ] Create CreditEngine.swift
4. [ ] Build to verify compilation
5. [ ] Create `FocusCoreTests/Services/` directory
6. [ ] Create CreditEngineTests.swift
7. [ ] Write balance tests (3 tests)
8. [ ] Write calculation tests (7 tests)
9. [ ] Write award tests (6 tests)
10. [ ] Write spend tests (5 tests)
11. [ ] Write transaction tests (4 tests)
12. [ ] Write reset tests (5 tests)
13. [ ] Run all tests (⌘+U)
14. [ ] Verify ≥95% coverage
15. [ ] Update HabitRepository integration
16. [ ] Write integration tests
17. [ ] Create Core/Services/README.md
18. [ ] Update PROGRESS.md
19. [ ] Update README.md

---

## 💡 Key Decisions

### Why Singleton?
CreditEngine uses shared state (balance, daily cap) that must be consistent app-wide.

### Why UserDefaults + CoreData?
- **UserDefaults**: Fast access to current balance and daily counters
- **CoreData**: Permanent transaction history for analytics

### Why Daily Cap?
Prevents credit exploitation and encourages balanced habit completion.

### Why Streak Bonuses?
Incentivizes habit consistency and long-term engagement.

---

## 🚨 Common Pitfalls to Avoid

1. **Don't forget daily reset check** - Call `checkAndResetDaily()` before accessing daily counter
2. **Don't allow negative credits** - Validate amounts before operations
3. **Don't exceed daily cap** - Always check remaining capacity
4. **Don't skip transaction logging** - Every operation must be logged
5. **Don't forget test cleanup** - Remove UserDefaults domain in tearDown
6. **Don't hardcode dependencies** - Use dependency injection for testability

---

## 📖 Reference Materials

### Formulas
```
Final Credits = Base Value × Streak Multiplier
Streak Multiplier = 1.0 (0-4 days)
                  = 1.1 (5-9 days)
                  = 1.2 (10-29 days)
                  = 1.5 (30+ days)

Daily Cap = 100 credits
Remaining Capacity = Daily Cap - Credits Earned Today
Credits Awarded = min(Calculated Credits, Remaining Capacity)
```

### Test Pattern
```swift
// Given
let baseValue = 50
let streak = 10

// When
let result = sut.calculateCredits(baseValue: baseValue, streak: streak)

// Then
XCTAssertEqual(result, 60) // 50 × 1.2 = 60
```

---

**Ready to Start?** Follow the checklist and build the CreditEngine! 🚀

**Estimated Time**: 12 hours (2h setup + 6h tests + 4h integration/docs)

**Success**: All tests green, ≥95% coverage, integration complete!  
**Status**: Ready to implement data layer

---

## ✅ Pre-Session Checklist

Before starting Day 3-4, ensure:

- [ ] Xcode is open with FocusCore project loaded
- [ ] All files from Day 1-2 compile successfully
- [ ] Read `Docs/DataModel.md` to understand schema
- [ ] Have `Docs/DevelopmentPlan.md` open for reference
- [ ] Git status is clean (all Day 1-2 work committed)

---

## 🎯 Day 3-4 Goals (Next 12 Hours)

### Primary Objective
Create complete CoreData model with 8 entities and all relationships.

### Success Criteria
- [x] `.xcdatamodeld` file exists in project
- [x] All 8 entities defined with correct attributes
- [x] All relationships configured properly
- [x] Delete rules set appropriately
- [x] NSManagedObject subclasses generated
- [x] `CoreDataStack.swift` implemented
- [x] 10+ unit tests written and passing

---

## 📋 Step-by-Step Implementation Plan

### Step 1: Create CoreData Model File (30 min)
**In Xcode**:
1. File → New → File → Data Model
2. Name: `FocusCore.xcdatamodeld`
3. Location: `/Core/Data/Models/`
4. Target: FocusCore

**Verification**:
- File appears in Project Navigator
- Opens in CoreData Model Editor

---

### Step 2: Add First Entity - UserProfile (1 hour)

**Attributes** (from DataModel.md):
```
id: UUID (required)
name: String (required)
createdAt: Date (required)
totalCreditsEarned: Int64 (default: 0)
totalCreditsSpent: Int64 (default: 0)
longestStreak: Int16 (default: 0)
currentTheme: String (default: "system")
notificationsEnabled: Bool (default: true)
```

**Indexes**:
- `id` (primary key)

**In CoreData Editor**:
1. Click "Add Entity" button
2. Name: `UserProfile`
3. Add each attribute with correct type
4. Set default values in Data Model Inspector
5. Check "Optional" only for optional fields

---

### Step 3: Add Habit Entity (1 hour)

**Attributes**:
```
id: UUID (required)
name: String (required)
habitDescription: String (optional)
frequency: String (required) // "daily", "weekly", "custom"
creditValue: Int16 (required, 1-50)
iconName: String (required, default: "star.fill")
colorHex: String (required, default: "#007AFF")
requiresPhotoProof: Bool (default: false)
isActive: Bool (default: true)
currentStreak: Int16 (default: 0)
longestStreak: Int16 (default: 0)
totalCompletions: Int32 (default: 0)
createdAt: Date (required)
lastCompletedAt: Date (optional)
```

**Indexes**:
- `id`
- `lastCompletedAt`
- `isActive`

**Relationships** (add after all entities created):
- `logs` → HabitLog (one-to-many, cascade delete)

---

### Step 4: Add HabitLog Entity (30 min)

**Attributes**:
```
id: UUID (required)
completedAt: Date (required)
creditsEarned: Int16 (required)
photoProof: Data (optional) // Encrypted photo
streakAtCompletion: Int16 (default: 0)
```

**Relationships**:
- `habit` → Habit (many-to-one, nullify on delete)

---

### Step 5: Add FocusSession Entity (1 hour)

**Attributes**:
```
id: UUID (required)
appID: String (required) // e.g., "com.instagram.app"
appName: String (required)
startedAt: Date (required)
expiresAt: Date (required)
duration: Int32 (required) // seconds
creditsSpent: Int16 (required)
wasReflected: Bool (default: false) // True if user chose "Reflect & Exit"
endedEarly: Bool (default: false)
```

**Indexes**:
- `expiresAt`
- `startedAt`

---

### Step 6: Add AppBlockRule Entity (45 min)

**Attributes**:
```
id: UUID (required)
appID: String (required)
appName: String (required)
iconData: Data (optional)
isBlocked: Bool (default: true)
unlockCost5Min: Int16 (default: 3)
unlockCost15Min: Int16 (default: 8)
unlockCost30Min: Int16 (default: 15)
```

**Indexes**:
- `appID` (unique)

---

### Step 7: Add MoodEntry Entity (45 min)

**Attributes**:
```
id: UUID (required)
date: Date (required)
moodRating: Int16 (required, 1-5)
screenTimeMinutes: Int32 (optional)
energyLevel: Int16 (optional, 1-5)
notes: String (optional)
tags: String (optional) // JSON array
aiGeneratedInsight: String (optional)
```

**Indexes**:
- `date`

---

### Step 8: Add CreditTransaction Entity (45 min)

**Attributes**:
```
id: UUID (required)
amount: Int16 (required) // Positive = earned, negative = spent
type: String (required) // "earned", "spent", "bonus"
source: String (optional) // "habit_completion", "unlock_purchase", "reflect_bonus"
timestamp: Date (required)
balanceAfter: Int32 (required)
metadata: String (optional) // JSON
relatedHabitID: UUID (optional)
relatedSessionID: UUID (optional)
```

**Indexes**:
- `timestamp`
- `type`

---

### Step 9: Add FocusModeSchedule Entity (45 min)

**Attributes**:
```
id: UUID (required)
name: String (required) // e.g., "Work Hours"
startTime: Date (required) // Time only (ignore date component)
endTime: Date (required)
daysOfWeek: String (required) // JSON array [1,2,3,4,5] (Mon-Fri)
isActive: Bool (default: true)
autoDismissInterventions: Bool (default: false)
```

---

### Step 10: Configure All Relationships (1 hour)

**UserProfile Relationships**:
- None (user profile is standalone, queries use predicates)

**Habit ↔ HabitLog**:
```
Habit.logs → HabitLog (one-to-many)
  - Delete Rule: Cascade
  - Inverse: HabitLog.habit

HabitLog.habit → Habit (many-to-one)
  - Delete Rule: Nullify
  - Inverse: Habit.logs
```

**Other Entities**: Standalone (no direct relationships)

**Verification**:
- Open Graph view in CoreData Editor
- Verify all relationships show correctly
- Check delete rules are set

---

### Step 11: Generate NSManagedObject Subclasses (30 min)

**In Xcode**:
1. Select `.xcdatamodeld` file
2. Editor → Create NSManagedObject Subclass
3. Select all 8 entities
4. Save to: `/Core/Data/Models/Generated/`
5. Target: FocusCore

**Expected Output**:
```
UserProfile+CoreDataClass.swift
UserProfile+CoreDataProperties.swift
Habit+CoreDataClass.swift
Habit+CoreDataProperties.swift
... (16 files total)
```

**Update Codegen Setting**:
- Select each entity in Model Editor
- Data Model Inspector → Codegen: "Category/Extension"

---

### Step 12: Implement CoreDataStack.swift (2 hours)

**Location**: `/Core/Data/CoreDataStack.swift`

**Implementation** (from TechnicalDesign.md):
```swift
import CoreData
import Combine

final class CoreDataStack {
    static let shared = CoreDataStack()
    
    let persistentContainer: NSPersistentContainer
    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    private init() {
        persistentContainer = NSPersistentContainer(name: "FocusCore")
        
        // Configure for testing
        #if DEBUG
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            persistentContainer.persistentStoreDescriptions = [description]
        }
        #endif
        
        persistentContainer.loadPersistentStores { description, error in
            if let error = error {
                Logger.error("CoreData failed to load: \(error)", category: "Data")
                fatalError("CoreData store failed to load: \(error)")
            }
            Logger.info("CoreData loaded successfully", category: "Data")
        }
        
        viewContext.automaticallyMergesChangesFromParent = true
        viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    func saveContext() {
        guard viewContext.hasChanges else { return }
        
        do {
            try viewContext.save()
            Logger.debug("Context saved successfully", category: "Data")
        } catch {
            Logger.error("Failed to save context: \(error)", category: "Data")
        }
    }
    
    func newBackgroundContext() -> NSManagedObjectContext {
        let context = persistentContainer.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }
}
```

**Key Features**:
- Singleton pattern
- In-memory store for testing
- Automatic merge from parent
- Background context support

---

### Step 13: Write Unit Tests (2 hours)

**Create**: `/FocusCoreTests/Data/CoreDataStackTests.swift`

**Test Cases**:
```swift
import XCTest
@testable import FocusCore
import CoreData

final class CoreDataStackTests: XCTestCase {
    var sut: CoreDataStack!
    
    override func setUp() {
        super.setUp()
        sut = CoreDataStack.shared
    }
    
    func testPersistentContainer_Loads() {
        XCTAssertNotNil(sut.persistentContainer)
    }
    
    func testViewContext_IsAvailable() {
        XCTAssertNotNil(sut.viewContext)
    }
    
    func testSaveContext_WithNoChanges_DoesNotThrow() {
        XCTAssertNoThrow(sut.saveContext())
    }
    
    func testCreateUserProfile_SavesSuccessfully() {
        let context = sut.viewContext
        let profile = UserProfile(context: context)
        profile.id = UUID()
        profile.name = "Test User"
        profile.createdAt = Date()
        
        XCTAssertNoThrow(try context.save())
    }
    
    func testCreateHabit_SavesSuccessfully() {
        let context = sut.viewContext
        let habit = Habit(context: context)
        habit.id = UUID()
        habit.name = "Morning Run"
        habit.frequency = "daily"
        habit.creditValue = 10
        habit.createdAt = Date()
        
        XCTAssertNoThrow(try context.save())
    }
    
    func testHabitLogRelationship_CascadeDelete() {
        let context = sut.viewContext
        
        // Create habit
        let habit = Habit(context: context)
        habit.id = UUID()
        habit.name = "Test"
        habit.frequency = "daily"
        habit.creditValue = 5
        habit.createdAt = Date()
        
        // Create log
        let log = HabitLog(context: context)
        log.id = UUID()
        log.completedAt = Date()
        log.creditsEarned = 5
        log.habit = habit
        
        try! context.save()
        
        // Delete habit
        context.delete(habit)
        try! context.save()
        
        // Verify log was deleted (cascade)
        let request: NSFetchRequest<HabitLog> = HabitLog.fetchRequest()
        let logs = try! context.fetch(request)
        XCTAssertEqual(logs.count, 0)
    }
    
    func testNewBackgroundContext_CreatesNewContext() {
        let bgContext = sut.newBackgroundContext()
        XCTAssertNotEqual(bgContext, sut.viewContext)
        XCTAssertEqual(bgContext.parent, nil) // Background contexts have no parent
    }
    
    // Add 2 more tests for remaining entities...
}
```

**Run Tests**:
```bash
# In terminal
xcodebuild test -scheme FocusCore -destination 'platform=iOS Simulator,name=iPhone 15'
```

---

## 🎯 Session Checklist

At the end of Day 3-4:

- [ ] All 8 entities exist in `.xcdatamodeld`
- [ ] All attributes have correct types
- [ ] All relationships configured
- [ ] NSManagedObject files generated
- [ ] `CoreDataStack.swift` compiles
- [ ] 10+ unit tests written
- [ ] All tests pass
- [ ] Code committed to Git

**Expected Output**:
- 16 generated files (2 per entity)
- 1 CoreDataStack.swift
- 1 CoreDataStackTests.swift
- ~500 lines of code
- 100% test pass rate

---

## 🚨 Common Pitfalls

### Issue: "Entity not found"
**Solution**: Ensure entity name matches exactly (case-sensitive)

### Issue: "Relationship inverse not set"
**Solution**: Always set inverse relationship in CoreData Editor

### Issue: "Tests fail - store not loaded"
**Solution**: Check in-memory store is configured for tests

### Issue: "Can't generate subclasses"
**Solution**: Set Codegen to "Category/Extension" for each entity

---

## 📚 Reference Documents

Keep these open while working:

1. **DataModel.md** - Complete schema specification
2. **DevelopmentPlan.md** - Day 3-4 detailed tasks
3. **TechnicalDesign.md** - CoreDataStack implementation
4. **PROGRESS.md** - Track your progress

---

## 🎉 After Completion

When Day 3-4 is done:

1. Update `PROGRESS.md` with completion status
2. Commit all changes to Git:
   ```bash
   git add .
   git commit -m "feat: implement CoreData schema with 8 entities"
   ```
3. Update README.md progress (2.99% → 8.96%)
4. Prepare for Day 5: Repository Layer

---

## ⏭️ Next: Day 5 Preview

**Goal**: Implement Repository Pattern

**What to build**:
- `HabitRepository.swift` with CRUD operations
- `FocusSessionRepository.swift`
- `MoodRepository.swift`
- Protocol definitions
- 15+ unit tests

**Estimated Time**: 8 hours

---

**Ready to Code!** 🚀

Open Xcode and start with Step 1: Create CoreData Model File
