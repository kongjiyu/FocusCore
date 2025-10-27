# 🗓️ FocusCore — Detailed Development Plan

**Version**: 1.0  
**Date**: October 26, 2025  
**Author**: Development Team  
**Estimated Duration**: 13 weeks (3 months)  
**Status**: Ready to Execute

---

## 1. Overview

### 1.1 Development Approach

**Methodology**: Agile with 1-week sprints  
**Strategy**: Vertical slice implementation (full stack per feature)  
**Philosophy**: Build → Test → Iterate → Ship

### 1.2 Success Metrics

| Metric                  | Target          | Measurement Point         |
|-------------------------|-----------------|---------------------------|
| MVP Completion          | Week 8          | All core features working |
| Test Coverage           | ≥ 80%           | Weekly CI runs            |
| Beta Launch             | Week 10         | TestFlight availability   |
| App Store Submission    | Week 13         | Final review              |
| Crash-Free Rate         | ≥ 99%           | TestFlight metrics        |

### 1.3 Team Roles (If Solo, You Do All)

- **iOS Developer**: SwiftUI, CoreData, business logic
- **QA Tester**: Test execution, bug reporting (can be same person)
- **Designer**: UI/UX mockups (can use Figma templates)
- **Project Manager**: Task tracking, timeline management (can be you)

---

## 2. Phase-by-Phase Breakdown

### Phase Overview Timeline

```
Week 1-2:  Foundation & Setup ████████░░░░░░░░░░░░░░░░
Week 3-4:  Core Features (MVP) ░░░░░░░░████████░░░░░░░░
Week 5-6:  Advanced Features   ░░░░░░░░░░░░░░░░████████
Week 7-8:  Polish & Testing    ░░░░░░░░░░░░░░░░░░░░████
Week 9-10: Beta Testing        ░░░░░░░░░░░░░░░░░░░░░░██
Week 11-12: Bug Fixes & Opt    ░░░░░░░░░░░░░░░░░░░░░░░░
Week 13:   App Store Prep      ░░░░░░░░░░░░░░░░░░░░░░░░
```

---

## 3. PHASE 1: Foundation & Setup (Week 1-2)

### 3.1 Week 1: Project Infrastructure

#### Day 1: Environment Setup (4 hours)
**Tasks**:
- [ ] Install Xcode 15.4+, Homebrew, SwiftLint
- [ ] Create Xcode project with bundle ID `com.yourteam.focuscore`
- [ ] Set deployment target to iOS 17.0
- [ ] Configure build schemes (Debug, Release, Testing)
- [ ] Add build phase scripts (SwiftLint, auto-increment)
- [ ] Create `.gitignore` and `.swiftlint.yml`
- [ ] Initialize Git repository
- [ ] Create initial commit

**Output**: Working Xcode project that builds successfully

**Verification**:
```bash
# Should build without errors
xcodebuild -scheme FocusCore -destination 'platform=iOS Simulator,name=iPhone 15'
```

---

#### Day 2: Project Structure (6 hours)
**Tasks**:
- [ ] Create folder structure (App, Core, Features, Shared, Tests)
- [ ] Set up module organization:
  - `Core/Data/` - CoreData + Repositories
  - `Core/Domain/` - Models + Use Cases
  - `Core/Services/` - Business logic
  - `Features/` - UI per feature
  - `Shared/` - Components, Extensions, Utilities
- [ ] Create placeholder files for all modules (from TDD)
- [ ] Add `Info.plist` with privacy descriptions
- [ ] Configure entitlements (iCloud, Push Notifications, Sign in with Apple)

**Output**: Complete folder structure with empty files

**Files Created** (40+ files):
```
Core/Data/CoreDataStack.swift
Core/Data/Repositories/HabitRepository.swift
Core/Data/Repositories/FocusSessionRepository.swift
Core/Data/Repositories/MoodRepository.swift
Core/Services/HabitManager.swift
Core/Services/CreditEngine.swift
Core/Services/AppMonitor.swift
Core/Services/InterventionController.swift
... (see TechnicalDesign.md for full list)
```

---

#### Day 3-4: CoreData Schema (12 hours)
**Tasks**:
- [ ] Create `FocusCore.xcdatamodeld` file
- [ ] Add 8 entities with attributes (from DataModel.md):
  - UserProfile (8 attributes)
  - Habit (14 attributes)
  - HabitLog (5 attributes)
  - FocusSession (9 attributes)
  - AppBlockRule (8 attributes)
  - MoodEntry (8 attributes)
  - CreditTransaction (9 attributes)
  - FocusModeSchedule (9 attributes)
- [ ] Define relationships between entities
- [ ] Set delete rules (cascade, nullify)
- [ ] Add indexes for performance
- [ ] Generate NSManagedObject subclasses
- [ ] Implement CoreDataStack.swift
- [ ] Write unit tests for CoreDataStack

**Output**: Complete CoreData model + working persistent container

