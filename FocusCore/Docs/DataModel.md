# 🗄️ FocusCore — Data Model Schema

**Version**: 1.0  
**Date**: October 26, 2025  
**Author**: Development Team  
**Status**: Draft

---

## 1. Overview

### 1.1 Purpose
This document defines the CoreData schema, entity relationships, and data persistence strategy for FocusCore. It serves as the blueprint for database implementation.

### 1.2 Storage Technology
- **Framework**: CoreData with NSPersistentCloudKitContainer
- **Sync**: Optional iCloud CloudKit sync
- **Encryption**: File protection (`.complete`)
- **Format**: SQLite store

---

## 2. Entity-Relationship Diagram

```
┌─────────────────┐
│  UserProfile    │
│─────────────────│
│ id: UUID (PK)   │
│ name: String?   │
│ createdAt: Date │
│ settings: JSON  │
└────────┬────────┘
         │
         │ 1:N
         │
┌────────▼────────────────┐         ┌──────────────────┐
│     Habit               │   1:N   │   HabitLog       │
│─────────────────────────│◄────────┤──────────────────│
│ id: UUID (PK)           │         │ id: UUID (PK)    │
│ name: String            │         │ completedAt: Date│
│ iconName: String        │         │ photoProof: Data?│
│ frequency: String       │         │ creditsEarned: Int│
│ creditValue: Int16      │         │ habitId: UUID(FK)│
│ currentStreak: Int16    │         └──────────────────┘
│ longestStreak: Int16    │
│ isActive: Bool          │
│ createdAt: Date         │
│ lastCompletedAt: Date?  │
│ userId: UUID (FK)       │
└─────────────────────────┘


┌─────────────────────────┐
│   FocusSession          │
│─────────────────────────│
│ id: UUID (PK)           │
│ appBundleID: String     │         ┌──────────────────┐
│ appName: String         │         │  AppBlockRule    │
│ startTime: Date         │         │──────────────────│
│ endTime: Date?          │         │ id: UUID (PK)    │
│ duration: Double        │         │ appBundleID: String│
│ creditsCost: Int16      │         │ appName: String  │
│ wasCompleted: Bool      │         │ iconName: String │
│ userId: UUID (FK)       │         │ isBlocked: Bool  │
└─────────────────────────┘         │ createdAt: Date  │
                                    │ userId: UUID(FK) │
                                    └──────────────────┘

┌─────────────────────────┐
│     MoodEntry           │
│─────────────────────────│
│ id: UUID (PK)           │
│ timestamp: Date         │
│ moodLevel: Int16 (1-5)  │
│ emoji: String           │
│ note: String?           │
│ screenTimeMinutes: Int16│
│ userId: UUID (FK)       │
└─────────────────────────┘


┌─────────────────────────┐
│  CreditTransaction      │
│─────────────────────────│
│ id: UUID (PK)           │
│ timestamp: Date         │
│ amount: Int16           │
│ type: String (enum)     │
│ reason: String          │
│ balanceAfter: Int16     │
│ relatedHabitId: UUID?   │
│ relatedSessionId: UUID? │
│ userId: UUID (FK)       │
└─────────────────────────┘


┌─────────────────────────┐
│   FocusModeSchedule     │
│─────────────────────────│
│ id: UUID (PK)           │
│ name: String            │
│ startTime: Date (time)  │
│ endTime: Date (time)    │
│ daysOfWeek: [Int]       │
│ isEnabled: Bool         │
│ blockAllApps: Bool      │
│ userId: UUID (FK)       │
└─────────────────────────┘
```

---

## 3. Entity Definitions

### 3.1 UserProfile

**Purpose**: Store user account and preferences

| Attribute      | Type   | Required | Default | Notes                          |
|---------------|--------|----------|---------|--------------------------------|
| `id`          | UUID   | ✅       | -       | Primary key                    |
| `appleUserID` | String | ❌       | nil     | Sign in with Apple identifier  |
| `name`        | String | ❌       | nil     | Display name                   |
| `email`       | String | ❌       | nil     | From Apple ID (if shared)      |
| `avatarURL`   | String | ❌       | nil     | Profile picture                |
| `isPremium`   | Bool   | ✅       | false   | Subscription status            |
| `createdAt`   | Date   | ✅       | now()   | Account creation               |
| `settings`    | String | ❌       | "{}"    | JSON blob for preferences      |

