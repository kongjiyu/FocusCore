# ⚙️ FocusCore — Project Setup Checklist

**Version**: 1.0  
**Date**: October 26, 2025  
**Author**: Development Team  
**Status**: Draft

---

## 1. Overview

### 1.1 Purpose
This document provides step-by-step instructions to set up the FocusCore development environment, ensuring consistency across all developers.

### 1.2 Prerequisites

| Requirement              | Version      | Purpose                          |
|-------------------------|--------------|----------------------------------|
| macOS                   | Sonoma 14.0+ | Xcode requirement                |
| Xcode                   | 15.4+        | iOS development                  |
| iOS Deployment Target   | 17.0+        | App minimum OS version           |
| Git                     | 2.30+        | Version control                  |
| Apple Developer Account | Active       | Code signing, TestFlight         |
| iCloud Account          | Active       | CloudKit testing                 |

---

## 2. Initial Setup

### 2.1 Install Development Tools

#### Step 1: Install Xcode
```bash
# Download from Mac App Store or:
xcode-select --install

# Verify installation
xcode-select -p
# Output: /Applications/Xcode.app/Contents/Developer

# Accept license
sudo xcodebuild -license accept

# Install additional components
sudo xcode-select --install
```

#### Step 2: Install Homebrew (Optional but Recommended)
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Verify
brew --version
```

#### Step 3: Install SwiftLint
```bash
brew install swiftlint

# Verify
swiftlint version
# Expected: 0.54.0 or higher
```

#### Step 4: Install Git (if not already installed)
```bash
brew install git

# Configure Git
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Verify
git --version
```

---

### 2.2 Clone Repository

```bash
# Create workspace directory
mkdir -p ~/Developer/FocusCore
cd ~/Developer/FocusCore

# Clone repository
git clone https://github.com/your-org/focuscore-ios.git
cd focuscore-ios

# Checkout develop branch
git checkout develop

# Verify
git status
```

---

### 2.3 Project Structure Verification

After cloning, verify the structure:

```bash
tree -L 2 -I 'DerivedData|Build'

# Expected output:
# FocusCore/
# ├── FocusCore/
# │   ├── App/
# │   ├── Core/
# │   ├── Features/
# │   ├── Shared/
# │   └── Info.plist
# ├── FocusCoreTests/
# ├── FocusCoreUITests/
# ├── Docs/
# ├── .swiftlint.yml
# ├── .gitignore
# └── FocusCore.xcodeproj
```

---

## 3. Xcode Configuration

### 3.1 Open Project

```bash
# Open in Xcode
open FocusCore.xcodeproj
```

### 3.2 Configure Build Settings

#### General Tab
- **Display Name**: FocusCore
- **Bundle Identifier**: `com.yourteam.focuscore`
- **Version**: 1.0.0 (update per release)
- **Build**: 1 (auto-increment via script)
- **Deployment Target**: iOS 17.0
- **Supported Devices**: iPhone only (iPad later)

#### Signing & Capabilities
1. **Automatically manage signing**: ✅ Enabled
2. **Team**: Select your Apple Developer team
3. **Add Capabilities**:
   - [ ] Push Notifications
   - [ ] Background Modes → Background fetch, Remote notifications
   - [ ] Sign in with Apple
   - [ ] iCloud → CloudKit
   - [ ] Family Controls (for Screen Time integration, optional)

#### Build Settings
```
# Search for these settings and update:

SWIFT_VERSION = 5.9
IPHONEOS_DEPLOYMENT_TARGET = 17.0
ENABLE_BITCODE = NO
SWIFT_OPTIMIZATION_LEVEL = -O (Release), -Onone (Debug)
SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG (Debug config only)
```

### 3.3 Create Build Schemes

#### Scheme 1: FocusCore (Debug)
- Build Configuration: Debug
- Environment Variables:
  ```
  CORE_DATA_DEBUG = 1
  OS_ACTIVITY_MODE = disable (to reduce log noise)
  ```
- Arguments Passed On Launch:
  ```
  -com.apple.CoreData.SQLDebug 1
  ```

#### Scheme 2: FocusCore (Release)
- Build Configuration: Release
- Skip Debug build for speed

#### Scheme 3: FocusCore (Testing)
- For UI tests
- Enable coverage gathering

**How to create**:
1. Product → Scheme → Manage Schemes
2. Duplicate "FocusCore" scheme
3. Rename and configure as above

---

### 3.4 Add Build Phase Scripts

#### Script 1: SwiftLint
```bash
# Add as "Run Script" phase BEFORE "Compile Sources"
if which swiftlint >/dev/null; then
  swiftlint
else
  echo "warning: SwiftLint not installed, download from https://github.com/realm/SwiftLint"
fi
```

#### Script 2: Auto-Increment Build Number (Release Only)
```bash
# Add as "Run Script" phase AFTER "Compile Sources"
# Only run for Release builds
if [ "$CONFIGURATION" = "Release" ]; then
  buildNumber=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" "${INFOPLIST_FILE}")
  buildNumber=$(($buildNumber + 1))
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $buildNumber" "${INFOPLIST_FILE}"
  echo "Auto-incremented build number to $buildNumber"
fi
```

#### Script 3: Strip Unused Architectures (Archive Only)
```bash
# Prevents "unsupported architectures" error on App Store submission
if [ "${CONFIGURATION}" = "Release" ]; then
    APP_PATH="${TARGET_BUILD_DIR}/${WRAPPER_NAME}"
    
    find "$APP_PATH" -name '*.framework' -type d | while read -r FRAMEWORK
    do
        FRAMEWORK_EXECUTABLE_NAME=$(defaults read "$FRAMEWORK/Info.plist" CFBundleExecutable)
        FRAMEWORK_EXECUTABLE_PATH="$FRAMEWORK/$FRAMEWORK_EXECUTABLE_NAME"
        
        EXTRACTED_ARCHS=()
        
        for ARCH in $ARCHS
        do
            lipo -extract "$ARCH" "$FRAMEWORK_EXECUTABLE_PATH" -o "$FRAMEWORK_EXECUTABLE_PATH-$ARCH"
            EXTRACTED_ARCHS+=("$FRAMEWORK_EXECUTABLE_PATH-$ARCH")
        done
        
        lipo -o "$FRAMEWORK_EXECUTABLE_PATH-merged" -create "${EXTRACTED_ARCHS[@]}"
        rm "${EXTRACTED_ARCHS[@]}"
        rm "$FRAMEWORK_EXECUTABLE_PATH"
        mv "$FRAMEWORK_EXECUTABLE_PATH-merged" "$FRAMEWORK_EXECUTABLE_PATH"
    done
fi
```

---

## 4. SwiftLint Configuration

### 4.1 Create `.swiftlint.yml`

```yaml
# .swiftlint.yml
# Place at project root

disabled_rules:
  - trailing_whitespace
  - line_length # We'll use a custom limit

opt_in_rules:
  - empty_count
  - explicit_init
  - closure_spacing
  - contains_over_filter_count
  - fatal_error_message
  - first_where
  - sorted_imports
  - vertical_whitespace_closing_braces
  - vertical_whitespace_opening_braces

excluded:
  - Pods
  - FocusCore/Core/Data/Models # CoreData generated files
  - FocusCore.xcodeproj
  - DerivedData
  - Build

line_length:
  warning: 120
  error: 150
  ignores_comments: true
  ignores_urls: true

file_length:
  warning: 500
  error: 800

type_body_length:
  warning: 300
  error: 500

function_body_length:
  warning: 60
  error: 100

cyclomatic_complexity:
  warning: 15
  error: 25

identifier_name:
  min_length:
    warning: 2
    error: 1
  max_length:
    warning: 50
    error: 60
  excluded:
    - id
    - vm
    - db
    - x
    - y

