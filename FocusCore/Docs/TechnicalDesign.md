# 🏗️ FocusCore — Technical Design Document (TDD)

**Version**: 1.0  
**Date**: October 26, 2025  
**Author**: Development Team  
**Status**: Draft

---

## 1. Overview

### 1.1 Purpose
This document defines the technical architecture, module structure, and implementation patterns for FocusCore iOS app. It translates the SRS requirements into concrete Swift code organization.

### 1.2 Architecture Philosophy
- **MVVM Pattern**: Separation of UI, business logic, and data
- **Protocol-Oriented**: Testable, mockable dependencies
- **Reactive**: Combine framework for state propagation
- **Modular**: Feature-based folder structure
- **Privacy-First**: On-device processing, minimal permissions

---

## 2. High-Level Architecture

### 2.1 Layer Responsibilities

```
┌─────────────────────────────────────────────────┐
│           Presentation Layer                    │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐      │
│  │  Views   │  │ ViewModels│  │Components│      │
│  │ (SwiftUI)│  │ (ObservableObject) │  (Reusable)│      │
│  └──────────┘  └──────────┘  └──────────┘      │
└────────────────────┬────────────────────────────┘
                     │ Combine Publishers
┌────────────────────▼────────────────────────────┐
│              Business Logic Layer               │
│  ┌──────────────┐  ┌──────────────┐            │
│  │   Services   │  │  Managers    │            │
│  │ (Protocols)  │  │ (Use Cases)  │            │
│  └──────────────┘  └──────────────┘            │
└────────────────────┬────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────┐
│               Data Layer                        │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐      │
│  │CoreData  │  │Repositories│ │DTO/Models│      │
│  │ Stack    │  │ (CRUD)    │  │          │      │
│  └──────────┘  └──────────┘  └──────────┘      │
└─────────────────────────────────────────────────┘
```

---

## 3. Project Structure

### 3.1 Folder Organization

```
FocusCore/
├── App/
│   ├── FocusCoreApp.swift           # App entry point
│   └── AppDelegate.swift            # Background tasks setup
│
├── Core/
│   ├── Data/
│   │   ├── CoreDataStack.swift      # Persistent container
│   │   ├── Models/                  # CoreData entities (generated)
│   │   │   ├── Habit+CoreDataClass.swift
│   │   │   ├── HabitLog+CoreDataClass.swift
│   │   │   ├── FocusSession+CoreDataClass.swift
│   │   │   ├── MoodEntry+CoreDataClass.swift
│   │   │   └── UserProfile+CoreDataClass.swift
│   │   ├── FocusCore.xcdatamodeld   # CoreData schema
│   │   └── Repositories/
│   │       ├── HabitRepository.swift
│   │       ├── FocusSessionRepository.swift
│   │       └── MoodRepository.swift
│   │
│   ├── Domain/
│   │   ├── Models/                  # View models (DTO)
│   │   │   ├── HabitModel.swift
│   │   │   ├── CreditTransaction.swift
│   │   │   ├── FocusSessionModel.swift
│   │   │   └── AppBlockRule.swift
│   │   └── UseCases/                # Business logic interfaces
│   │       ├── HabitManagement.swift
│   │       ├── CreditSystem.swift
│   │       └── FocusControl.swift
│   │
│   └── Services/
│       ├── HabitManager.swift       # Habit CRUD + validation
│       ├── CreditEngine.swift       # Credit calculation
│       ├── AppMonitor.swift         # App lifecycle tracking
│       ├── InterventionController.swift # Soft-blocking logic
│       ├── MoodAnalyzer.swift       # Mood correlation
│       ├── NotificationManager.swift
│       ├── CloudSyncService.swift   # iCloud sync
│       └── SubscriptionManager.swift # StoreKit integration
│
├── Features/
│   ├── Onboarding/
│   │   ├── OnboardingView.swift
│   │   └── OnboardingViewModel.swift
│   │
│   ├── Home/
│   │   ├── HomeView.swift
│   │   ├── HomeViewModel.swift
│   │   └── Components/
│   │       ├── BrainAvatarView.swift
│   │       └── QuickStatsCard.swift
│   │
│   ├── Habits/
│   │   ├── HabitListView.swift
│   │   ├── HabitListViewModel.swift
│   │   ├── HabitDetailView.swift
│   │   ├── HabitEditorView.swift
│   │   └── Components/
│   │       ├── HabitCard.swift
│   │       └── PhotoProofPicker.swift
│   │
│   ├── Focus/
│   │   ├── FocusModeView.swift
│   │   ├── FocusModeViewModel.swift
│   │   ├── InterventionView.swift   # Full-screen overlay
│   │   ├── InterventionViewModel.swift
│   │   └── AppSelectorView.swift    # Pick apps to block
│   │
│   ├── Analytics/
│   │   ├── AnalyticsView.swift
│   │   ├── AnalyticsViewModel.swift
│   │   └── Charts/
│   │       ├── CreditTrendChart.swift
│   │       ├── MoodScreenTimeChart.swift
│   │       └── StreakCalendar.swift
│   │
│   ├── Mood/
│   │   ├── MoodCheckInView.swift
│   │   └── MoodCheckInViewModel.swift
│   │
│   └── Settings/
│       ├── SettingsView.swift
│       ├── SettingsViewModel.swift
│       └── SubscriptionView.swift
│
├── Shared/
│   ├── Components/              # Reusable UI
│   │   ├── PrimaryButton.swift
│   │   ├── CreditBadge.swift
│   │   └── StreakFlame.swift
│   ├── Extensions/
│   │   ├── Date+Extensions.swift
│   │   ├── Color+Theme.swift
│   │   └── View+Haptics.swift
│   ├── Utilities/
│   │   ├── Constants.swift
│   │   ├── Logger.swift
│   │   └── KeychainManager.swift
│   └── Resources/
│       ├── Localizable.strings
│       └── Theme.swift
│
├── Docs/                        # Documentation
│   ├── SRS.md
│   ├── TechnicalDesign.md
│   ├── DataModel.md
│   └── TestingPlan.md
│
└── Tests/
    ├── FocusCoreTests/          # Unit tests
    │   ├── Services/
    │   ├── ViewModels/
    │   └── Mocks/
    └── FocusCoreUITests/        # UI tests
```

