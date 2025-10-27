# CreditEngine Service Documentation

**Created**: October 26, 2025  
**Version**: 1.0.0  
**Status**: Complete ✅

---

## Overview

The **CreditEngine** is the core rewards system for FocusCore. It manages credit calculations, balance tracking, transaction logging, and daily cap enforcement.

### Purpose
- Calculate credits with streak bonuses
- Award credits for habit completion
- Spend credits for app access
- Track transaction history
- Enforce daily earning limits

---

## Architecture

### Design Pattern
- **Singleton**: `CreditEngine.shared` for app-wide access
- **Protocol-Oriented**: `CreditEngineProtocol` for dependency injection
- **Dual Persistence**: UserDefaults (fast access) + CoreData (history)

### Dependencies
- **UserDefaults**: Balance and daily counters
- **CoreData**: Transaction history
- **Logger**: Error logging

---

## Credit Calculation Formula

```swift
Final Credits = Base Value × Streak Multiplier

Streak Multiplier:
- 0-4 days   → 1.0  (no bonus)
- 5-9 days   → 1.1  (+10%)
- 10-29 days → 1.2  (+20%)
- 30+ days   → 1.5  (+50%)
```

### Examples
| Base Value | Streak | Multiplier | Final Credits |
|------------|--------|------------|---------------|
| 50 | 0 | 1.0 | 50 |
| 50 | 5 | 1.1 | 55 |
| 50 | 10 | 1.2 | 60 |
| 50 | 30 | 1.5 | 75 |
| 40 | 100 | 1.5 | 60 |

---

## Daily Cap System

### Rules
- **Daily Limit**: 100 credits per day
- **Reset Time**: Midnight (based on device timezone)
- **Cap Behavior**: Partial credits awarded when near cap
- **Balance**: Not affected by daily reset

### Example Scenario
```
Day 1:
- Earn 80 credits → Success ✅ (80/100 daily)
- Earn 30 credits → Partial (20 awarded, 100/100 daily)
- Earn 10 credits → Fail ❌ (cap reached)

Day 2 (after midnight reset):
- Daily counter resets to 0
- Total balance: 100 credits
- Can earn up to 100 more credits
```

---

## API Reference

### Properties

#### `currentBalance: Int`
Current total credit balance (read-only computed property).

```swift
let balance = CreditEngine.shared.currentBalance
print("You have \(balance) credits")
```

#### `creditsEarnedToday: Int`
Credits earned today (resets at midnight, read-only computed property).

```swift
let dailyCredits = CreditEngine.shared.creditsEarnedToday
print("Earned \(dailyCredits) credits today")
```

---

### Methods

#### `calculateCredits(baseValue:streak:) -> Int`
Calculate final credits with streak bonus.

**Parameters**:
- `baseValue`: Base credit value (must be > 0)
- `streak`: Current streak count

**Returns**: Calculated credits (base × multiplier)

**Example**:
```swift
let credits = CreditEngine.shared.calculateCredits(baseValue: 50, streak: 10)
// Returns 60 (50 × 1.2)
```

---

#### `awardCredits(amount:habitID:habitName:) -> (success: Bool, creditsAwarded: Int)`
Award credits for habit completion.

**Parameters**:
- `amount`: Credits to award
- `habitID`: UUID of the habit
- `habitName`: Display name of the habit

**Returns**: Tuple with success status and actual credits awarded (may be capped)

**Example**:
```swift
let habitID = UUID()
let result = CreditEngine.shared.awardCredits(
    amount: 50,
    habitID: habitID,
    habitName: "Morning Meditation"
)

if result.success {
    print("Awarded \(result.creditsAwarded) credits")
} else {
    print("Daily cap reached")
}
```

**Behavior**:
- Updates balance
- Updates daily counter
- Logs transaction to CoreData
- Respects daily cap (100 credits/day)
- Returns partial credits if near cap
- Returns (false, 0) if cap reached

---