**Test**:
```swift
final class CoreDataStackTests: XCTestCase {
    func testPersistentContainer_Loads() {
        let stack = CoreDataStack.shared
        XCTAssertNotNil(stack.viewContext)
    }
    
    func testSaveContext_Succeeds() {
        let habit = Habit(context: CoreDataStack.shared.viewContext)
        habit.id = UUID()
        habit.name = "Test Habit"
        
        XCTAssertNoThrow(try CoreDataStack.shared.viewContext.save())
    }
}
```

---

#### Day 5: Repository Layer (8 hours)
**Tasks**:
- [ ] Implement `HabitRepository` (CRUD operations)
- [ ] Implement `FocusSessionRepository`
- [ ] Implement `MoodRepository`
- [ ] Create protocol definitions (`HabitRepositoryProtocol`, etc.)
- [ ] Write unit tests for each repository (15+ tests)
- [ ] Add mock repositories for testing

**Output**: Data access layer with 90%+ test coverage

**Example Implementation**:
```swift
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
    
    func create(_ model: HabitModel) -> Habit {
        let habit = Habit(context: context)
        habit.id = model.id
        habit.name = model.name
        habit.frequency = model.frequency.rawValue
        habit.creditValue = Int16(model.creditValue)
        habit.isActive = true
        habit.createdAt = Date()
        try? context.save()
        return habit
    }
    
    // ... other CRUD methods
}
```

**Tests**:
```swift
final class HabitRepositoryTests: XCTestCase {
    var repository: HabitRepository!
    
    func testFetchAll_ReturnsAllHabits() { }
    func testCreate_PersistsHabit() { }
    func testUpdate_ModifiesHabit() { }
    func testDelete_RemovesHabit() { }
}
```

---

### 3.2 Week 2: Core Services Layer

#### Day 6-7: CreditEngine (12 hours)
**Tasks**:
- [ ] Implement `CreditEngine.swift`
- [ ] Add credit calculation logic (base + streak bonus)
- [ ] Implement daily cap (100 credits/day)
- [ ] Add balance persistence (UserDefaults + CoreData sync)
- [ ] Create `CreditTransaction` logging
- [ ] Write 20+ unit tests covering:
  - Earning credits (various streak levels)
  - Spending credits (sufficient/insufficient balance)
  - Daily cap enforcement
  - Balance persistence
  - Transaction history

**Output**: Fully tested credit system

**Implementation**:
```swift
final class CreditEngine: CreditEngineProtocol, ObservableObject {
    @Published private(set) var currentBalance: Int = 0
    private let maxDailyCredits = 100
    private var creditsEarnedToday = 0
    private var lastResetDate: Date?
    
    func calculateCredits(baseValue: Int, streak: Int) -> Int {
        checkDailyReset()
        
        // Bonus: +10% per 5-day streak milestone
        let streakBonus = (streak / 5) * baseValue / 10
        let total = baseValue + streakBonus
        
        // Cap daily earnings
        let remaining = maxDailyCredits - creditsEarnedToday
        return min(total, max(0, remaining))
    }
    
    func addCredits(_ amount: Int) {
        currentBalance += amount
        creditsEarnedToday += amount
        saveBalance()
        logTransaction(amount: amount, type: .earned)
    }
    
    func spendCredits(_ amount: Int) throws {
        guard canAfford(amount) else {
            throw CreditError.insufficientBalance
        }
        currentBalance -= amount
        saveBalance()
        logTransaction(amount: -amount, type: .spent)
    }
    
    private func checkDailyReset() {
        if !Calendar.current.isDateInToday(lastResetDate ?? .distantPast) {
            creditsEarnedToday = 0
            lastResetDate = Date()
        }
    }
    
    // ... persistence methods
}
```

**Tests**:
```swift
final class CreditEngineTests: XCTestCase {
    func testCalculateCredits_NoStreak_ReturnsBaseValue()
    func testCalculateCredits_Streak5_AppliesBonus()
    func testAddCredits_UpdatesBalance()
    func testSpendCredits_SufficientBalance_Succeeds()
    func testSpendCredits_InsufficientBalance_ThrowsError()
    func testDailyCap_ExceedsLimit_CapsCredits()
    func testDailyReset_NewDay_ResetsEarnings()
}
```

---

#### Day 8-9: HabitManager (12 hours)
**Tasks**:
- [ ] Implement `HabitManager.swift`
- [ ] Add habit creation with validation
- [ ] Implement habit completion logic
- [ ] Add streak calculation & validation
- [ ] Integrate with CreditEngine
- [ ] Handle photo proof storage (encrypt)
- [ ] Write 25+ unit tests

**Output**: Complete habit management system