**Relationships**:
- `habits`: One-to-Many → Habit
- `moodEntries`: One-to-Many → MoodEntry
- `focusSessions`: One-to-Many → FocusSession
- `blockRules`: One-to-Many → AppBlockRule
- `transactions`: One-to-Many → CreditTransaction

**Indexes**: 
- `id` (primary)
- `appleUserID` (unique)

**Validation**:
- Email regex validation (if provided)
- Settings must be valid JSON

---

### 3.2 Habit

**Purpose**: Define user's tracked healthy habits

| Attribute         | Type   | Required | Default | Notes                            |
|------------------|--------|----------|---------|----------------------------------|
| `id`             | UUID   | ✅       | -       | Primary key                      |
| `name`           | String | ✅       | -       | e.g., "Morning Run"              |
| `description`    | String | ❌       | nil     | Optional details                 |
| `iconName`       | String | ✅       | "star"  | SF Symbol name                   |
| `colorHex`       | String | ✅       | "#007AFF"| Theme color                     |
| `frequency`      | String | ✅       | "daily" | Enum: daily, weekly, custom      |
| `creditValue`    | Int16  | ✅       | 10      | Base credits earned (1-50)       |
| `requiresProof`  | Bool   | ✅       | false   | Photo verification needed        |
| `currentStreak`  | Int16  | ✅       | 0       | Consecutive completions          |
| `longestStreak`  | Int16  | ✅       | 0       | All-time best                    |
| `totalCompletions`| Int16 | ✅       | 0       | Lifetime count                   |
| `isActive`       | Bool   | ✅       | true    | Can be archived                  |
| `createdAt`      | Date   | ✅       | now()   | -                                |
| `lastCompletedAt`| Date   | ❌       | nil     | For streak validation            |
| `userId`         | UUID   | ✅       | -       | Foreign key to UserProfile       |

**Relationships**:
- `user`: Many-to-One → UserProfile
- `logs`: One-to-Many → HabitLog (cascade delete)

**Indexes**:
- `id` (primary)
- `userId, isActive` (composite for active habits query)
- `lastCompletedAt` (for streak checks)

**Validation**:
- `name`: 1-50 characters
- `creditValue`: 1-50
- `frequency`: Must be "daily", "weekly", or "custom"

**Business Rules**:
```swift
enum HabitFrequency: String, Codable {
    case daily = "daily"
    case weekly = "weekly"
    case custom = "custom"
}

// Streak validation
func shouldResetStreak(lastCompleted: Date?) -> Bool {
    guard let lastCompleted = lastCompleted else { return false }
    
    switch frequency {
    case .daily:
        return !Calendar.current.isDate(lastCompleted, inSameDayAs: Date.yesterday)
    case .weekly:
        return Date().timeIntervalSince(lastCompleted) > 7 * 24 * 60 * 60
    case .custom:
        return false // Manual reset only
    }
}
```

---

### 3.3 HabitLog

**Purpose**: Track individual habit completions

| Attribute       | Type   | Required | Default | Notes                      |
|----------------|--------|----------|---------|----------------------------|
| `id`           | UUID   | ✅       | -       | Primary key                |
| `completedAt`  | Date   | ✅       | now()   | Timestamp                  |
| `photoProof`   | Data   | ❌       | nil     | JPEG binary (max 2MB)      |
| `creditsEarned`| Int16  | ✅       | -       | Calculated with bonuses    |
| `note`         | String | ❌       | nil     | Optional reflection        |
| `habitId`      | UUID   | ✅       | -       | Foreign key to Habit       |

**Relationships**:
- `habit`: Many-to-One → Habit

**Indexes**:
- `id` (primary)
- `habitId, completedAt` (for history queries)
- `completedAt` (for analytics)

**Validation**:
- `photoProof`: Max 2MB, JPEG format
- `creditsEarned`: 0-100

**Lifecycle**:
- On save: Update parent Habit's `currentStreak`, `totalCompletions`, `lastCompletedAt`

---

### 3.4 FocusSession

**Purpose**: Track app unlock sessions (credit spending)