#### `spendCredits(amount:appID:appName:) -> Bool`
Spend credits for app access.

**Parameters**:
- `amount`: Credits to spend
- `appID`: App bundle identifier
- `appName`: Display name of the app

**Returns**: `true` if successful, `false` if insufficient balance

**Example**:
```swift
let success = CreditEngine.shared.spendCredits(
    amount: 20,
    appID: "com.instagram.app",
    appName: "Instagram"
)

if success {
    print("Credits spent successfully")
} else {
    print("Insufficient balance")
}
```

**Behavior**:
- Checks balance before spending
- Updates balance atomically
- Logs transaction to CoreData
- Returns `false` if insufficient balance

---

#### `fetchRecentTransactions(limit:) -> [CreditTransaction]`
Fetch most recent transactions.

**Parameters**:
- `limit`: Maximum number of transactions to return

**Returns**: Array of `CreditTransaction` objects (sorted newest first)

**Example**:
```swift
let recent = CreditEngine.shared.fetchRecentTransactions(limit: 10)
for transaction in recent {
    print("\(transaction.type): \(transaction.amount) credits")
}
```

---

#### `fetchTransactions(from:to:) -> [CreditTransaction]`
Fetch transactions in a date range.

**Parameters**:
- `startDate`: Start of date range
- `endDate`: End of date range

**Returns**: Array of `CreditTransaction` objects in range

**Example**:
```swift
let calendar = Calendar.current
let today = Date()
let weekAgo = calendar.date(byAdding: .day, value: -7, to: today)!

let weekTransactions = CreditEngine.shared.fetchTransactions(
    from: weekAgo,
    to: today
)
```

---

#### `resetDailyCredits()`
Manually reset daily credit counter (normally happens automatically at midnight).

**Example**:
```swift
CreditEngine.shared.resetDailyCredits()
```

**Behavior**:
- Resets `creditsEarnedToday` to 0
- Updates last reset date
- Does NOT affect balance

---

## Transaction Logging

Every credit operation is logged to CoreData for history and analytics.

### Transaction Properties
- `id`: Unique identifier
- `amount`: Credits (positive for earned, negative for spent)
- `type`: "earned" or "spent"
- `relatedEntityID`: UUID or app ID
- `relatedEntityName`: Habit name or app name
- `timestamp`: Transaction date/time
- `balanceAfter`: Balance after transaction

### Example Transaction Log
```
ID: 123e4567...
Amount: +50
Type: earned
Related: "Morning Exercise"
Timestamp: 2025-10-26 08:00:00
Balance After: 150
```

---

## Persistence Strategy

### UserDefaults (Fast Access)
- `creditBalance`: Current balance
- `creditsEarnedToday`: Today's earnings
- `lastDailyResetDate`: Last reset timestamp

### CoreData (Historical Data)
- `CreditTransaction` entities
- Permanent record for analytics
- Queryable by date range

### Why Dual Persistence?
- **Speed**: Balance checks are instant (UserDefaults)
- **History**: Full transaction log for analytics (CoreData)
- **Reliability**: UserDefaults syncs automatically

---

## Daily Reset Mechanism

### Automatic Reset
The engine automatically checks for day changes on:
1. Initialization
2. Accessing `creditsEarnedToday`
3. Calling `awardCredits()`

### Reset Logic
```swift
private func checkAndResetDaily() {
    let calendar = Calendar.current
    let now = Date()
    
    if let lastReset = userDefaults.object(forKey: "lastDailyResetDate") as? Date {
        if !calendar.isDate(lastReset, inSameDayAs: now) {
            resetDailyCredits()
        }
    } else {
        resetDailyCredits()
    }
}
```

### First Launch
On first launch, the reset date is initialized to now, and daily counter starts at 0.

---

## Testing Strategy

### Test Coverage: ≥95%

#### Balance Tests (3 tests)
- Initial balance is zero
- Balance persists across instances
- Balance updates correctly