**Key Methods**:
```swift
final class HabitManager: HabitManagementProtocol {
    private let repository: HabitRepositoryProtocol
    private let creditEngine: CreditEngineProtocol
    
    func createHabit(name: String, frequency: HabitFrequency, creditValue: Int) async throws -> Habit {
        // Validate inputs
        guard !name.isEmpty, name.count <= 50 else {
            throw HabitError.invalidName
        }
        guard (1...50).contains(creditValue) else {
            throw HabitError.invalidCreditValue
        }
        
        let model = HabitModel(
            id: UUID(),
            name: name,
            frequency: frequency,
            creditValue: creditValue
        )
        
        return repository.create(model)
    }
    
    func completeHabit(_ habit: Habit, proof: UIImage?) async throws -> Int {
        // 1. Validate not completed today
        guard !isCompletedToday(habit) else {
            throw HabitError.alreadyCompleted
        }
        
        // 2. Create log entry
        let log = HabitLog(context: repository.context)
        log.id = UUID()
        log.completedAt = Date()
        log.habit = habit
        
        if let proof = proof {
            log.photoProof = try encryptPhoto(proof)
        }
        
        // 3. Update streak
        habit.currentStreak += 1
        if habit.currentStreak > habit.longestStreak {
            habit.longestStreak = habit.currentStreak
        }
        habit.lastCompletedAt = Date()
        
        // 4. Calculate and award credits
        let creditsEarned = creditEngine.calculateCredits(
            baseValue: Int(habit.creditValue),
            streak: Int(habit.currentStreak)
        )
        log.creditsEarned = Int16(creditsEarned)
        creditEngine.addCredits(creditsEarned)
        
        // 5. Save
        try repository.context.save()
        
        return creditsEarned
    }
    
    func validateStreak(for habit: Habit) -> Bool {
        guard let lastCompleted = habit.lastCompletedAt else { return false }
        
        switch HabitFrequency(rawValue: habit.frequency)! {
        case .daily:
            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
            return Calendar.current.isDate(lastCompleted, inSameDayAs: yesterday) ||
                   Calendar.current.isDateInToday(lastCompleted)
        case .weekly:
            return Date().timeIntervalSince(lastCompleted) <= 7 * 24 * 60 * 60
        case .custom:
            return true
        }
    }
}
```

---

#### Day 10: AppMonitor & InterventionController (8 hours)
**Tasks**:
- [ ] Implement `AppMonitor.swift` (app lifecycle tracking)
- [ ] Create `InterventionController.swift` (unlock logic)
- [ ] Add background task for monitoring
- [ ] Implement session timer logic
- [ ] Write 15+ unit tests

**Output**: Soft-blocking infrastructure

**Implementation**:
```swift
final class AppMonitor: AppMonitorProtocol, ObservableObject {
    private let interventionSubject = PassthroughSubject<String, Never>()
    var shouldShowIntervention: AnyPublisher<String, Never> {
        interventionSubject.eraseToAnyPublisher()
    }
    
    private var blockedApps: Set<String> = []
    
    func startMonitoring(blockedApps: [String]) {
        self.blockedApps = Set(blockedApps)
        
        // Listen for app becoming active
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(checkForBlockedApp),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }
    
    @objc private func checkForBlockedApp() {
        // In production, this would detect which app user came from
        // For MVP, user manually triggers via deep link or URL scheme
    }
}

final class InterventionController: InterventionControllerProtocol {
    struct UnlockOption {
        let duration: TimeInterval
        let cost: Int
        let title: String
    }
    
    func getUnlockOptions() -> [UnlockOption] {
        [
            UnlockOption(duration: 5 * 60, cost: 3, title: "5 minutes"),
            UnlockOption(duration: 15 * 60, cost: 8, title: "15 minutes"),
            UnlockOption(duration: 30 * 60, cost: 15, title: "30 minutes")
        ]
    }
    
    func purchaseUnlock(_ option: UnlockOption, for appID: String) async throws {
        try creditEngine.spendCredits(option.cost)
        
        let session = sessionRepository.createSession(
            appID: appID,
            duration: option.duration,
            cost: option.cost
        )
        
        scheduleExpirationNotification(for: session)
    }
}
```

---

## 4. PHASE 2: Core Features - MVP (Week 3-4)

### 4.1 Week 3: UI Foundation

#### Day 11-12: App Shell & Navigation (12 hours)
**Tasks**:
- [ ] Create `FocusCoreApp.swift` (app entry point)
- [ ] Implement tab bar navigation (Home, Habits, Focus, Analytics, Settings)
- [ ] Create navigation router/coordinator
- [ ] Add placeholder views for each tab
- [ ] Implement app lifecycle management
- [ ] Add dark mode support
- [ ] Write UI tests for navigation

**Output**: Complete app shell with working navigation