| Attribute       | Type    | Required | Default | Notes                         |
|----------------|---------|----------|---------|-------------------------------|
| `id`           | UUID    | ✅       | -       | Primary key                   |
| `appBundleID`  | String  | ✅       | -       | e.g., "com.instagram.app"     |
| `appName`      | String  | ✅       | -       | e.g., "Instagram"             |
| `startTime`    | Date    | ✅       | now()   | Unlock timestamp              |
| `endTime`      | Date    | ❌       | nil     | Actual end (if user exits)    |
| `plannedDuration`| Double | ✅      | -       | Purchased time (seconds)      |
| `actualDuration` | Double | ❌      | 0       | Time actually used            |
| `creditsCost`  | Int16   | ✅       | -       | Amount spent                  |
| `wasCompleted` | Bool    | ✅       | false   | Did timer expire naturally?   |
| `wasInterrupted`| Bool   | ✅       | false   | Force-quit or early exit?     |
| `userId`       | UUID    | ✅       | -       | Foreign key to UserProfile    |

**Relationships**:
- `user`: Many-to-One → UserProfile

**Indexes**:
- `id` (primary)
- `userId, startTime` (for history)
- `appBundleID` (for per-app stats)

**Computed Properties**:
```swift
var isActive: Bool {
    endTime == nil && Date() < startTime.addingTimeInterval(plannedDuration)
}

var remainingTime: TimeInterval {
    let elapsed = Date().timeIntervalSince(startTime)
    return max(0, plannedDuration - elapsed)
}
```

---

### 3.5 AppBlockRule

**Purpose**: Define which apps trigger interventions

| Attribute      | Type   | Required | Default | Notes                        |
|---------------|--------|----------|---------|------------------------------|
| `id`          | UUID   | ✅       | -       | Primary key                  |
| `appBundleID` | String | ✅       | -       | com.twitter.app              |
| `appName`     | String | ✅       | -       | "Twitter"                    |
| `appCategory` | String | ❌       | nil     | "Social", "Games", etc.      |
| `iconName`    | String | ❌       | nil     | Cached app icon              |
| `isBlocked`   | Bool   | ✅       | true    | Can temporarily disable      |
| `blockSchedule`| String| ❌       | nil     | JSON: custom time windows    |
| `createdAt`   | Date   | ✅       | now()   | -                            |
| `userId`      | UUID   | ✅       | -       | Foreign key to UserProfile   |

**Relationships**:
- `user`: Many-to-One → UserProfile

**Indexes**:
- `id` (primary)
- `userId, isBlocked` (for active rules)
- `appBundleID` (unique per user)

**Validation**:
- Max 100 rules per free user, unlimited for premium

---

### 3.6 MoodEntry

**Purpose**: Track mental state and screen time correlation

| Attribute          | Type   | Required | Default | Notes                     |
|-------------------|--------|----------|---------|---------------------------|
| `id`              | UUID   | ✅       | -       | Primary key               |
| `timestamp`       | Date   | ✅       | now()   | Check-in time             |
| `moodLevel`       | Int16  | ✅       | 3       | 1-5 (1=awful, 5=great)    |
| `emoji`           | String | ✅       | "😐"    | Visual representation     |
| `note`            | String | ❌       | nil     | Optional journal entry    |
| `screenTimeMinutes`| Int16 | ❌       | 0       | Today's usage (approx)    |
| `energyLevel`     | Int16  | ❌       | 3       | 1-5 physical energy       |
| `stressLevel`     | Int16  | ❌       | 3       | 1-5 stress rating         |
| `userId`          | UUID   | ✅       | -       | Foreign key to UserProfile|

**Relationships**:
- `user`: Many-to-One → UserProfile

**Indexes**:
- `id` (primary)
- `userId, timestamp` (for trend queries)

**Analytics Queries**:
```swift
// Mood vs Screen Time correlation
func calculateCorrelation(entries: [MoodEntry]) -> Double {
    // Pearson correlation coefficient
    // Returns -1.0 to 1.0
}
```

---

### 3.7 CreditTransaction

**Purpose**: Audit trail for all credit changes