reporter: "xcode" # For Xcode integration
```

### 4.2 Test SwiftLint

```bash
# Run from project root
swiftlint

# Auto-fix violations
swiftlint --fix

# Strict mode (CI)
swiftlint --strict
```

---

## 5. Git Workflow

### 5.1 Branching Strategy (Git Flow)

```
main (production)
  ↑
  │ (merge via PR)
  │
develop (staging)
  ↑
  ├── feature/habit-tracking
  ├── feature/mood-analytics
  ├── bugfix/credit-calculation
  └── hotfix/crash-on-launch
```

**Branch Naming**:
- `feature/description` → New features
- `bugfix/description` → Bug fixes
- `hotfix/description` → Urgent production fixes
- `release/vX.X.X` → Release preparation

### 5.2 Commit Message Convention

```
<type>(<scope>): <subject>

<body (optional)>

<footer (optional)>
```

**Types**:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation only
- `style`: Formatting, no code change
- `refactor`: Code restructuring
- `test`: Adding tests
- `chore`: Build, tools, dependencies

**Examples**:
```bash
git commit -m "feat(habits): Add photo proof validation"
git commit -m "fix(credits): Correct streak bonus calculation"
git commit -m "docs(readme): Update setup instructions"
```

### 5.3 `.gitignore`

```gitignore
# Xcode
*.xcodeproj/*
!*.xcodeproj/project.pbxproj
!*.xcodeproj/xcshareddata/
*.xcworkspace/*
!*.xcworkspace/contents.xcworkspacedata
!*.xcworkspace/xcshareddata/
xcuserdata/
DerivedData/
Build/
*.ipa
*.dSYM.zip
*.dSYM

# Swift Package Manager
.swiftpm/
.build/
Packages/

# CocoaPods (if used)
Pods/
Podfile.lock

# Fastlane
fastlane/report.xml
fastlane/Preview.html
fastlane/screenshots/**/*.png
fastlane/test_output

# macOS
.DS_Store
.AppleDouble
.LSOverride
._*

# Secrets
*.env
secrets.plist
GoogleService-Info.plist

# Temporary files
*.swp
*.swo
*~

# Testing
*.gcda
*.gcno
coverage/

# SwiftLint
.swiftlint.yml.cache
```

### 5.4 Pre-Commit Hook (Optional)

```bash
# .git/hooks/pre-commit
#!/bin/sh

echo "Running SwiftLint..."
if which swiftlint >/dev/null; then
  swiftlint --strict
else
  echo "SwiftLint not installed"
  exit 1
fi

echo "Running tests..."
xcodebuild test -scheme FocusCore -destination 'platform=iOS Simulator,name=iPhone 15' -quiet

if [ $? -ne 0 ]; then
  echo "Tests failed. Commit aborted."
  exit 1
fi

echo "All checks passed!"
```

Make executable:
```bash
chmod +x .git/hooks/pre-commit
```

---

## 6. Code Signing & Provisioning

### 6.1 Apple Developer Setup

1. **Enroll in Apple Developer Program**:
   - Visit https://developer.apple.com/programs/
   - Cost: $99/year
   - Wait for approval (1-2 days)

2. **Create App ID**:
   - Go to Certificates, Identifiers & Profiles
   - Click "+" → App IDs
   - Description: "FocusCore iOS App"
   - Bundle ID: `com.yourteam.focuscore` (explicit)
   - Capabilities: iCloud, Push Notifications, Sign in with Apple

3. **Create Provisioning Profiles**:
   - Development: For local testing
   - Ad Hoc: For TestFlight internal testing
   - App Store: For production

### 6.2 Automatic Signing (Recommended)

In Xcode:
1. Select project → Target "FocusCore"
2. Signing & Capabilities tab
3. ✅ "Automatically manage signing"
4. Select Team
5. Xcode handles the rest

### 6.3 Manual Signing (Advanced)

If automatic fails:
```bash
# Download profiles from Developer Portal
# Place in ~/Library/MobileDevice/Provisioning Profiles/