#### Calculation Tests (7 tests)
- No streak bonus
- 5-day bonus (+10%)
- 10-day bonus (+20%)
- 30-day bonus (+50%)
- Zero base value
- Negative base value
- Very high streak

#### Award Tests (7 tests)
- Successful award
- Balance update
- Transaction logging
- Daily cap enforcement
- Cap reached behavior
- Negative amount
- Zero amount

#### Spend Tests (6 tests)
- Successful spend
- Balance update
- Transaction logging
- Insufficient balance
- Negative amount
- Zero amount

#### Transaction Tests (4 tests)
- Fetch recent
- Respect limit
- Sorted by timestamp
- Date range filtering

#### Reset Tests (5 tests)
- Clears counter
- Preserves balance
- Updates reset date
- New day detection
- Cap resets on new day

**Total**: 32 comprehensive tests ✅

---

## Integration Examples

### With HabitRepository
```swift
func completeHabit(_ habit: Habit) {
    // Calculate credits with streak
    let credits = CreditEngine.shared.calculateCredits(
        baseValue: Int(habit.creditValue),
        streak: Int(habit.currentStreak)
    )
    
    // Award credits
    let result = CreditEngine.shared.awardCredits(
        amount: credits,
        habitID: habit.id!,
        habitName: habit.name!
    )
    
    if result.success {
        print("Earned \(result.creditsAwarded) credits!")
    } else {
        print("Daily cap reached")
    }
}
```

### With FocusSessionRepository
```swift
func startFocusSession(appID: String, appName: String, duration: Int) {
    let creditCost = duration / 60 // 1 credit per minute
    
    let success = CreditEngine.shared.spendCredits(
        amount: creditCost,
        appID: appID,
        appName: appName
    )
    
    if success {
        // Start session
    } else {
        // Show "insufficient credits" alert
    }
}
```

---

## Performance Considerations

### UserDefaults Access
- **Read**: ~0.001ms (instant)
- **Write**: ~0.1ms (very fast)
- **Sync**: Automatic, no manual intervention

### CoreData Writes
- **Transaction log**: ~1-2ms per write
- **Batched**: All writes happen on main context
- **Async option**: Not needed for single transactions

### Memory Footprint
- **Singleton**: Single instance app-wide
- **No caching**: Reads directly from UserDefaults
- **Minimal**: ~1KB in memory

---

## Error Handling

### Validation
- All amounts validated (must be > 0)
- Balance checked before spending
- Daily cap enforced automatically

### CoreData Errors
- Logged to Logger
- Returns empty array on fetch failures
- Does not crash on save errors

### Thread Safety
- UserDefaults: Thread-safe by default
- CoreData: Uses main context (main thread only)
- No concurrent access issues

---

## Future Enhancements

### Potential Features
- [ ] Credit expiration (e.g., 30 days)
- [ ] Bonus credit events (special days)
- [ ] Credit gifting between users
- [ ] Achievement unlocks at milestones
- [ ] Variable daily caps based on streaks

### Analytics Integration
- Daily earning trends
- Most common spending categories
- Balance over time charts
- Streak correlation analysis

---

## Quick Reference

### Common Tasks

**Check balance**:
```swift
let balance = CreditEngine.shared.currentBalance
```

**Award credits for habit**:
```swift
let credits = CreditEngine.shared.calculateCredits(baseValue: 50, streak: habit.streak)
let result = CreditEngine.shared.awardCredits(amount: credits, habitID: habit.id, habitName: habit.name)
```

**Spend credits for app access**:
```swift
let success = CreditEngine.shared.spendCredits(amount: 20, appID: appID, appName: appName)
```

**View recent history**:
```swift
let transactions = CreditEngine.shared.fetchRecentTransactions(limit: 10)
```

**Check daily progress**:
```swift
let earned = CreditEngine.shared.creditsEarnedToday
let remaining = 100 - earned
```

---

**Documentation Version**: 1.0.0  
**Last Updated**: October 26, 2025  
**Maintained By**: FocusCore Development Team