| Attribute         | Type   | Required | Default | Notes                        |
|------------------|--------|----------|---------|------------------------------|
| `id`             | UUID   | ✅       | -       | Primary key                  |
| `timestamp`      | Date   | ✅       | now()   | Transaction time             |
| `amount`         | Int16  | ✅       | -       | Positive = earn, negative = spend|
| `type`           | String | ✅       | -       | Enum: earned, spent, bonus, penalty|
| `reason`         | String | ✅       | -       | e.g., "Completed Morning Run"|
| `balanceAfter`   | Int16  | ✅       | -       | Total credits after transaction|
| `relatedHabitId` | UUID   | ❌       | nil     | If from habit completion     |
| `relatedSessionId`| UUID  | ❌       | nil     | If from unlock purchase      |
| `userId`         | UUID   | ✅       | -       | Foreign key to UserProfile   |

**Relationships**:
- `user`: Many-to-One → UserProfile
- `habit`: Many-to-One → Habit (optional)
- `session`: Many-to-One → FocusSession (optional)

**Indexes**:
- `id` (primary)
- `userId, timestamp` (for ledger queries)
- `type` (for filtering)

**Transaction Types**:
```swift
enum TransactionType: String {
    case earned = "earned"           // Habit completion
    case spent = "spent"             // Unlock purchase
    case bonus = "bonus"             // Streak milestone
    case penalty = "penalty"         // Streak broken
    case dailyReset = "daily_reset"  // End-of-day cleanup
    case adjustment = "adjustment"   // Manual correction
}
```

---

### 3.8 FocusModeSchedule

**Purpose**: Automated focus mode activation

| Attribute      | Type   | Required | Default | Notes                         |
|---------------|--------|----------|---------|-------------------------------|
| `id`          | UUID   | ✅       | -       | Primary key                   |
| `name`        | String | ✅       | -       | e.g., "Morning Calm"          |
| `startTime`   | Date   | ✅       | -       | Time component only (06:00)   |
| `endTime`     | Date   | ✅       | -       | Time component only (09:00)   |
| `daysOfWeek`  | String | ✅       | "[0,1,2,3,4,5,6]"| JSON array (0=Sun) |
| `isEnabled`   | Bool   | ✅       | true    | Can be toggled off            |
| `blockAllApps`| Bool   | ✅       | false   | Override block rules          |
| `allowedApps` | String | ❌       | nil     | JSON array of bundle IDs      |
| `notifyStart` | Bool   | ✅       | true    | Push notification             |
| `userId`      | UUID   | ✅       | -       | Foreign key to UserProfile    |

**Relationships**:
- `user`: Many-to-One → UserProfile

**Indexes**:
- `id` (primary)
- `userId, isEnabled` (for active schedules)

**Presets**:
```swift
static let presets: [FocusModeSchedule] = [
    .init(name: "Morning Calm", start: "06:00", end: "09:00", days: [1,2,3,4,5]),
    .init(name: "Work Hours", start: "09:00", end: "17:00", days: [1,2,3,4,5]),
    .init(name: "Night Block", start: "22:00", end: "07:00", days: [0,1,2,3,4,5,6])
]
```

---

## 4. Data Relationships Summary

### 4.1 Relationship Matrix

| Entity             | UserProfile | Habit | HabitLog | FocusSession | AppBlockRule | MoodEntry | CreditTransaction | FocusModeSchedule |
|-------------------|-------------|-------|----------|--------------|--------------|-----------|-------------------|-------------------|
| UserProfile       | -           | 1:N   | -        | 1:N          | 1:N          | 1:N       | 1:N               | 1:N               |
| Habit             | N:1         | -     | 1:N      | -            | -            | -         | 1:N (optional)    | -                 |
| HabitLog          | -           | N:1   | -        | -            | -            | -         | -                 | -                 |
| FocusSession      | N:1         | -     | -        | -            | -            | -         | 1:N (optional)    | -                 |
| AppBlockRule      | N:1         | -     | -        | -            | -            | -         | -                 | -                 |
| MoodEntry         | N:1         | -     | -        | -            | -            | -         | -                 | -                 |
| CreditTransaction | N:1         | N:1*  | -        | N:1*         | -            | -         | -                 | -                 |
| FocusModeSchedule | N:1         | -     | -        | -            | -            | -         | -                 | -                 |

_* Optional relationships_

### 4.2 Cascade Delete Rules