# Verify code signing
codesign --verify --verbose FocusCore.app
```

---

## 7. Dependencies & Packages

### 7.1 Swift Package Manager (SPM)

**Current Dependencies**: None (zero-dependency goal)

**To add a package** (if needed later):
1. File → Add Packages...
2. Enter repository URL
3. Select version rule
4. Add to target

### 7.2 Example: Adding a Package (Future)

```swift
// Package.swift (not used currently, but for reference)
dependencies: [
    .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.8.0")
]
```

---

## 8. CoreData Setup

### 8.1 Create Data Model

1. File → New → File → Data Model
2. Name: `FocusCore.xcdatamodeld`
3. Add entities (see DataModel.md)

### 8.2 Generate NSManagedObject Subclasses

1. Select `.xcdatamodeld` file
2. Select entity (e.g., Habit)
3. Editor → Create NSManagedObject Subclass...
4. Choose "Manual/None" for Codegen (better control)
5. Save to `FocusCore/Core/Data/Models/`

### 8.3 Enable CloudKit Sync

1. Select `.xcdatamodeld`
2. Editor → Add Configuration → "Default"
3. Select entity → CloudKit checkbox
4. Ensure container ID matches: `iCloud.com.yourteam.focuscore`

---

## 9. Testing Environment

### 9.1 Simulators Setup

**Required Simulators**:
```bash
# List available simulators
xcrun simctl list devices

# Create specific test devices
xcrun simctl create "iPhone SE Test" "iPhone SE (3rd generation)" "iOS 17.0"
xcrun simctl create "iPhone 15 Test" "iPhone 15" "iOS 17.5"
xcrun simctl create "iPhone 15 Pro Max Test" "iPhone 15 Pro Max" "iOS 18.0"
```

**Configure Simulators**:
- Enable iCloud in Settings
- Sign in with test Apple ID
- Set timezone to local
- Enable "Slow Animations" for UI tests

### 9.2 Test Data Setup

```swift
// Add to scheme Environment Variables for testing:
TESTING_MODE = 1
MOCK_DATA_ENABLED = 1

// Use in code:
#if DEBUG
if ProcessInfo.processInfo.environment["TESTING_MODE"] == "1" {
    CoreDataStack.shared.seedTestData()
}
#endif
```

---

## 10. CI/CD Setup (GitHub Actions)

### 10.1 Create Workflow File

```bash
mkdir -p .github/workflows
touch .github/workflows/ci.yml
```

### 10.2 CI Workflow Configuration

```yaml
# .github/workflows/ci.yml
name: CI

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  build-and-test:
    name: Build and Test
    runs-on: macos-14
    
    steps:
    - name: Checkout
      uses: actions/checkout@v4
    
    - name: Select Xcode
      run: sudo xcode-select -s /Applications/Xcode_15.4.app
    
    - name: Cache SPM
      uses: actions/cache@v3
      with:
        path: .build
        key: ${{ runner.os }}-spm-${{ hashFiles('**/Package.resolved') }}
    
    - name: Install SwiftLint
      run: brew install swiftlint
    
    - name: Lint
      run: swiftlint --strict
    
    - name: Build
      run: |
        xcodebuild build \
          -scheme FocusCore \
          -destination 'platform=iOS Simulator,name=iPhone 15' \
          CODE_SIGNING_ALLOWED=NO
    
    - name: Run Tests
      run: |
        xcodebuild test \
          -scheme FocusCore \
          -destination 'platform=iOS Simulator,name=iPhone 15' \
          -enableCodeCoverage YES \
          CODE_SIGNING_ALLOWED=NO \
          | xcpretty --test --color
    
    - name: Upload Coverage
      uses: codecov/codecov-action@v3
      with:
        token: ${{ secrets.CODECOV_TOKEN }}
        files: ./coverage.xml
        fail_ci_if_error: true