**Implementation**:
```swift
@main
struct FocusCoreApp: App {
    @StateObject private var creditEngine = CreditEngine()
    @StateObject private var habitManager = HabitManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(creditEngine)
                .environmentObject(habitManager)
                .onAppear {
                    setupApp()
                }
        }
    }
    
    private func setupApp() {
        // Check onboarding status
        if !UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") {
            // Show onboarding
        }
    }
}

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            HabitListView()
                .tabItem {
                    Label("Habits", systemImage: "list.bullet")
                }
                .tag(1)
            
            FocusModeView()
                .tabItem {
                    Label("Focus", systemImage: "brain.head.profile")
                }
                .tag(2)
            
            AnalyticsView()
                .tabItem {
                    Label("Analytics", systemImage: "chart.bar.fill")
                }
                .tag(3)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
    }
}
```

---

#### Day 13-14: Habit List & Creation (12 hours)
**Tasks**:
- [ ] Create `HabitListView.swift`
- [ ] Implement `HabitListViewModel.swift`
- [ ] Create `HabitCard` component
- [ ] Build `HabitEditorView` (create/edit form)
- [ ] Add icon picker (SF Symbols)
- [ ] Implement color picker
- [ ] Add photo proof toggle
- [ ] Write UI tests for habit CRUD

**Output**: Fully functional habit management UI

**ViewModel**:
```swift
final class HabitListViewModel: ObservableObject {
    enum State {
        case idle
        case loading
        case loaded([HabitModel])
        case error(Error)
    }
    
    @Published private(set) var state: State = .idle
    @Published var habits: [HabitModel] = []
    
    private let habitManager: HabitManagementProtocol
    private var cancellables = Set<AnyCancellable>()
    
    func loadHabits() {
        state = .loading
        let fetchedHabits = habitManager.getActiveHabits()
        habits = fetchedHabits.map { HabitModel(from: $0) }
        state = .loaded(habits)
    }
    
    func completeHabit(_ id: UUID, proof: UIImage?) {
        Task {
            do {
                guard let habit = habits.first(where: { $0.id == id }) else { return }
                let credits = try await habitManager.completeHabit(habit, proof: proof)
                
                await MainActor.run {
                    loadHabits() // Refresh
                    showSuccessAlert(credits: credits)
                }
            } catch {
                await MainActor.run {
                    state = .error(error)
                }
            }
        }
    }
}
```

**View**:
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
                    ErrorView(error: error)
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
            viewModel.loadHabits()
        }
    }
    
    private func habitList(_ habits: [HabitModel]) -> some View {
        List {
            ForEach(habits) { habit in
                HabitCard(habit: habit) {
                    viewModel.completeHabit(habit.id, proof: nil)
                }
            }
            .onDelete { indexSet in
                // Delete logic
            }
        }
    }
}
```

**Habit Card Component**:
```swift
struct HabitCard: View {
    let habit: HabitModel
    let onComplete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: habit.iconName)
                .font(.title)
                .foregroundStyle(Color(hex: habit.colorHex))
                .frame(width: 50, height: 50)
                .background(Color(hex: habit.colorHex).opacity(0.2))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.headline)
                
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text("\(habit.currentStreak) day streak")
                        .font(.caption)
                }
                
                Text("\(habit.creditValue) credits")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button {
                onComplete()
            } label: {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.green)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 8)
    }
}
```

---

### 4.2 Week 4: Intervention & Home View

#### Day 15-16: Intervention View (12 hours)
**Tasks**:
- [ ] Create `InterventionView.swift` (full-screen overlay)
- [ ] Implement `InterventionViewModel.swift`
- [ ] Add unlock options UI (5 min, 15 min, 30 min)
- [ ] Create "Reflect & Exit" flow (bonus credits)
- [ ] Add countdown timer display
- [ ] Implement credit deduction
- [ ] Add animations & haptic feedback
- [ ] Write UI tests

**Output**: Complete soft-blocking intervention system

**Implementation**:
```swift
struct InterventionView: View {
    @StateObject private var viewModel: InterventionViewModel
    @Environment(\.dismiss) private var dismiss
    
    let appName: String
    
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [.blue.opacity(0.8), .purple.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 32) {
                // Brain icon with animation
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 80))
                    .foregroundStyle(.white)
                    .symbolEffect(.pulse)
                
                VStack(spacing: 12) {
                    Text("Take a Mindful Pause")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                    
                    Text("You're about to open \(appName)")
                        .font(.headline)
                        .foregroundStyle(.white.opacity(0.8))
                }
                
                // Credit balance
                CreditBadge(amount: viewModel.currentBalance)
                
                // Unlock options
                VStack(spacing: 16) {
                    ForEach(viewModel.unlockOptions, id: \.duration) { option in
                        UnlockOptionCard(option: option) {
                            viewModel.purchaseUnlock(option)
                        }
                    }
                }
                .padding()
                
                // Reflect & Exit (bonus)
                Button {
                    viewModel.reflectAndExit()
                } label: {
                    VStack(spacing: 8) {
                        Text("Reflect & Exit")
                            .font(.headline)
                        Text("+2 bonus credits")
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.white.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            .padding()
        }
    }
}