| Parent Entity   | Child Entity        | Delete Rule    | Rationale                        |
|----------------|---------------------|----------------|----------------------------------|
| UserProfile    | Habit               | Cascade        | Delete all user data             |
| UserProfile    | FocusSession        | Cascade        | Privacy (remove all traces)      |
| UserProfile    | MoodEntry           | Cascade        | Personal data cleanup            |
| UserProfile    | CreditTransaction   | Cascade        | Financial history removal        |
| Habit          | HabitLog            | Cascade        | No orphaned logs                 |
| FocusSession   | CreditTransaction   | Nullify        | Keep transaction, remove link    |

---

## 5. Sample Data

### 5.1 Example UserProfile

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "appleUserID": "001234.abc123.4567",
  "name": "Alex Chen",
  "email": "alex@privaterelay.appleid.com",
  "isPremium": false,
  "createdAt": "2025-10-01T08:00:00Z",
  "settings": {
    "theme": "auto",
    "notificationsEnabled": true,
    "cloudSyncEnabled": false,
    "dailyCreditCap": 100,
    "defaultUnlockDuration": 900
  }
}
```

### 5.2 Example Habit

```json
{
  "id": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "name": "Morning Run",
  "description": "30 min outdoor cardio",
  "iconName": "figure.run",
  "colorHex": "#FF6B6B",
  "frequency": "daily",
  "creditValue": 15,
  "requiresProof": true,
  "currentStreak": 12,
  "longestStreak": 27,
  "totalCompletions": 45,
  "isActive": true,
  "createdAt": "2025-09-15T06:00:00Z",
  "lastCompletedAt": "2025-10-26T06:30:00Z",
  "userId": "550e8400-e29b-41d4-a716-446655440000"
}
```

### 5.3 Example HabitLog

```json
{
  "id": "log-1234-5678-90ab-cdef",
  "completedAt": "2025-10-26T06:30:00Z",
  "photoProof": "<binary data>",
  "creditsEarned": 17,
  "note": "Felt great! 5K in 28 minutes.",
  "habitId": "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
}
```

### 5.4 Example FocusSession

```json
{
  "id": "session-abcd-1234",
  "appBundleID": "com.instagram.instagram",
  "appName": "Instagram",
  "startTime": "2025-10-26T14:30:00Z",
  "endTime": "2025-10-26T14:42:00Z",
  "plannedDuration": 900,
  "actualDuration": 720,
  "creditsCost": 8,
  "wasCompleted": false,
  "wasInterrupted": true,
  "userId": "550e8400-e29b-41d4-a716-446655440000"
}
```

### 5.5 Example MoodEntry

```json
{
  "id": "mood-xyz-789",
  "timestamp": "2025-10-26T21:00:00Z",
  "moodLevel": 4,
  "emoji": "😊",
  "note": "Productive day! Stayed off social media.",
  "screenTimeMinutes": 95,
  "energyLevel": 4,
  "stressLevel": 2,
  "userId": "550e8400-e29b-41d4-a716-446655440000"
}
```

---

## 6. Query Patterns

### 6.1 Common Fetch Requests

#### Active Habits for Today
```swift
let request: NSFetchRequest<Habit> = Habit.fetchRequest()
request.predicate = NSPredicate(
    format: "isActive == YES AND userId == %@",
    currentUserID
)
request.sortDescriptors = [
    NSSortDescriptor(keyPath: \Habit.createdAt, ascending: true)
]
```

#### Recent Mood Entries (Last 7 Days)
```swift
let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
let request: NSFetchRequest<MoodEntry> = MoodEntry.fetchRequest()
request.predicate = NSPredicate(
    format: "userId == %@ AND timestamp >= %@",
    currentUserID, weekAgo as NSDate
)
request.sortDescriptors = [
    NSSortDescriptor(keyPath: \MoodEntry.timestamp, ascending: false)
]
```

#### Active Unlock Session for App
```swift
let now = Date()
let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
request.predicate = NSPredicate(
    format: "appBundleID == %@ AND endTime == nil AND startTime <= %@ AND userId == %@",
    bundleID, now as NSDate, currentUserID
)
request.fetchLimit = 1
```

#### Credit Transaction History (Last 30 Days)
```swift
let monthAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
let request: NSFetchRequest<CreditTransaction> = CreditTransaction.fetchRequest()
request.predicate = NSPredicate(
    format: "userId == %@ AND timestamp >= %@",
    currentUserID, monthAgo as NSDate
)
request.sortDescriptors = [
    NSSortDescriptor(keyPath: \CreditTransaction.timestamp, ascending: false)
]
```

---

## 7. Performance Considerations

### 7.1 Batch Size Limits
- Habit logs: Fetch 100 at a time (pagination)
- Focus sessions: Fetch 50 at a time
- Mood entries: Fetch 30 at a time
- Transactions: Fetch 100 at a time

### 7.2 Indexes Strategy
```swift
// In CoreData model editor, add indexes:
Habit: 
  - Composite index on (userId, isActive)
  - Single index on lastCompletedAt