---

## 4. Core Modules

### 4.1 Data Layer

#### 4.1.1 CoreDataStack

```swift
/// Manages CoreData persistent container with iCloud sync support
final class CoreDataStack {
    static let shared = CoreDataStack()
    
    lazy var persistentContainer: NSPersistentCloudKitContainer = {
        let container = NSPersistentCloudKitContainer(name: "FocusCore")
        
        // Enable encryption
        let description = container.persistentStoreDescriptions.first
        description?.setOption(FileProtectionType.complete as NSObject,
                              forKey: NSPersistentStoreFileProtectionKey)
        
        container.loadPersistentStores { _, error in
            if let error = error {
                Logger.error("CoreData failed to load: \(error)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        return container
    }()
    
    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    func saveContext() {
        guard viewContext.hasChanges else { return }
        do {
            try viewContext.save()
        } catch {
            Logger.error("Failed to save context: \(error)")
        }
    }
}
```

#### 4.1.2 Repository Pattern

```swift
protocol HabitRepositoryProtocol {
    func fetchAll() -> [Habit]
    func fetch(id: UUID) -> Habit?
    func create(_ habit: HabitModel) -> Habit
    func update(_ habit: Habit, with model: HabitModel)
    func delete(_ habit: Habit)
}

final class HabitRepository: HabitRepositoryProtocol {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }
    
    func fetchAll() -> [Habit] {
        let request: NSFetchRequest<Habit> = Habit.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Habit.createdAt, ascending: false)]
        return (try? context.fetch(request)) ?? []
    }
    
    // ... other CRUD methods
}
```

---

### 4.2 Business Logic Layer

#### 4.2.1 HabitManager