struct UnlockOptionCard: View {
    let option: UnlockOption
    let onSelect: () -> Void
    
    var body: some View {
        Button {
            onSelect()
        } label: {
            HStack {
                VStack(alignment: .leading) {
                    Text(option.title)
                        .font(.headline)
                    Text("\(option.cost) credits")
                        .font(.caption)
                }
                Spacer()
                Image(systemName: "arrow.right")
            }
            .foregroundStyle(.white)
            .padding()
            .background(.white.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
```

---

#### Day 17-18: Home View & Dashboard (12 hours)
**Tasks**:
- [ ] Create `HomeView.swift`
- [ ] Implement `HomeViewModel.swift`
- [ ] Add brain avatar (changes based on streaks/screen time)
- [ ] Display today's stats (credits, habits completed)
- [ ] Show active unlock sessions
- [ ] Add quick action buttons
- [ ] Implement pull-to-refresh
- [ ] Write UI tests

**Output**: Engaging home dashboard

**Implementation**:
```swift
struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Brain Avatar
                    BrainAvatarView(
                        energy: viewModel.brainEnergy,
                        mood: viewModel.brainMood
                    )
                    .frame(height: 200)
                    
                    // Stats Cards
                    HStack(spacing: 16) {
                        StatCard(
                            title: "Credits",
                            value: "\(viewModel.currentBalance)",
                            icon: "star.fill",
                            color: .yellow
                        )
                        
                        StatCard(
                            title: "Streak",
                            value: "\(viewModel.longestStreak)",
                            icon: "flame.fill",
                            color: .orange
                        )
                    }
                    
                    // Today's Habits
                    TodayHabitsSection(habits: viewModel.todayHabits)
                    
                    // Active Unlock Sessions
                    if let activeSession = viewModel.activeSession {
                        ActiveSessionCard(session: activeSession)
                    }
                    
                    // Quick Actions
                    QuickActionsSection()
                }
                .padding()
            }
            .navigationTitle("FocusCore")
            .refreshable {
                await viewModel.refresh()
            }
        }
        .onAppear {
            viewModel.loadData()
        }
    }
}

struct BrainAvatarView: View {
    let energy: Double // 0-1
    let mood: String // "happy", "neutral", "tired"
    
    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Image(systemName: "brain.head.profile")
                .font(.system(size: 80))
                .foregroundStyle(.white)
                .symbolEffect(.bounce, value: energy)
        }
    }
    
    private var gradientColors: [Color] {
        switch mood {
        case "happy": return [.green, .blue]
        case "tired": return [.orange, .red]
        default: return [.blue, .purple]
        }
    }
}
```

---

## 5. PHASE 3: Advanced Features (Week 5-6)

### 5.1 Week 5: Analytics & Mood Tracking

#### Day 19-20: Mood Check-In (10 hours)
**Tasks**:
- [ ] Create `MoodCheckInView.swift`
- [ ] Add mood slider (1-5) with emoji picker
- [ ] Implement note field (optional)
- [ ] Add screen time estimation
- [ ] Save to CoreData via `MoodRepository`
- [ ] Schedule daily reminder notification
- [ ] Write tests

**Output**: Mood tracking feature

---

#### Day 21-22: Analytics Dashboard (14 hours)
**Tasks**:
- [ ] Create `AnalyticsView.swift`
- [ ] Implement `AnalyticsViewModel.swift`
- [ ] Build credit trend chart (Swift Charts)
- [ ] Create mood vs screen time correlation chart
- [ ] Add weekly summary card
- [ ] Implement streak calendar view
- [ ] Add time saved calculator
- [ ] Write tests

**Output**: Data visualization dashboard

**Charts Example**:
```swift
import Charts

struct CreditTrendChart: View {
    let data: [CreditDataPoint]
    
