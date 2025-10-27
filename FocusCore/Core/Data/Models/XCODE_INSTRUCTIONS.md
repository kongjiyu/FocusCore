# 🔥 CRITICAL: CoreData Model Creation

## ⚠️ ACTION REQUIRED IN XCODE

The **CoreData model file** must be created in Xcode. Follow these steps:

---

## Step 1: Create the .xcdatamodeld File

1. **Open Xcode** with FocusCore project
2. **File** → **New** → **File** (⌘N)
3. Select **Data Model** under Core Data section
4. Click **Next**
5. Name: `FocusCore` (important: exact name!)
6. Save Location: `/Core/Data/Models/`
7. Target: Check **FocusCore**
8. Click **Create**

**Expected Result**: A file named `FocusCore.xcdatamodeld` appears in Project Navigator

---

## Step 2: Add Entities (One by One)

### Entity 1: UserProfile

1. Click **"Add Entity"** button (+ at bottom)
2. Name the entity: `UserProfile`
3. Add attributes (click + in Attributes section):

| Attribute Name | Type | Optional | Default |
|----------------|------|----------|---------|
| id | UUID | No | - |
| name | String | No | - |
| createdAt | Date | No | - |
| totalCreditsEarned | Integer 64 | No | 0 |
| totalCreditsSpent | Integer 64 | No | 0 |
| longestStreak | Integer 16 | No | 0 |
| currentTheme | String | No | "system" |
| notificationsEnabled | Boolean | No | YES |

4. Select `id` attribute → Data Model Inspector → Check **"Indexed"**

---

### Entity 2: Habit

1. Add Entity button → Name: `Habit`
2. Add attributes:

| Attribute Name | Type | Optional | Default |
|----------------|------|----------|---------|
| id | UUID | No | - |
| name | String | No | - |
| habitDescription | String | Yes | - |
| frequency | String | No | "daily" |
| creditValue | Integer 16 | No | 5 |
| iconName | String | No | "star.fill" |
| colorHex | String | No | "#007AFF" |
| requiresPhotoProof | Boolean | No | NO |
| isActive | Boolean | No | YES |
| currentStreak | Integer 16 | No | 0 |
| longestStreak | Integer 16 | No | 0 |
| totalCompletions | Integer 32 | No | 0 |
| createdAt | Date | No | - |
| lastCompletedAt | Date | Yes | - |

3. Index these: `id`, `isActive`, `lastCompletedAt`

---

### Entity 3: HabitLog

1. Add Entity → Name: `HabitLog`
2. Add attributes:

| Attribute Name | Type | Optional | Default |
|----------------|------|----------|---------|
| id | UUID | No | - |
| completedAt | Date | No | - |
| creditsEarned | Integer 16 | No | 0 |
| photoProof | Binary Data | Yes | - |
| streakAtCompletion | Integer 16 | No | 0 |

3. Index: `id`, `completedAt`

---

### Entity 4: FocusSession

1. Add Entity → Name: `FocusSession`
2. Add attributes:

| Attribute Name | Type | Optional | Default |
|----------------|------|----------|---------|
| id | UUID | No | - |
| appID | String | No | - |
| appName | String | No | - |
| startedAt | Date | No | - |
| expiresAt | Date | No | - |
| duration | Integer 32 | No | 0 |
| creditsSpent | Integer 16 | No | 0 |
| wasReflected | Boolean | No | NO |
| endedEarly | Boolean | No | NO |

3. Index: `id`, `expiresAt`, `startedAt`

---

### Entity 5: AppBlockRule

1. Add Entity → Name: `AppBlockRule`
2. Add attributes:

| Attribute Name | Type | Optional | Default |
|----------------|------|----------|---------|
| id | UUID | No | - |
| appID | String | No | - |
| appName | String | No | - |
| iconData | Binary Data | Yes | - |
| isBlocked | Boolean | No | YES |
| unlockCost5Min | Integer 16 | No | 3 |
| unlockCost15Min | Integer 16 | No | 8 |
| unlockCost30Min | Integer 16 | No | 15 |

3. Index: `id`, `appID`

---

### Entity 6: MoodEntry

1. Add Entity → Name: `MoodEntry`
2. Add attributes:

| Attribute Name | Type | Optional | Default |
|----------------|------|----------|---------|
| id | UUID | No | - |
| date | Date | No | - |
| moodRating | Integer 16 | No | 3 |
| screenTimeMinutes | Integer 32 | Yes | - |
| energyLevel | Integer 16 | Yes | - |
| notes | String | Yes | - |
| tags | String | Yes | - |
| aiGeneratedInsight | String | Yes | - |

3. Index: `id`, `date`

---

### Entity 7: CreditTransaction

1. Add Entity → Name: `CreditTransaction`
2. Add attributes:

| Attribute Name | Type | Optional | Default |
|----------------|------|----------|---------|
| id | UUID | No | - |
| amount | Integer 16 | No | 0 |
| type | String | No | "earned" |
| source | String | Yes | - |
| timestamp | Date | No | - |
| balanceAfter | Integer 32 | No | 0 |
| metadata | String | Yes | - |
| relatedHabitID | UUID | Yes | - |
| relatedSessionID | UUID | Yes | - |

3. Index: `id`, `timestamp`, `type`

---

### Entity 8: FocusModeSchedule

1. Add Entity → Name: `FocusModeSchedule`
2. Add attributes:

| Attribute Name | Type | Optional | Default |
|----------------|------|----------|---------|
| id | UUID | No | - |
| name | String | No | - |
| startTime | Date | No | - |
| endTime | Date | No | - |
| daysOfWeek | String | No | "[1,2,3,4,5]" |
| isActive | Boolean | No | YES |
| autoDismissInterventions | Boolean | No | NO |

3. Index: `id`, `isActive`

---

## Step 3: Add Relationships

### Habit ↔ HabitLog

1. Select **Habit** entity
2. Click **+** in Relationships section
3. Relationship name: `logs`
4. Destination: `HabitLog`
5. Type: **To Many** (click arrow)
6. Delete Rule: **Cascade**
7. Inverse: (will auto-create or select `habit`)

8. Select **HabitLog** entity
9. Check relationship `habit` exists
10. Destination: `Habit`
11. Type: **To One**
12. Delete Rule: **Nullify**
13. Inverse: `logs`

---

## Step 4: Configure Codegen

For EACH entity:

1. Select entity (e.g., `UserProfile`)
2. Open **Data Model Inspector** (⌥⌘3)
3. Under **Class**, find **Codegen**
4. Change from **Class Definition** to **Manual/None**
5. Repeat for all 8 entities

**Why**: We'll generate the code once, then manage it manually for better control.

---

## Step 5: Generate NSManagedObject Subclasses

1. Select `FocusCore.xcdatamodeld` in Project Navigator
2. **Editor** menu → **Create NSManagedObject Subclass...**
3. Click **Next**
4. Check **ALL 8 entities** (UserProfile, Habit, etc.)
5. Click **Next**
6. Save Location: `/Core/Data/Models/Generated/`
7. Group: **Models** folder
8. Target: **FocusCore** (checked)
9. Click **Create**

**Expected Output**: 16 files (2 per entity):
```
UserProfile+CoreDataClass.swift
UserProfile+CoreDataProperties.swift
Habit+CoreDataClass.swift
Habit+CoreDataProperties.swift
... (14 more files)
```

---

## Step 6: Verify

1. **Build** the project (⌘B)
2. Check for errors
3. Verify all 16 generated files compile

---

## ✅ Completion Checklist

- [ ] FocusCore.xcdatamodeld created in `/Core/Data/Models/`
- [ ] 8 entities added with all attributes
- [ ] All default values set
- [ ] All indexes configured
- [ ] Habit ↔ HabitLog relationship set up
- [ ] Codegen set to Manual/None for all entities
- [ ] NSManagedObject subclasses generated (16 files)
- [ ] Project builds successfully

---

## 🚨 If You Get Errors

### "Entity not found"
- Ensure entity name is **exactly** as specified (case-sensitive)

### "Duplicate symbol"
- Delete generated files
- Change Codegen to Manual/None
- Regenerate

### "No such module CoreData"
- Add `import CoreData` at top of files

---

## Next Step After Completion

Once you have the `.xcdatamodeld` file and generated classes:

1. Come back and I'll create the Repository layer
2. Then we'll write unit tests
3. Day 3-4 will be complete!

---

**Time Estimate**: 2-3 hours for careful entity creation  
**Don't Rush**: Mistakes here are costly to fix later!