```swift
protocol HabitManagementProtocol {
    func createHabit(name: String, frequency: HabitFrequency, creditValue: Int) async throws -> Habit
    func completeHabit(_ habit: Habit, proof: UIImage?) async throws -> Int // Returns credits earned
    func validateStreak(for habit: Habit) -> Int
    func getActiveHabits() -> [Habit]
}

final class HabitManager: HabitManagementProtocol {
    private let repository: HabitRepositoryProtocol
    private let creditEngine: CreditEngineProtocol
    
    init(repository: HabitRepositoryProtocol = HabitRepository(),
         creditEngine: CreditEngineProtocol = CreditEngine()) {
        self.repository = repository
        self.creditEngine = creditEngine
    }
    
    func completeHabit(_ habit: Habit, proof: UIImage?) async throws -> Int {
        // 1. Validate not already completed today
        guard !isCompletedToday(habit) else {
            throw HabitError.alreadyCompleted
        }
        
        // 2. Create HabitLog entry
        let log = HabitLog(context: repository.context)
        log.id = UUID()
        log.completedAt = Date()
        log.habit = habit
        
        if let proof = proof {
            log.photoProof = proof.jpegData(compressionQuality: 0.7)
        }
        
        // 3. Update streak
        habit.currentStreak += 1
        habit.lastCompletedAt = Date()
        
        // 4. Calculate and award credits
        let creditsEarned = creditEngine.calculateCredits(
            baseValue: Int(habit.creditValue),
            streak: Int(habit.currentStreak)
        )
        
        creditEngine.addCredits(creditsEarned)
        
        // 5. Save
        repository.context.save()
        
        return creditsEarned
    }
    
    private func isCompletedToday(_ habit: Habit) -> Bool {
        guard let lastCompleted = habit.lastCompletedAt else { return false }
        return Calendar.current.isDateInToday(lastCompleted)
    }
}
```

#### 4.2.2 CreditEngine

```swift
protocol CreditEngineProtocol {
    var currentBalance: Int { get }
    func calculateCredits(baseValue: Int, streak: Int) -> Int
    func addCredits(_ amount: Int)
    func spendCredits(_ amount: Int) throws
    func canAfford(_ amount: Int) -> Bool
}

final class CreditEngine: CreditEngineProtocol, ObservableObject {
    @Published private(set) var currentBalance: Int = 0
    
    private let maxDailyCredits = 100 // Prevent farming
    private var creditsEarnedToday = 0
    
    init() {
        loadBalance()
    }
    
    func calculateCredits(baseValue: Int, streak: Int) -> Int {
        // Bonus: +10% per streak milestone (5, 10, 20 days)
        let streakBonus = (streak / 5) * baseValue / 10
        let total = baseValue + streakBonus
        
        // Cap daily earnings
        let remaining = maxDailyCredits - creditsEarnedToday
        return min(total, remaining)
    }
    
    func addCredits(_ amount: Int) {
        currentBalance += amount
        creditsEarnedToday += amount
        saveBalance()
    }
    
    func spendCredits(_ amount: Int) throws {
        guard canAfford(amount) else {
            throw CreditError.insufficientBalance
        }
        currentBalance -= amount
        saveBalance()
    }
    
    func canAfford(_ amount: Int) -> Bool {
        currentBalance >= amount
    }
    
    private func loadBalance() {
        currentBalance = UserDefaults.standard.integer(forKey: "creditBalance")
    }
    
    private func saveBalance() {
        UserDefaults.standard.set(currentBalance, forKey: "creditBalance")
    }
}

enum CreditError: LocalizedError {
    case insufficientBalance
    
    var errorDescription: String? {
        switch self {
        case .insufficientBalance:
            return "Not enough credits. Complete habits to earn more!"
        }
    }
}
```

#### 4.2.3 AppMonitor (Soft-Blocking Core)

```swift
protocol AppMonitorProtocol {
    func startMonitoring(blockedApps: [String])
    func stopMonitoring()
    var shouldShowIntervention: AnyPublisher<String, Never> { get } // Emits app bundle ID
}

final class AppMonitor: AppMonitorProtocol, ObservableObject {
    private let interventionSubject = PassthroughSubject<String, Never>()
    var shouldShowIntervention: AnyPublisher<String, Never> {
        interventionSubject.eraseToAnyPublisher()
    }
    
    private var blockedApps: Set<String> = []
    private var lastActiveApp: String?
    private var scenePhaseSubscriber: AnyCancellable?
    
    func startMonitoring(blockedApps: [String]) {
        self.blockedApps = Set(blockedApps)
        
        // Monitor when app returns from background
        scenePhaseSubscriber = NotificationCenter.default
            .publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.checkForBlockedApp()
            }
    }
    
    private func checkForBlockedApp() {
        // Detect which app user came from (requires URL scheme detection)
        // In real implementation, this would check if user returned from a blocked app
        
        // For now, we'll use a heuristic: check time since last active
        // If >5 seconds, likely switched to another app
        
        // This is simplified - actual implementation would need:
        // 1. Universal Links from blocked apps
        // 2. Background refresh to check elapsed time
        // 3. Local notification when unlock expires
        
        // Placeholder trigger
        if let suspectedApp = detectBlockedAppUsage() {
            interventionSubject.send(suspectedApp)
        }
    }
    
    private func detectBlockedAppUsage() -> String? {
        // TODO: Implement detection logic
        // Could use:
        // - Time-based heuristics
        // - URL scheme callbacks
        // - Screen Time API query (delayed)
        return nil
    }
    
    func stopMonitoring() {
        scenePhaseSubscriber?.cancel()
        blockedApps.removeAll()
    }
}
```