```

### 10.3 GitHub Secrets

Add to repository settings → Secrets and variables → Actions:
- `CODECOV_TOKEN`: From codecov.io
- `APPLE_ID`: For App Store automation (later)
- `APP_STORE_CONNECT_KEY`: API key (later)

---

## 11. Xcode Cloud Setup (Alternative to GitHub Actions)

### 11.1 Enable Xcode Cloud

1. Open Xcode
2. Product → Xcode Cloud → Create Workflow
3. Select "Standard Workflow"
4. Configure:
   - Trigger: On push to `develop` branch
   - Environment: macOS Sonoma, Xcode 15.4
   - Actions: Build, Test, Archive

### 11.2 Workflow YAML

```yaml
# .xcode-cloud/workflows/main.yml
version: 1
name: CI/CD Pipeline

triggers:
  - branch: develop
  - branch: main
  - pull_request

actions:
  - name: Build
    platform: iOS
    scheme: FocusCore
    destination: iOS Simulator 17.5 (iPhone 15)
  
  - name: Test
    platform: iOS
    scheme: FocusCore
    destination: iOS Simulator 17.5 (iPhone 15)
    enableCodeCoverage: true
  
  - name: Archive (main only)
    platform: iOS
    scheme: FocusCore
    configuration: Release
    destination: Any iOS Device
```

---

## 12. Local Development Best Practices

### 12.1 Xcode Shortcuts

| Action                    | Shortcut          |
|--------------------------|-------------------|
| Build                    | `Cmd + B`         |
| Run                      | `Cmd + R`         |
| Test                     | `Cmd + U`         |
| Clean Build Folder       | `Cmd + Shift + K` |
| Open Quickly             | `Cmd + Shift + O` |
| Find in Project          | `Cmd + Shift + F` |
| Jump to Definition       | `Cmd + Click`     |
| Show Code Coverage       | `Cmd + 9`         |

### 12.2 Debugging Tools

**Breakpoints**:
```swift
// Symbolic breakpoint on exception
(lldb) br set -E swift

// Conditional breakpoint
if habit.currentStreak > 100 {
    print("High streak!")
}
```

**Instruments**:
- Leaks: Detect memory leaks
- Time Profiler: Find slow code
- Allocations: Track memory usage
- Network: Monitor API calls

**View Debugging**:
- Debug → View Debugging → Capture View Hierarchy
- Inspect layer tree, constraints

### 12.3 SwiftUI Previews

```swift
// Enable for faster iteration
#Preview {
    HabitListView()
        .environmentObject(MockHabitManager())
}

// Multiple previews
#Preview("Light Mode") {
    HabitListView()
        .preferredColorScheme(.light)
}

#Preview("Dark Mode") {
    HabitListView()
        .preferredColorScheme(.dark)
}

#Preview("Large Text") {
    HabitListView()
        .environment(\.sizeCategory, .accessibilityExtraExtraExtraLarge)
}
```

---

## 13. Environment Variables & Configuration

### 13.1 Create Configuration Files

```bash
# Development
touch FocusCore/Config/Development.xcconfig

# Production
touch FocusCore/Config/Production.xcconfig
```

**Development.xcconfig**:
```
// Development.xcconfig
PRODUCT_BUNDLE_IDENTIFIER = com.yourteam.focuscore.dev
API_BASE_URL = https:/$()/api-dev.focuscore.com
ENABLE_DEBUG_LOGGING = YES
CLOUDKIT_CONTAINER = iCloud.com.yourteam.focuscore.dev
```

**Production.xcconfig**:
```
// Production.xcconfig
PRODUCT_BUNDLE_IDENTIFIER = com.yourteam.focuscore
API_BASE_URL = https:/$()/api.focuscore.com
ENABLE_DEBUG_LOGGING = NO
CLOUDKIT_CONTAINER = iCloud.com.yourteam.focuscore
```

**Use in code**:
```swift
#if DEBUG
let apiBaseURL = "https://api-dev.focuscore.com"
#else
let apiBaseURL = "https://api.focuscore.com"
#endif
```

---

## 14. Documentation Tools

### 14.1 Code Documentation

Use Swift DocC:
```swift
/// Completes a habit and awards credits
///
/// - Parameters:
///   - habit: The habit to complete
///   - proof: Optional photo proof
/// - Returns: Number of credits earned
/// - Throws: `HabitError.alreadyCompleted` if already done today
func completeHabit(_ habit: Habit, proof: UIImage?) async throws -> Int
```

### 14.2 Generate Documentation

```bash
# Build documentation
xcodebuild docbuild \
  -scheme FocusCore \
  -destination 'platform=iOS Simulator,name=iPhone 15'

