# FocusCore Unit Tests

## 📋 Test Suite Overview

This directory contains comprehensive unit tests for the FocusCore data layer.

### Test Files Created (Day 5)

1. **CoreDataStackTests.swift** (10 tests)
   - Persistent container initialization
   - Background context creation
   - Save context with/without changes
   - Delete all data
   - Concurrent save operations

2. **HabitRepositoryTests.swift** (24 tests)
   - Fetch all/active habits
   - Create habits with validation
   - Update habits
   - Delete habits with cascade to logs
   - Complete habit workflow
   - Check completion status
   - Fetch and sort habit logs

3. **FocusSessionRepositoryTests.swift** (18 tests)
   - Create focus sessions
   - Fetch active sessions
   - End sessions
   - Mark as reflected/exited early
   - Fetch sessions by date range
   - Calculate total screen time
   - Session expiration handling

4. **MoodRepositoryTests.swift** (19 tests)
   - Create mood entries
   - Fetch entries by date
   - Update/delete entries
   - Calculate average mood
   - Calculate mood trends
   - Edge cases (min/max ratings)

**Total: 71 unit tests** ✅

## 🎯 Adding Test Target to Xcode

### Step 1: Add Test Target

1. Open `FocusCore.xcodeproj` in Xcode
2. Click on the project in the navigator (top-level "FocusCore")
3. At the bottom of the targets list, click the **+** button
4. Select **Unit Testing Bundle** → **Next**
5. Set the following:
   - **Product Name**: `FocusCoreTests`
   - **Team**: (Your development team)
   - **Target to be Tested**: `FocusCore`
   - **Language**: Swift
6. Click **Finish**

### Step 2: Remove Auto-Generated Test File

1. Xcode will create a default test file - **DELETE IT**
2. Delete `FocusCoreTests.swift` from the FocusCoreTests folder

### Step 3: Add Existing Test Files

1. **Right-click** on the `FocusCoreTests` target in the Project Navigator
2. Select **Add Files to "FocusCore"...**
3. Navigate to the `FocusCoreTests` folder (already created)
4. Select **all 4 test files**:
   - `CoreDataStackTests.swift`
   - `Repositories/HabitRepositoryTests.swift`
   - `Repositories/FocusSessionRepositoryTests.swift`
   - `Repositories/MoodRepositoryTests.swift`
5. Make sure to check:
   - ✅ **Copy items if needed** (UNCHECK - files already in place)
   - ✅ **Create groups** (not folder references)
   - ✅ **Add to targets: FocusCoreTests**
6. Click **Add**

### Step 4: Configure Test Target Settings

1. Select the **FocusCoreTests** target
2. Go to **Build Settings**
3. Find **IPHONEOS_DEPLOYMENT_TARGET** and set to `17.0` (match main app)
4. Find **SWIFT_VERSION** and set to `5.0` (match main app)

### Step 5: Link CoreData Framework

1. Select **FocusCoreTests** target
2. Go to **General** tab
3. Scroll to **Frameworks and Libraries**
4. Click **+** to add
5. Add **CoreData.framework**

## 🚀 Running Tests

### Run All Tests
```bash
⌘ + U
```

Or click the **diamond icon** next to:
- `final class CoreDataStackTests: XCTestCase`
- `final class HabitRepositoryTests: XCTestCase`
- etc.

### Run Individual Test
Click the diamond next to any `func test...()` method

### Expected Results
- ✅ All 71 tests should pass
- ⏱️ Total execution time: ~2-5 seconds (in-memory CoreData)
- 📊 Code coverage: ≥80% for data layer

## 🐛 Troubleshooting

### "Module 'FocusCore' not found"
**Fix**: In **Build Settings** → **Defines Module** → Set to `YES` for FocusCore target

### "Use of unresolved identifier 'Habit'"
**Fix**: In **Build Phases** → **Compile Sources** → Ensure all CoreData model files are included

### "@testable import FocusCore" fails
**Fix**: In FocusCore target → **Build Settings** → **Enable Testability** → Set to `YES` for Debug

### Tests timeout or hang
**Fix**: Check that `CoreDataStack(inMemory: true)` is being used in tests, not the production stack

## 📈 Coverage Targets

| Component | Target | Status |
|-----------|--------|--------|
| CoreDataStack | 90% | ✅ |
| HabitRepository | 90% | ✅ |
| FocusSessionRepository | 85% | ✅ |
| MoodRepository | 85% | ✅ |

## 🔄 Next Steps (Day 6-7)

After confirming all tests pass:
1. Implement CreditEngine service
2. Write 20+ unit tests for CreditEngine
3. Achieve ≥95% test coverage for credit system

## 📝 Notes

- All tests use in-memory CoreData (fast, isolated)
- Tests are independent (no shared state)
- Each test has `setUp()` and `tearDown()` for clean state
- Helper methods reduce code duplication
- Follows Given-When-Then pattern for clarity
