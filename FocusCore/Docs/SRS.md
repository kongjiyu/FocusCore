# 🧠 FocusCore (iOS) — Software Requirements Specification (SRS)

## 1. Introduction

### 1.1 Purpose

FocusCore helps iPhone users reduce digital overstimulation by rewarding healthy offline habits with controlled screen-time privileges. It encourages mindfulness, builds self-awareness, and provides detailed digital wellness analytics.

### 1.2 Scope

* Platform: **iOS 17 +**, **iPhone only** (iPad optional later).
* Goal: Replace impulsive scrolling with productive routines.
* Key concepts:
  * Earn **credits** by completing verified healthy habits.
  * Spend **credits** to unlock distracting apps.
  * Track **focus, mood, and digital balance** visually via a brain avatar.
  * Maintain full privacy—data stays on device or iCloud.

---

## 2. Overall Description

### 2.1 Product Perspective

Native SwiftUI app leveraging Apple frameworks:

* **SwiftUI + Combine** for UI/state.
* **Screen Time API** (DeviceActivity / FamilyControls) for app-access control.
* **HealthKit + CoreMotion** for optional step/activity sync.
* **CoreData** for local storage.
* **iCloud Kit** for backup/sync.
* **StoreKit 2** for subscriptions.

### 2.2 Major Functional Blocks


| Module                 | Description                                      |
| ---------------------- | ------------------------------------------------ |
| Habit & Credit System  | Track, verify, and reward habits with credits.   |
| Focus & Screen Control | Restrict or allow apps based on earned credits.  |
| Mood & Awareness       | Reflect mental state and screen habits visually. |
| Analytics Dashboard    | Summaries, streaks, reclaimed-time charts.       |
| Notifications          | Smart reminders & motivational nudges.           |
| Privacy & Data         | On-device encryption, optional iCloud sync.      |
| Subscription           | Manage premium features via StoreKit.            |

---

## 3. Functional Requirements

### 3.1 Authentication & Profile

* **FR-1**: Support Apple ID sign-in (Sign in with Apple).
* **FR-2**: Allow anonymous local mode (no cloud sync).
* **FR-3**: Store user prefs (theme, reminder time, focus goals) in UserDefaults/iCloud Key-Value.

### 3.2 Habit & Credit System

* **FR-4**: Create/edit/delete habits (name, frequency, reward value).
* **FR-5**: Add photo proof or quick-complete toggle.
* **FR-6**: Automatically reward credits upon validation.
* **FR-7**: Display streak counter & daily credit total.
* **FR-8**: Cap credits/day to prevent farming abuse.

### 3.3 Focus & Screen-Usage Control

* **FR-9**: Display full-screen intervention overlays when user opens distracting apps (soft-blocking).
* **FR-10**: Allow bypassing intervention by spending credits (e.g., 5 credits = 15 min unlock).
* **FR-11**: Support scheduled Focus Modes (Morning Calm, Night Block) with automatic intervention activation.
* **FR-12**: Track duration and apps accessed during unlock sessions (app lifecycle monitoring).
* **FR-13** (NEW): Integrate Screen Time API for **optional** hard limits as backup enforcement.
* **FR-14** (NEW): Show streak loss warning before allowing bypass without credits.

### 3.4 Mood & Brain Health

* **FR-15**: Mood check-in (slider 1-5 + emoji).
* **FR-16**: Brain avatar changes expression/energy level by streaks + screen time.
* **FR-17**: Weekly recap: mood × screen-time correlation chart.

### 3.5 Analytics & Dashboard

* **FR-18**: Show weekly trends (credits, focus hours, mood avg).
* **FR-19**: Graph total time saved vs spent (Charts framework).
* **FR-20**: Highlight best habit and longest streak.
* **FR-21** (NEW): Display intervention bypass rate (% times user spent credits vs gave up).

### 3.6 Notifications

* **FR-22**: Local push reminders for habit times.
* **FR-23**: Smart motivational quote when streak hit.
* **FR-24**: Quiet-mode suppression during Focus Mode.

### 3.7 Privacy & Data

* **FR-25**: Store all personal data in CoreData (encrypted).
* **FR-26**: Optional iCloud Kit sync toggle.
* **FR-27**: No third-party analytics except Apple frameworks.
* **FR-28** (NEW): Request minimal permissions (no Screen Time unless user enables hard limits).

### 3.8 Subscription

* **FR-29**: Freemium: Unlimited habits, basic analytics, 3 blocked apps max.
* **FR-30**: Premium unlocks advanced analytics, unlimited blocked apps, custom themes, iCloud sync.
* **FR-31**: Auto-renewal handled via StoreKit 2.