# Open in browser
open ~/Library/Developer/Xcode/DerivedData/FocusCore-*/Build/Products/Debug-iphonesimulator/FocusCore.doccarchive
```

---

## 15. Performance Monitoring

### 15.1 Xcode Metrics

1. Window → Organizer
2. Select app from archive
3. View:
   - Crashes
   - Energy usage
   - Hang rate
   - Disk writes
   - Memory

### 15.2 MetricKit (In-App)

```swift
import MetricKit

class MetricsManager: NSObject, MXMetricManagerSubscriber {
    override init() {
        super.init()
        MXMetricManager.shared.add(self)
    }
    
    func didReceive(_ payloads: [MXMetricPayload]) {
        for payload in payloads {
            // Log to analytics
            if let appLaunch = payload.applicationLaunchMetrics {
                print("Average launch time: \(appLaunch.histogrammedTimeToFirstDraw)")
            }
        }
    }
}
```

---

## 16. Troubleshooting

### 16.1 Common Issues

**Issue**: Build fails with "No such module"
```bash
# Solution: Clean build folder
Cmd + Shift + K
# Then rebuild
Cmd + B
```

**Issue**: CoreData migration crashes
```bash
# Solution: Delete app from simulator
xcrun simctl uninstall booted com.yourteam.focuscore
# Then reinstall
Cmd + R
```

**Issue**: SwiftUI preview crashes
```bash
# Solution: Clean derived data
rm -rf ~/Library/Developer/Xcode/DerivedData/*
# Restart Xcode
```

**Issue**: Code signing error
```bash
# Solution: Clear provisioning profiles
rm -rf ~/Library/MobileDevice/Provisioning\ Profiles/*
# Re-download in Xcode preferences
```

### 16.2 Reset Simulator

```bash
# Reset specific simulator
xcrun simctl erase "iPhone 15"

# Reset all simulators
xcrun simctl erase all
```

---

## 17. Team Collaboration

### 17.1 Code Review Checklist

Before submitting PR:
- [ ] Code compiles without warnings
- [ ] All tests pass
- [ ] SwiftLint violations = 0
- [ ] No force unwraps (`!`) without justification
- [ ] Public APIs documented
- [ ] UI tested on multiple device sizes
- [ ] Accessibility labels added
- [ ] No hardcoded strings (use Localizable.strings)

### 17.2 PR Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Unit tests added/updated
- [ ] UI tests added/updated
- [ ] Manual testing completed

## Screenshots (if UI changes)
[Add screenshots]

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-reviewed
- [ ] Commented complex code
- [ ] Updated documentation
- [ ] No new warnings
- [ ] Tests pass locally
```

---

## 18. Release Preparation

### 18.1 Pre-Release Checklist

**2 weeks before release**:
- [ ] Feature freeze on `develop`
- [ ] Create `release/vX.X.X` branch
- [ ] Update version number in Xcode
- [ ] Generate release notes (CHANGELOG.md)
- [ ] Update screenshots (if UI changed)
- [ ] Run full regression test suite
- [ ] TestFlight beta to 50 users

**1 week before release**:
- [ ] Fix critical bugs from beta
- [ ] Performance profiling
- [ ] Accessibility audit
- [ ] Privacy manifest validation
- [ ] App Store Connect metadata updated

**Release day**:
- [ ] Merge `release/vX.X.X` → `main`
- [ ] Tag release: `git tag v1.0.0`
- [ ] Archive and upload to App Store
- [ ] Submit for review
- [ ] Monitor crash reports

### 18.2 Archive & Upload

```bash
# Archive for App Store
xcodebuild archive \
  -scheme FocusCore \
  -archivePath ./build/FocusCore.xcarchive

# Export IPA
xcodebuild -exportArchive \
  -archivePath ./build/FocusCore.xcarchive \
  -exportPath ./build/IPA \
  -exportOptionsPlist ExportOptions.plist

# Upload to App Store (manual via Xcode Organizer or):
xcrun altool --upload-app \
  --type ios \
  --file ./build/IPA/FocusCore.ipa \
  --username "your@email.com" \
  --password "@keychain:AppStoreConnect"
```

---

## 19. Onboarding Checklist (New Team Member)

### 19.1 Day 1
- [ ] Install Xcode 15.4+
- [ ] Install Homebrew, SwiftLint
- [ ] Clone repository
- [ ] Configure code signing (team account)
- [ ] Build and run on simulator
- [ ] Read SRS, TDD, DataModel docs
- [ ] Join Slack/Discord channel

### 19.2 Week 1
- [ ] Complete first bug fix (good first issue)
- [ ] Submit first PR
- [ ] Pair programming session with senior dev
- [ ] Understand git workflow
- [ ] Set up local testing environment

### 19.3 Month 1
- [ ] Contribute to 1 major feature
- [ ] Write unit tests for own code
- [ ] Participate in code reviews
- [ ] Deploy to TestFlight

---

## 20. Useful Resources

### 20.1 Documentation
- [Swift.org](https://swift.org/documentation/)
- [Apple Developer Docs](https://developer.apple.com/documentation/)
- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)
- [CoreData Guide](https://developer.apple.com/documentation/coredata)

### 20.2 Tools
- [SF Symbols App](https://developer.apple.com/sf-symbols/) - Icon library
- [Color Oracle](https://colororacle.org/) - Accessibility testing
- [Charles Proxy](https://www.charlesproxy.com/) - Network debugging
- [Reveal](https://revealapp.com/) - UI inspection

### 20.3 Communities
- [Swift Forums](https://forums.swift.org/)
- [r/iOSProgramming](https://reddit.com/r/iOSProgramming)
- [Hacking with Swift](https://www.hackingwithswift.com/)
- [Swift by Sundell](https://www.swiftbysundell.com/)

---

## 21. Quick Reference Commands

```bash
# Build
xcodebuild -scheme FocusCore -destination 'platform=iOS Simulator,name=iPhone 15'

# Test
xcodebuild test -scheme FocusCore -destination 'platform=iOS Simulator,name=iPhone 15'

# Lint
swiftlint --fix

# Clean
xcodebuild clean
rm -rf ~/Library/Developer/Xcode/DerivedData/*

# List devices
xcrun simctl list devices

# Boot simulator
xcrun simctl boot "iPhone 15"

# Install app
xcrun simctl install booted FocusCore.app

# View logs
xcrun simctl spawn booted log stream --predicate 'subsystem == "com.yourteam.focuscore"'

# Generate code coverage
xcodebuild test -scheme FocusCore -enableCodeCoverage YES
xcov --scheme FocusCore

# Archive
xcodebuild archive -scheme FocusCore -archivePath ./build/FocusCore.xcarchive
```

---

## 22. Next Steps

After completing this checklist:
1. ✅ Build the app successfully
2. ✅ Run all tests (should pass)
3. ✅ Create your first feature branch
4. ✅ Review TechnicalDesign.md for architecture
5. ✅ Review DataModel.md for database schema
6. ✅ Start coding! 🚀

---

**End of Project Setup Checklist**

**Questions?** Contact the team lead or create an issue in the repository.