    var body: some View {
        Chart(data) { point in
            LineMark(
                x: .value("Date", point.date),
                y: .value("Credits", point.amount)
            )
            .foregroundStyle(.blue)
            .interpolationMethod(.catmullRom)
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
        .frame(height: 200)
    }
}
```

---

### 5.2 Week 6: Settings & Polish

#### Day 23-24: Settings & Preferences (12 hours)
**Tasks**:
- [ ] Create `SettingsView.swift`
- [ ] Add theme selector (light/dark/auto)
- [ ] Implement notification preferences
- [ ] Add iCloud sync toggle
- [ ] Create data export feature
- [ ] Add about/help section
- [ ] Implement account deletion
- [ ] Write tests

---

#### Day 25-26: Notifications & Background Tasks (12 hours)
**Tasks**:
- [ ] Implement `NotificationManager.swift`
- [ ] Schedule habit reminders
- [ ] Add unlock expiration notifications
- [ ] Create motivational streak notifications
- [ ] Set up background refresh
- [ ] Handle notification actions
- [ ] Test on device (notifications require physical device)

**Implementation**:
```swift
final class NotificationManager {
    func scheduleHabitReminder(for habit: Habit, at time: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Time for \(habit.name)!"
        content.body = "Complete your habit to earn \(habit.creditValue) credits"
        content.sound = .default
        content.badge = 1
        
        let dateComponents = Calendar.current.dateComponents(
            [.hour, .minute],
            from: time
        )
        let trigger = UNCalendarNotificationTrigger(
            dateMatching: dateComponents,
            repeats: true
        )
        
        let request = UNNotificationRequest(
            identifier: "habit_\(habit.id!)",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
}
```

---

## 6. PHASE 4: Polish & Testing (Week 7-8)

### 6.1 Week 7: UI Polish & Animations

#### Day 27-28: Animations & Transitions (12 hours)
**Tasks**:
- [ ] Add habit completion animation (confetti effect)
- [ ] Implement smooth tab transitions
- [ ] Create loading states with skeleton views
- [ ] Add haptic feedback throughout
- [ ] Polish button press states
- [ ] Implement pull-to-refresh animations
- [ ] Add empty state illustrations

**Example**:
```swift
struct ConfettiView: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            ForEach(0..<50) { i in
                Circle()
                    .fill(Color.random)
                    .frame(width: 10, height: 10)
                    .offset(
                        x: animate ? .random(in: -200...200) : 0,
                        y: animate ? .random(in: -400...0) : 0
                    )
                    .opacity(animate ? 0 : 1)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 2)) {
                animate = true
            }
        }
    }
}
```

---

#### Day 29-30: Accessibility (12 hours)
**Tasks**:
- [ ] Add VoiceOver labels to all interactive elements
- [ ] Test with VoiceOver enabled
- [ ] Support Dynamic Type (all text scales)
- [ ] Add high contrast mode support
- [ ] Ensure 4.5:1 color contrast ratio
- [ ] Test with Accessibility Inspector
- [ ] Add accessibility hints
- [ ] Write accessibility UI tests

**Example**:
```swift
Button {
    completeHabit()
} label: {
    Image(systemName: "checkmark.circle.fill")
}
.accessibilityLabel("Complete habit")
.accessibilityHint("Double tap to mark this habit as complete and earn credits")
.accessibilityValue("Current streak: \(habit.currentStreak) days")
```

---

### 6.2 Week 8: Testing & Bug Fixes

#### Day 31-32: Unit Test Coverage (12 hours)
**Tasks**:
- [ ] Write missing unit tests (target: 80% coverage)
- [ ] Test all ViewModels
- [ ] Test all Services
- [ ] Test all Repositories
- [ ] Run code coverage report
- [ ] Fix failing tests
- [ ] Add edge case tests

**Check Coverage**:
```bash
xcodebuild test -scheme FocusCore -enableCodeCoverage YES
xcov --scheme FocusCore --minimum_coverage_percentage 80
```

---

#### Day 33-34: UI Testing & Integration Tests (12 hours)
**Tasks**:
- [ ] Write UI tests for critical flows:
  - Onboarding
  - Create habit
  - Complete habit
  - Unlock app (intervention)
  - View analytics
- [ ] Test navigation
- [ ] Test error states
- [ ] Run on multiple simulators (SE, 15, 15 Pro Max)
- [ ] Fix UI bugs

---

#### Day 35-36: Performance Optimization (12 hours)
**Tasks**:
- [ ] Profile app launch time (target: <3s)
- [ ] Optimize CoreData queries
- [ ] Add image caching for photo proofs
- [ ] Reduce memory usage
- [ ] Test on older devices (iPhone SE)
- [ ] Fix memory leaks (Instruments Leaks)
- [ ] Optimize animations (60 FPS)

**Profiling**:
```bash
# Time Profiler
# Allocations
# Leaks
# Energy Log
```

---

## 7. PHASE 5: Beta Testing (Week 9-10)

### 7.1 Week 9: Internal Beta

#### Day 37-38: TestFlight Setup (8 hours)
**Tasks**:
- [ ] Create App Store Connect record
- [ ] Upload first build via Xcode
- [ ] Add beta testers (5 internal)
- [ ] Write beta testing instructions
- [ ] Set up feedback collection
- [ ] Monitor crash reports

**Upload**:
```bash
xcodebuild archive -scheme FocusCore -archivePath ./build/FocusCore.xcarchive
xcodebuild -exportArchive -archivePath ./build/FocusCore.xcarchive -exportPath ./build/IPA -exportOptionsPlist ExportOptions.plist
```

---

#### Day 39-42: Internal Testing & Fixes (16 hours)
**Tasks**:
- [ ] Daily builds to TestFlight
- [ ] Collect feedback from team
- [ ] Fix critical bugs
- [ ] Improve UX based on feedback
- [ ] Re-test fixes
- [ ] Update build notes

---

### 7.2 Week 10: Closed Beta

#### Day 43-44: Expand Beta (8 hours)
**Tasks**:
- [ ] Invite 20 external testers (friends/family)
- [ ] Send beta testing guide
- [ ] Set up feedback form
- [ ] Monitor daily active users
- [ ] Track feature usage

---

#### Day 45-48: Beta Feedback & Iteration (16 hours)
**Tasks**:
- [ ] Daily check of feedback
- [ ] Prioritize bugs (P0, P1, P2)
- [ ] Fix critical bugs (P0)
- [ ] Implement high-value UX improvements
- [ ] Release updated builds
- [ ] Survey satisfaction (target: 4.5/5)

---

## 8. PHASE 6: Finalization (Week 11-12)

### 8.1 Week 11: Bug Fixes & Optimization

#### Day 49-52: Final Polishing (16 hours)
**Tasks**:
- [ ] Fix all P0 and P1 bugs
- [ ] Optimize performance bottlenecks
- [ ] Improve error messages
- [ ] Add missing analytics events
- [ ] Update all copy/text
- [ ] Create onboarding tutorial
- [ ] Test on iOS 17.0, 17.5, 18.0

---

#### Day 53-54: Code Cleanup (10 hours)
**Tasks**:
- [ ] Remove dead code
- [ ] Fix all SwiftLint warnings
- [ ] Update comments/documentation
- [ ] Refactor complex methods
- [ ] Review TODO/FIXME tags
- [ ] Final code review

---

### 8.2 Week 12: App Store Preparation

#### Day 55-56: Assets & Metadata (12 hours)
**Tasks**:
- [ ] Create app icon (1024x1024)
- [ ] Take App Store screenshots (6.7", 6.5", 5.5")
- [ ] Write app description
- [ ] Create promotional text
- [ ] List keywords
- [ ] Write release notes
- [ ] Create privacy policy
- [ ] Film app preview video (optional)

**Screenshots Needed**:
- iPhone 6.7" (15 Pro Max): 5 screenshots
- iPhone 6.5" (15 Plus): 5 screenshots
- iPhone 5.5" (8 Plus): 5 screenshots

---

#### Day 57-58: Privacy & Compliance (8 hours)
**Tasks**:
- [ ] Create privacy manifest
- [ ] Fill out App Store privacy form
- [ ] Add required usage descriptions to Info.plist
- [ ] Review App Store guidelines
- [ ] Ensure GDPR compliance
- [ ] Add terms of service
- [ ] Prepare for review questions

**Info.plist Descriptions**:
```xml
<key>NSCameraUsageDescription</key>
<string>Take photos to verify habit completion</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Save proof photos for your habits</string>

