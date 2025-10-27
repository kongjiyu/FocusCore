# Quick Test Reference

## Running Tests

### Run All Tests
```
⌘ + U
```

### Run Specific Test File
Click the ◇ diamond icon next to:
- `final class CoreDataStackTests`
- `final class HabitRepositoryTests`
- `final class FocusSessionRepositoryTests`
- `final class MoodRepositoryTests`

### Run Single Test
Click the ◇ diamond icon next to any `func test...()` method

## Expected Results

✅ **71 tests should pass**  
⏱️ **Execution time**: 2-5 seconds  
📊 **Coverage**: ≥80% for data layer

## Test Breakdown

| File | Tests | Focus Area |
|------|-------|------------|
| CoreDataStackTests | 10 | Persistence layer |
| HabitRepositoryTests | 24 | Habit CRUD & completion |
| FocusSessionRepositoryTests | 18 | Session management |
| MoodRepositoryTests | 19 | Mood tracking & trends |
| **TOTAL** | **71** | **Data layer** |

## Viewing Code Coverage

1. Run tests with coverage: ⌘ + U
2. Show Report Navigator: ⌘ + 9
3. Click latest test run
4. Click "Coverage" tab
5. Should see ≥80% for:
   - CoreDataStack.swift
   - HabitRepository.swift
   - FocusSessionRepository.swift
   - MoodRepository.swift

## Common Test Commands

### In Xcode
- **Run all tests**: ⌘ + U
- **Run last test**: ⌘ + Control + Option + G
- **Show test navigator**: ⌘ + 6
- **Show report navigator**: ⌘ + 9

### Via Terminal (if needed)
```bash
# Navigate to project
cd "/path/to/FocusCore"

# Run tests (requires full Xcode)
xcodebuild test -scheme FocusCore \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -enableCodeCoverage YES
```

## Troubleshooting

### Tests not showing up?
✅ Make sure test target is added to project  
✅ Check FocusCoreTests/README.md for setup steps

### Tests failing?
✅ Check that in-memory CoreData is being used  
✅ Verify all repository files are in main target  
✅ Clean build folder: ⌘ + Shift + K

### Coverage not 80%+?
✅ This is expected - coverage shows what's tested  
✅ Data layer should be ≥80%  
✅ UI/other files won't have coverage yet

## Next Steps After Tests Pass

1. ✅ Celebrate - 71 tests passing! 🎉
2. Review code coverage report
3. Ready for Day 6: CreditEngine
4. Keep running tests as you add features

---

**Remember**: Tests should always pass before moving to next feature!