#### 4.2.4 InterventionController

```swift
struct UnlockOption {
    let duration: TimeInterval // in seconds
    let cost: Int // credits
    let title: String
}

protocol InterventionControllerProtocol {
    func getUnlockOptions() -> [UnlockOption]
    func purchaseUnlock(_ option: UnlockOption, for appID: String) async throws
    func checkActiveUnlock(for appID: String) -> UnlockSession?
}

final class InterventionController: InterventionControllerProtocol {
    private let creditEngine: CreditEngineProtocol
    private let sessionRepository: FocusSessionRepositoryProtocol
    
    init(creditEngine: CreditEngineProtocol = CreditEngine(),
         sessionRepository: FocusSessionRepositoryProtocol = FocusSessionRepository()) {
        self.creditEngine = creditEngine
        self.sessionRepository = sessionRepository
    }
    
    func getUnlockOptions() -> [UnlockOption] {
        [
            UnlockOption(duration: 5 * 60, cost: 3, title: "5 minutes"),
            UnlockOption(duration: 15 * 60, cost: 8, title: "15 minutes"),
            UnlockOption(duration: 30 * 60, cost: 15, title: "30 minutes")
        ]
    }
    
    func purchaseUnlock(_ option: UnlockOption, for appID: String) async throws {
        // 1. Deduct credits
        try creditEngine.spendCredits(option.cost)
        
        // 2. Create unlock session
        let session = sessionRepository.createSession(
            appID: appID,
            duration: option.duration,
            cost: option.cost
        )
        
        // 3. Schedule expiration notification
        scheduleExpirationNotification(for: session)
        
        Logger.info("Unlocked \(appID) for \(option.duration)s")
    }
    
    func checkActiveUnlock(for appID: String) -> UnlockSession? {
        sessionRepository.getActiveSession(for: appID)
    }
    
    private func scheduleExpirationNotification(for session: UnlockSession) {
        let content = UNMutableNotificationContent()
        content.title = "Unlock Expired"
        content.body = "Your focus session has ended. Return to mindful habits!"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: session.duration,
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: "unlock_\(session.id)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
}

struct UnlockSession {
    let id: UUID
    let appID: String
    let startTime: Date
    let duration: TimeInterval
    let cost: Int
    
    var expiresAt: Date {
        startTime.addingTimeInterval(duration)
    }
    
    var isActive: Bool {
        Date() < expiresAt
    }
}
```

---

### 4.3 Presentation Layer

#### 4.3.1 ViewModel Pattern

```swift
protocol ViewModelProtocol: ObservableObject {
    associatedtype State
    associatedtype Action
    
    var state: State { get }
    func send(_ action: Action)
}

// Example: HabitListViewModel
final class HabitListViewModel: ViewModelProtocol {
    enum State {
        case idle
        case loading
        case loaded([HabitModel])
        case error(Error)
    }
    
    enum Action {
        case loadHabits
        case completeHabit(UUID, UIImage?)
        case deleteHabit(UUID)
    }
    
    @Published private(set) var state: State = .idle
    @Published var habits: [HabitModel] = []
    
    private let habitManager: HabitManagementProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(habitManager: HabitManagementProtocol = HabitManager()) {
        self.habitManager = habitManager
    }
    
    func send(_ action: Action) {
        switch action {
        case .loadHabits:
            loadHabits()
        case .completeHabit(let id, let proof):
            completeHabit(id: id, proof: proof)
        case .deleteHabit(let id):
            deleteHabit(id: id)
        }
    }
    
    private func loadHabits() {
        state = .loading
        let habits = habitManager.getActiveHabits()
        self.habits = habits.map { HabitModel(from: $0) }
        state = .loaded(self.habits)
    }
    
    private func completeHabit(id: UUID, proof: UIImage?) {
        Task {
            do {
                guard let habit = habits.first(where: { $0.id == id }) else { return }
                let credits = try await habitManager.completeHabit(habit, proof: proof)
                
                await MainActor.run {
                    // Show success feedback
                    HapticManager.success()
                    loadHabits() // Refresh
                }
            } catch {
                await MainActor.run {
                    state = .error(error)
                }
            }
        }
    }
    
    private func deleteHabit(id: UUID) {
        // Implementation
    }
}
```