<key>NSUserTrackingUsageDescription</key>
<string>We don't track you! This permission is not used.</string>
```

---

#### Day 59-60: Final Testing & Submission (10 hours)
**Tasks**:
- [ ] Run full regression test suite
- [ ] Test on production build
- [ ] Verify all entitlements
- [ ] Check code signing
- [ ] Create release build
- [ ] Upload to App Store Connect
- [ ] Submit for review
- [ ] Monitor review status

---

## 9. PHASE 7: App Store Review (Week 13)

### 9.1 Week 13: Review & Launch

#### Day 61-65: Review Period (varies)
**Tasks**:
- [ ] Monitor review status (typically 1-3 days)
- [ ] Respond to reviewer questions promptly
- [ ] Fix rejection issues if any
- [ ] Resubmit if needed
- [ ] Prepare for launch day

**Common Rejection Reasons**:
- Crash on launch
- Missing privacy descriptions
- Incomplete metadata
- Guideline violations
- Bugs in core features

---

#### Day 66-67: Launch Day! 🚀
**Tasks**:
- [ ] Release app to App Store
- [ ] Post on social media
- [ ] Email beta testers
- [ ] Monitor crash reports
- [ ] Respond to reviews
- [ ] Track downloads

---

## 10. Development Best Practices

### 10.1 Daily Workflow

**Morning** (30 min):
- [ ] Pull latest from `develop`
- [ ] Review PRs from team
- [ ] Check TestFlight feedback
- [ ] Prioritize today's tasks

**Development** (6-7 hours):
- [ ] Work on 1-2 features max
- [ ] Write tests alongside code (TDD)
- [ ] Commit frequently (atomic commits)
- [ ] Run tests before committing

**End of Day** (30 min):
- [ ] Push code to feature branch
- [ ] Create PR if feature complete
- [ ] Update task tracker
- [ ] Document blockers

---

### 10.2 Weekly Rhythm

**Monday**:
- Sprint planning
- Review last week's progress
- Set goals for current week

**Wednesday**:
- Mid-week check-in
- Adjust priorities if needed
- Demo progress to stakeholders

**Friday**:
- Code freeze at 3pm
- Full regression testing
- Sprint retrospective
- Deploy to TestFlight

---

### 10.3 Code Quality Gates

**Before Committing**:
```bash
# 1. Lint
swiftlint