HabitLog:
  - Composite index on (habitId, completedAt)

FocusSession:
  - Composite index on (userId, startTime)
  - Single index on appBundleID

MoodEntry:
  - Composite index on (userId, timestamp)

CreditTransaction:
  - Composite index on (userId, timestamp)
  - Single index on type
```

### 7.3 Memory Management
- Use `NSFetchedResultsController` for table views
- Implement faulting for large binary data (photos)
- Set `relationshipKeyPathsForPrefetching` for batch loads

```swift
let request: NSFetchRequest<Habit> = Habit.fetchRequest()
request.relationshipKeyPathsForPrefetching = ["logs"]
request.returnsObjectsAsFaults = false
```

---

## 8. Migration Strategy

### 8.1 Version History

| Version | Date       | Changes                                        |
|---------|------------|------------------------------------------------|
| 1.0     | 2025-10-26 | Initial schema                                 |
| 1.1     | TBD        | Add `energyLevel`, `stressLevel` to MoodEntry  |
| 1.2     | TBD        | Add `FocusModeSchedule` entity                 |

### 8.2 Migration Types

#### Lightweight Migration (Automatic)
- Adding new optional attributes
- Adding new entities
- Renaming entities/attributes (with mapping)

**Enable in CoreDataStack:**
```swift
let options = [
    NSMigratePersistentStoresAutomaticallyOption: true,
    NSInferMappingModelAutomaticallyOption: true
]
description?.options = options
```

#### Custom Migration (Manual)
Required when:
- Changing attribute types
- Splitting/merging entities
- Complex data transformations

**Example Mapping Model:**
```swift
// v1_to_v2_Migration.swift
class HabitMigrationPolicy: NSEntityMigrationPolicy {
    override func createDestinationInstances(
        forSource sourceInstance: NSManagedObject,
        in mapping: NSEntityMapping,
        manager: NSMigrationManager
    ) throws {
        // Custom transformation logic
    }
}
```

### 8.3 Testing Migrations
1. Create test stores with v1 data
2. Run migration to v2
3. Validate all data preserved
4. Test rollback (backup strategy)

---

## 9. CloudKit Sync Configuration

### 9.1 Sync Entities
All entities sync to iCloud **except**:
- None (all data syncs for full backup)

### 9.2 Conflict Resolution
```swift
// In CoreDataStack
container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

// Custom conflict handler
func resolveConflict(_ conflict: NSMergeConflict) {
    // Most recent timestamp wins
    let local = conflict.sourceObject
    let remote = conflict.persistedSnapshot
    
    if let localDate = local["updatedAt"] as? Date,
       let remoteDate = remote["updatedAt"] as? Date {
        if localDate > remoteDate {
            // Keep local
            conflict.sourceObject = local
        }
    }
}
```

### 9.3 Privacy Zones
- User data: Private database (iCloud account required)
- Shared challenges (future): Shared database
- No public database usage

---

## 10. Data Validation Rules

### 10.1 Attribute Constraints

```swift
// Habit
extension Habit {
    static let nameMaxLength = 50
    static let creditValueRange = 1...50
    
    func validate() throws {
        guard let name = name, !name.isEmpty else {
            throw ValidationError.missingName
        }
        guard name.count <= Self.nameMaxLength else {
            throw ValidationError.nameTooLong
        }
        guard (1...50).contains(creditValue) else {
            throw ValidationError.invalidCreditValue
        }
    }
}

// HabitLog
extension HabitLog {
    static let maxPhotoSize = 2 * 1024 * 1024 // 2MB
    