---

## 4. Non-Functional Requirements


| Category        | Requirement                                   |
| --------------- | --------------------------------------------- |
| Performance     | App start ≤ 2 s, UI < 100 ms lag             |
| Security        | AES-256 CoreData encryption; Face ID lock     |
| Privacy         | No data sent externally without user opt-in   |
| Usability       | One-hand UI, haptic feedback, VoiceOver ready |
| Reliability     | Crash-free ≥ 99.5 %, background refresh safe |
| Battery         | Background tasks < 2 % daily consumption      |
| Maintainability | MVVM architecture, modular Swift packages     |

---

## 5. System Architecture (iOS)

### 5.1 Soft-Blocking Strategy

**How It Works:**
1. User marks apps as "distracting" in settings
2. App monitors when user switches to distracting apps (via `scenePhase` / app lifecycle)
3. FocusCore immediately presents full-screen **InterventionView** overlay
4. User chooses:
   - **Reflect & Exit** (free, earns willpower bonus)
   - **Spend Credits** (unlocks for chosen duration)
   - **Break Streak** (bypasses intervention, loses streak)

**Technical Implementation:**
- Universal Link / URL Scheme detection (when returning to FocusCore)
- Background refresh to update unlock timers
- Local notifications when unlock time expires

### 5.2 Architecture Diagram

```
 ┌──────────────────────────────┐
 │   UI Layer (SwiftUI Views)   │
 │  - Home / Habits / Focus     │
 │  - InterventionView (Overlay)│
 └────────────┬─────────────────┘
              │ Combine
 ┌────────────▼────────────┐
 │   ViewModel Layer (MVVM)│
 │  - HabitVM, FocusVM, etc│
 └────────────┬────────────┘
              │
 ┌────────────▼──────────────┐
 │ Core Logic Services        │
 │ - HabitManager             │
 │ - CreditEngine             │
 │ - AppMonitor (Lifecycle)   │
 │ - InterventionController   │
 │ - MoodAnalyzer             │
 └────────────┬──────────────┘
              │
 ┌────────────▼────────────┐
 │ Data Layer              │
 │ - CoreData + iCloudKit  │
 │ - SecureStorage (Keychain) │
 └─────────────────────────┘
```

### 5.3 iOS Limitations & Workarounds


| Limitation                              | Workaround                                             |
| --------------------------------------- | ------------------------------------------------------ |
| Can't force-close other apps            | Show persistent overlay, rely on user cooperation      |
| Can't detect app switches in background | Monitor on app foreground, check elapsed time          |
| User can force-quit FocusCore           | Detect on next launch, apply streak penalties          |
| No true "blocking"                      | Combine with optional Screen Time hard limits (FR-13)  |

---

## 6. Known Limitations (Soft-Blocking Approach)

### 6.1 User Can Circumvent
- Force-quitting FocusCore disables monitoring
- Deleting app removes all restrictions
- **Mitigation**: Emphasize "honor system", show impact on streak/avatar

### 6.2 Detection Lag
- Intervention appears ~1-2s after opening distracting app
- **Mitigation**: Pre-load InterventionView, optimize app lifecycle hooks

### 6.3 No True Enforcement
- Relies on user motivation, not technical barriers
- **Mitigation**: Offer optional Screen Time integration for stricter users (FR-13)

## 7. Future Extensions

* Apple Watch companion for quick mood check-in.
* WidgetKit for streak preview.
* Shortcuts integration ("Log Habit", "Start Focus Mode").
* Group challenges (GameKit).
* Live Activities for active unlock timers (iOS 16.1+).

---

## 8. Appendix — Recommended Stack


| Area                 | Tech                                                                                |
| -------------------- | ----------------------------------------------------------------------------------- |
| UI                   | SwiftUI + Charts                                                                    |
| Data                 | CoreData + CloudKit                                                                 |
| Monitoring           | App Lifecycle (scenePhase), BackgroundTasks                                         |
| Control (Optional)   | Screen Time / FamilyControls API (for hard limits)                                  |
| Notifications        | UserNotifications + BackgroundTasks                                                 |
| Auth & Subscriptions | Sign in with Apple, StoreKit 2                                                      |
| Design               | Minimalist, blue-white, soft gradients (like Apple Fitness + Mindfulness aesthetic) |

---

Would you like me to **convert this into a visual “System Architecture Diagram” (with data flow and module arrows)** or a **SwiftUI feature-map wireframe (showing each screen and navigation flow)** next?