#### 4.3.2 View Example

```swift
struct HabitListView: View {
    @StateObject private var viewModel = HabitListViewModel()
    @State private var showingAddHabit = false
    
    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    ProgressView()
                case .loaded(let habits):
                    habitList(habits)
                case .error(let error):
                    ErrorView(error: error) {
                        viewModel.send(.loadHabits)
                    }
                }
            }
            .navigationTitle("Habits")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddHabit = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                HabitEditorView()
            }
        }
        .onAppear {
            viewModel.send(.loadHabits)
        }
    }
    
    private func habitList(_ habits: [HabitModel]) -> some View {
        List {
            ForEach(habits) { habit in
                HabitCard(habit: habit) {
                    viewModel.send(.completeHabit(habit.id, nil))
                }
            }
            .onDelete { indexSet in
                indexSet.forEach { index in
                    viewModel.send(.deleteHabit(habits[index].id))
                }
            }
        }
    }
}
```

---

## 5. Key Technical Decisions

### 5.1 State Management

**Choice**: Combine + @Published ViewModels  
**Rationale**:
- Native to SwiftUI
- Simpler than Redux/TCA for MVP
- Easy to test with mock publishers

**Alternative Considered**: The Composable Architecture (TCA)  
**Why Not**: Overhead for small team, longer learning curve

---

### 5.2 Dependency Injection

**Choice**: Protocol-based DI with default parameters  
**Example**:
```swift
init(habitManager: HabitManagementProtocol = HabitManager())
```

**Rationale**:
- Easy to mock for tests
- No third-party framework needed
- Clear dependency graph

---

### 5.3 Error Handling

**Choice**: Typed errors with LocalizedError  
**Pattern**:
```swift
enum HabitError: LocalizedError {
    case alreadyCompleted
    case invalidFrequency
    
    var errorDescription: String? {
        switch self {
        case .alreadyCompleted:
            return "You've already completed this habit today!"
        case .invalidFrequency:
            return "Invalid habit frequency selected."
        }
    }
}
```

**Rationale**: User-friendly messages, type-safe handling

---

### 5.4 Concurrency

**Choice**: Swift Concurrency (async/await)  
**Use Cases**:
- Network calls (CloudKit sync)
- Heavy computations (analytics)
- File I/O (photo proof)

**Rationale**: Native, easier than Combine for async operations

---

### 5.5 Testing Strategy

**Unit Tests**: Services, Managers, ViewModels (80% coverage target)  
**UI Tests**: Critical flows (onboarding, habit completion, unlock purchase)  
**Integration Tests**: CoreData + CloudKit sync

---

## 6. Performance Optimizations

### 6.1 CoreData Optimizations
- Use batch fetch limits for large datasets
- Implement pagination for habit logs
- Use `NSFetchedResultsController` for real-time updates
- Enable lightweight migration for schema changes

### 6.2 UI Optimizations
- Lazy loading for list views
- Image caching for photo proofs
- Debounce search/filter inputs
- Use `@State` minimally, prefer `@StateObject` for ViewModels

### 6.3 Battery Optimizations
- Batch notifications instead of individual scheduling
- Use `.appRefresh` background task (not continuous monitoring)
- Minimize CoreData saves (batch operations)

---

## 7. Security Considerations

### 7.1 Data Encryption
- CoreData: Enable file protection (`.complete`)
- Keychain: Store sensitive tokens (subscription receipts)
- Photos: Encrypt before saving to disk

### 7.2 Authentication
- Use Sign in with Apple (user ID stored in Keychain)
- No password storage needed
- iCloud sync inherits Apple ID auth

### 7.3 Privacy
- Request permissions just-in-time (not upfront)
- Clear explanations in permission prompts
- Respect user opt-outs (no tracking fallback)

---

## 8. Third-Party Dependencies

**Goal**: Zero dependencies for MVP

**Considered**:
- ❌ Alamofire → Use native URLSession
- ❌ SDWebImage → Use native AsyncImage
- ❌ SwiftLint → Include as dev dependency only