    func validate() throws {
        if let photoProof = photoProof {
            guard photoProof.count <= Self.maxPhotoSize else {
                throw ValidationError.photoTooLarge
            }
        }
    }
}
```

### 10.2 Business Logic Validation

```swift
// CreditEngine
func validateTransaction(amount: Int, type: TransactionType) throws {
    // Prevent negative balance
    if type == .spent && currentBalance < amount {
        throw ValidationError.insufficientCredits
    }
    
    // Cap daily earnings
    if type == .earned && dailyEarnings + amount > maxDailyCredits {
        throw ValidationError.dailyCapExceeded
    }
}
```

---

## 11. Backup & Export

### 11.1 Data Export Format (JSON)

```swift
struct DataExport: Codable {
    let exportDate: Date
    let version: String
    let user: UserProfileDTO
    let habits: [HabitDTO]
    let habitLogs: [HabitLogDTO]
    let moodEntries: [MoodEntryDTO]
    let focusSessions: [FocusSessionDTO]
}

func exportUserData() async throws -> Data {
    let export = DataExport(
        exportDate: Date(),
        version: "1.0",
        user: currentUser.toDTO(),
        habits: fetchAllHabits().map { $0.toDTO() },
        // ... other entities
    )
    return try JSONEncoder().encode(export)
}
```

### 11.2 Import Strategy
- Validate JSON schema version
- Check for duplicate IDs
- Merge or replace existing data
- Preserve relationships

---

## 12. Security & Privacy

### 12.1 Sensitive Data Handling

**Photo Proofs**:
- Encrypt before saving: AES-256
- Store encrypted data in `photoProof` attribute
- Decrypt only when displaying

```swift
func savePhotoProof(_ image: UIImage) throws {
    guard let imageData = image.jpegData(compressionQuality: 0.7) else {
        throw StorageError.invalidImage
    }
    
    let encryptedData = try EncryptionManager.encrypt(imageData)
    self.photoProof = encryptedData
}
```

**Credit Balance**:
- Store in CoreData (encrypted container)
- Backup in Keychain for validation
- Hash transaction history for integrity

### 12.2 Data Retention
- Keep all data indefinitely (user owns it)
- On account deletion: Cascade delete all entities
- Export offer before deletion (GDPR compliance)

---

## 13. Testing Data

### 13.1 Mock Data Generator

```swift
class MockDataGenerator {
    static func createTestUser() -> UserProfile {
        let user = UserProfile(context: context)
        user.id = UUID()
        user.name = "Test User"
        user.isPremium = false
        user.createdAt = Date()
        return user
    }
    
    static func createTestHabits(count: Int = 5) -> [Habit] {
        let names = ["Morning Run", "Meditation", "Reading", "Cold Shower", "Journaling"]
        return (0..<count).map { i in
            let habit = Habit(context: context)
            habit.id = UUID()
            habit.name = names[i % names.count]
            habit.creditValue = Int16.random(in: 5...20)
            habit.currentStreak = Int16.random(in: 0...30)
            habit.isActive = true
            return habit
        }
    }
    
    static func createTestLogs(for habit: Habit, count: Int = 10) -> [HabitLog] {
        (0..<count).map { i in
            let log = HabitLog(context: context)
            log.id = UUID()
            log.completedAt = Calendar.current.date(byAdding: .day, value: -i, to: Date())!
            log.creditsEarned = habit.creditValue
            log.habit = habit
            return log
        }
    }
}
```

### 13.2 Test Database Setup

```swift
class TestCoreDataStack {
    static func createInMemoryStack() -> NSPersistentContainer {
        let container = NSPersistentContainer(name: "FocusCore")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]
        
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Failed to load test store: \(error)")
            }
        }
        
        return container
    }
}
```

---

## 14. Open Questions

- [ ] Should we store photo proofs in Files (document directory) instead of CoreData?
- [ ] Max retention for old habit logs (storage optimization)?
- [ ] Implement soft-delete for habits instead of cascade?
- [ ] Add `updatedAt` timestamp to all entities for sync conflict resolution?
- [ ] Create separate entity for streak milestones/achievements?

---

## 15. Next Steps

1. ✅ Create `.xcdatamodeld` file in Xcode
2. ✅ Generate NSManagedObject subclasses
3. ✅ Add validation methods to entity extensions
4. ✅ Implement Repository pattern
5. ✅ Write unit tests for CRUD operations
6. ✅ Test CloudKit sync
7. ✅ Create migration test suite
8. ✅ Document API for frontend team

---

**End of Data Model Schema**
