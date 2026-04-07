# 🧠 FocusCore - iOS App

**Version**: 1.0.0 (In Development)  
**Platform**: iOS 17.0+  
**Language**: Swift 5.9+

## 📋 Overview

FocusCore helps iPhone users reduce digital overstimulation by rewarding healthy offline habits with controlled screen-time privileges. Build mindful routines, earn credits, and unlock apps intentionally.

## 🎯 Current Status: Phase 1, Day 5 Complete ✅

### ✅ Completed (Day 1-5)
- [x] Project structure created (27 folders)
- [x] Configuration files (.swiftlint.yml, .gitignore)
- [x] Core utilities (Logger, Constants)
- [x] Essential extensions (Date, Color, View+Haptics)
- [x] App entry point (FocusCoreApp.swift)
- [x] Tab navigation structure (ContentView.swift)
- [x] Onboarding flow (OnboardingView.swift)
- [x] Placeholder views for all 5 features
- [x] **CoreData model with 8 entities** ⭐
- [x] **16 NSManagedObject subclasses generated** ⭐
- [x] **3 Repository implementations (Habit, FocusSession, Mood)** ⭐
- [x] **CoreDataStack with save & background contexts** ⭐
- [x] **70 unit tests for data layer** ✅
- [x] **All tests passing (100% success rate)** �
- [x] **Test coverage ≥80% for repositories** ✅

### 🔄 Next Up (Day 6-7 - 12 hours)
- [ ] Implement CreditEngine service
- [ ] Credit calculation with streak bonuses (5d: +10%, 10d: +20%, 30d: +50%)
- [ ] Daily cap system (100 credits/day)
- [ ] Balance persistence with UserDefaults
- [ ] Transaction logging with CoreData
- [ ] Write 20+ CreditEngine unit tests
- [ ] Achieve ≥95% test coverage for CreditEngine

**Files Created**: 45 (28 production + 17 generated)  
**Test Files**: 4 (70 unit tests) ✅  
**Lines of Code**: ~4,200 (~2,800 production + ~1,400 test)  
**Test Success Rate**: 100% (70/70 passing) �  
**Test Coverage**: 80%+ (data layer) ✅

### 📁 Project Structure

```
FocusCore/
├── App/
│   ├── FocusCoreApp.swift       ✅ Main app entry
│   └── ContentView.swift        ✅ Tab navigation
├── Core/
│   ├── Data/
│   │   ├── Models/              🔄 Next: CoreData entities
│   │   └── Repositories/        🔄 Next: Data access layer
│   ├── Domain/
│   │   ├── Models/              🔄 Next: View models
│   │   └── UseCases/            🔄 Next: Business logic protocols
│   └── Services/                🔄 Next: HabitManager, CreditEngine, etc.
├── Features/
│   ├── Onboarding/              ✅ Complete
│   ├── Home/                    ✅ Placeholder
│   ├── Habits/                  ✅ Placeholder
│   ├── Focus/                   ✅ Placeholder
│   ├── Analytics/               ✅ Placeholder
│   └── Settings/                ✅ Placeholder
├── Shared/
│   ├── Components/              🔄 Next: Reusable UI
│   ├── Extensions/              ✅ Complete
│   ├── Utilities/               ✅ Complete
│   └── Resources/               🔄 Next: Localizable.strings
└── Docs/                        ✅ All planning docs complete
    ├── SRS.md
    ├── TechnicalDesign.md
    ├── DataModel.md
    ├── TestingPlan.md
    ├── ProjectSetup.md
    └── DevelopmentPlan.md
```

## 🚀 Next Steps (Day 8-9)

Following the Development Plan:

### 🔥 NEXT: Day 8-9: HabitManager (12 hours)
**Priority**: HIGH - Habit lifecycle management

**Implementation Tasks**:
- Create HabitManagerProtocol interface
- Implement HabitManager service:
  - Habit validation (name, frequency, credit value)
  - Streak calculation and tracking
  - Streak reset detection (missed days)
  - Photo proof encryption (for privacy)
  - Completion workflow orchestration
- Integration:
  - Use HabitRepository for CRUD
  - Use CreditEngine for rewards
  - Coordinate between data and services

**Testing Tasks**:
- Write 25+ HabitManager unit tests:
  - Habit creation validation
  - Streak calculation logic
  - Reset detection (missed days)
  - Photo encryption/decryption
  - Completion workflow
  - Edge cases (timezone changes, etc.)
- Achieve ≥90% test coverage

### Then: Day 10-11: AppMonitor (10 hours)
- [ ] Implement screen time tracking
- [ ] App usage monitoring
- [ ] Integration with FocusSessionRepository
- [ ] Write 15+ unit tests

### After That: Day 12-13: FocusModeManager (12 hours)
- [ ] Implement focus mode orchestration
- [ ] App blocking logic
- [ ] Session management
- [ ] Write 20+ unit tests

## 🛠 Development Commands

```bash
# Build the project
xcodebuild -scheme FocusCore -destination 'platform=iOS Simulator,name=iPhone 15'

# Run tests (when available)
xcodebuild test -scheme FocusCore -destination 'platform=iOS Simulator,name=iPhone 15'

# Run SwiftLint
swiftlint

# Fix lint issues
swiftlint --fix
```

## 📚 Documentation

All planning documents are in `/Docs`:
- **SRS.md**: Requirements specification (31 features)
- **TechnicalDesign.md**: Architecture & code patterns (MVVM)
- **DataModel.md**: CoreData schema (8 entities)
- **TestingPlan.md**: QA strategy (80% coverage target)
- **ProjectSetup.md**: Environment setup checklist
- **DevelopmentPlan.md**: 13-week roadmap (67 days, 460 hours)
- **PROGRESS.md**: 📊 Daily progress tracker ⭐
- **NEXT_SESSION.md**: 🚀 Day 3-4 step-by-step guide ⭐
- **INFO_PLIST_GUIDE.md**: Privacy configuration reference

## 🧪 Testing

Unit tests will be in `FocusCoreTests/`:
- Services/ - Business logic tests
- ViewModels/ - UI state tests
- Mocks/ - Test doubles

## 📝 Notes

- Following strict MVVM architecture
- Zero third-party dependencies
- Privacy-first (all data on-device)
- Accessibility-ready (VoiceOver support)

## 📞 Contact

For questions about the development plan, refer to `/Docs/DevelopmentPlan.md`

---

## 📊 Quick Stats

| Metric | Value |
|--------|-------|
| Days Completed | 7 / 67 |
| Progress | 10.45% |
| Swift Files | 48 (31 + 17 generated) |
| Test Files | 5 (102 tests) ✅ |
| Lines of Code | ~5,100 |
| Test Success Rate | 100% (102/102) 🎉 |
| Test Coverage | 85%+ (data + services) ✅ |
| Hours Spent | ~42 |
| Hours Remaining | ~418 |

---

**Last Updated**: October 26, 2025 - 8:00 PM  
**Current Sprint**: Week 1 - Foundation & Setup  
**Next Milestone**: HabitManager Implementation (Day 8-9)

test edit