# 2. Build
xcodebuild -scheme FocusCore

# 3. Test
xcodebuild test -scheme FocusCore

# 4. Check coverage
xcov --scheme FocusCore --minimum_coverage_percentage 80
```

**Before Merging PR**:
- [ ] CI passes (GitHub Actions)
- [ ] Code review approved
- [ ] No merge conflicts
- [ ] Tests added for new code
- [ ] Documentation updated

---

## 11. Risk Management

### 11.1 Potential Blockers

| Risk                          | Probability | Impact | Mitigation                           |
|------------------------------|-------------|--------|--------------------------------------|
| CoreData migration issues     | Medium      | High   | Test migrations early, keep backups  |
| CloudKit sync bugs            | High        | Medium | Make sync optional, local-first      |
| App Store rejection           | Low         | High   | Follow guidelines, test thoroughly   |
| Performance on older devices  | Medium      | Medium | Test on iPhone SE, optimize early    |
| Scope creep                   | High        | Medium | Stick to MVP, defer non-essential    |

### 11.2 Contingency Plans

**If behind schedule**:
- Cut non-essential features (analytics, mood tracking → v1.1)
- Extend beta period instead of rushing
- Push App Store submission by 1 week

**If critical bug found in beta**:
- Hot-fix within 24 hours
- Re-test full regression
- Push updated build to TestFlight

**If App Store rejected**:
- Read rejection reason carefully
- Fix issue within 48 hours
- Resubmit with detailed explanation

---

## 12. Success Criteria

### 12.1 MVP Launch Checklist

**Functionality**:
- [ ] Users can create/edit/delete habits
- [ ] Habit completion earns credits
- [ ] Streak tracking works correctly
- [ ] Intervention appears for blocked apps
- [ ] Credits can unlock apps
- [ ] Home dashboard displays stats
- [ ] Settings allow customization

**Quality**:
- [ ] Zero crash-on-launch bugs
- [ ] 80%+ unit test coverage
- [ ] All critical flows UI tested
- [ ] App launches in <3 seconds
- [ ] VoiceOver fully supported
- [ ] 4.5+ beta satisfaction rating

**Compliance**:
- [ ] Privacy manifest included
- [ ] All permissions justified
- [ ] App Store guidelines followed
- [ ] Privacy policy published
- [ ] Terms of service available

---

## 13. Post-Launch Plan (Week 14+)

### 13.1 Week 14-16: Monitoring & Hot Fixes
- [ ] Monitor crash reports daily
- [ ] Respond to user reviews
- [ ] Fix critical bugs (v1.0.1)
- [ ] Track user retention
- [ ] Collect feature requests

### 13.2 v1.1 Planning (Month 2)
**Features to Add**:
- Apple Watch companion
- WidgetKit for home screen
- Shortcuts integration
- Group challenges (social)
- Advanced analytics
- Custom themes

---

## 14. Time Allocation Summary

| Phase                      | Duration | Effort (hours) |
|----------------------------|----------|----------------|
| Foundation & Setup         | Week 1-2 | 80             |
| Core Features (MVP)        | Week 3-4 | 80             |
| Advanced Features          | Week 5-6 | 80             |
| Polish & Testing           | Week 7-8 | 80             |
| Beta Testing               | Week 9-10| 60             |
| Finalization               | Week 11-12| 60            |
| App Store Review & Launch  | Week 13  | 20             |
| **Total**                  | **13 weeks** | **460 hours** |

**If working solo (8 hours/day, 5 days/week)**: 13 weeks  
**If working part-time (4 hours/day)**: 26 weeks (6 months)  
**If team of 2**: 7 weeks

---

## 15. Tools & Resources Needed

### 15.1 Required
- [ ] Mac with macOS Sonoma 14.0+
- [ ] Xcode 15.4+
- [ ] Apple Developer Account ($99/year)
- [ ] Git & GitHub account
- [ ] TestFlight for beta testing

### 15.2 Recommended
- [ ] Figma (UI mockups) - Free
- [ ] Linear/Jira (task tracking) - Free tier
- [ ] Notion (documentation) - Free
- [ ] Slack (team communication) - Free
- [ ] Charles Proxy (network debugging) - $50

### 15.3 Optional
- [ ] Reveal (UI inspection) - $60
- [ ] SF Symbols App - Free
- [ ] Color Oracle (accessibility) - Free
- [ ] Xcode Cloud (CI/CD) - Free tier

---

## 16. Final Checklist

Before starting development:
- [ ] Read all planning docs (SRS, TDD, DataModel, TestingPlan, ProjectSetup)
- [ ] Set up development environment
- [ ] Create project in Xcode
- [ ] Set up Git repository
- [ ] Create task tracker (Linear/Notion)
- [ ] Block calendar for focused work time
- [ ] Join iOS developer communities for support

**You're ready to build! Let's go! 🚀**

---

**End of Development Plan**