**Accepted**:
- ✅ SwiftLint (dev): Code quality enforcement
- ✅ XCTest (native): Testing framework

---

## 9. API Integration Details

### 9.1 Screen Time API (Optional Hard Limits)

**Entitlements Required**:
```xml
<key>com.apple.developer.family-controls</key>
<true/>
```

**Setup**:
```swift
import FamilyControls

func requestScreenTimeAuthorization() async {
    do {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
    } catch {
        Logger.error("Screen Time authorization failed: \(error)")
    }
}
```

**Usage**: Only for users who enable "Strict Mode" in settings

---

### 9.2 StoreKit 2

**Products**:
- `focuscore.premium.monthly` ($4.99/month)
- `focuscore.premium.yearly` ($39.99/year, 33% off)

**Implementation**:
```swift
import StoreKit

func purchasePremium() async throws {
    let product = try await Product.products(for: ["focuscore.premium.monthly"]).first!
    let result = try await product.purchase()
    
    switch result {
    case .success(let verification):
        let transaction = try verification.payloadValue
        await transaction.finish()
        // Update user entitlements
    case .userCancelled, .pending:
        break
    @unknown default:
        break
    }
}
```

---

### 9.3 CloudKit Sync

**Container**: `iCloud.com.yourteam.FocusCore`

**Schema**:
- Automatic: CoreData entities sync via `NSPersistentCloudKitContainer`
- Manual conflict resolution for edge cases

**Privacy**: User controls sync via Settings toggle

---

## 10. Logging & Debugging

### 10.1 Logger Utility

```swift
import OSLog

enum Logger {
    private static let subsystem = Bundle.main.bundleIdentifier!
    
    static func info(_ message: String, category: String = "General") {
        let logger = OSLog(subsystem: subsystem, category: category)
        os_log(.info, log: logger, "%{public}@", message)
    }
    
    static func error(_ message: String, category: String = "General") {
        let logger = OSLog(subsystem: subsystem, category: category)
        os_log(.error, log: logger, "%{public}@", message)
    }
}
```

**Usage**:
```swift
Logger.info("Habit completed", category: "Habits")
Logger.error("Failed to sync: \(error)", category: "CloudKit")
```

---

## 11. Build Configurations

### 11.1 Schemes

- **Debug**: Local CoreData, verbose logging, no iCloud
- **Release**: Production CoreData, minimal logging, iCloud enabled
- **TestFlight**: Same as Release + analytics opt-in prompt

### 11.2 Feature Flags

```swift
enum FeatureFlags {
    static let cloudSyncEnabled = true
    static let screenTimeIntegration = false // Phase 2
    static let appleWatchSupport = false     // Phase 3
}
```

---

## 12. Migration Strategy

### 12.1 CoreData Migrations

**Version 1 → 2** (Example):
- Add `photoProof` field to `HabitLog`
- Lightweight migration (automatic)

**Version 2 → 3** (Example):
- Add `MoodEntry` entity
- Requires custom migration mapping

**Policy**: Always test migrations in TestFlight before App Store release

---

## 13. Accessibility

### 13.1 VoiceOver Support

- All buttons have `.accessibilityLabel`
- Charts provide `.accessibilityValue` summaries
- Intervention view announces "Focus Mode Active"

### 13.2 Dynamic Type

- Use `.font(.body)` instead of fixed sizes
- Test with XXL accessibility sizes

### 13.3 Reduce Motion

- Disable animations when `UIAccessibility.isReduceMotionEnabled`
- Show fade transitions instead of scale/rotate

---

## 14. Next Steps

1. **Implement CoreData Models** (see DataModel.md)
2. **Build Service Layer** (HabitManager, CreditEngine)
3. **Create ViewModels** with mock data
4. **Build UI Views** in parallel
5. **Write Unit Tests** alongside features
6. **Integration Testing** (CoreData + iCloud)
7. **UI Testing** (critical flows)
8. **TestFlight Beta** (50 users)
9. **App Store Submission**

---

## 15. Open Questions

- [ ] Should we support iPad from v1.0?
- [ ] Max photo proof size (storage constraints)?
- [ ] Localization: Which languages for launch? (EN, ZH?)
- [ ] Analytics: Apple Analytics only, or add Firebase?
- [ ] Backup strategy: Export/import user data?

---

**End of Technical Design Document**

