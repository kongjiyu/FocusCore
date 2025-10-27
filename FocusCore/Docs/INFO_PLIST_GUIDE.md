# Info.plist Configuration Guide

This document lists all required Info.plist entries for FocusCore.

## 📋 Required Privacy Descriptions

Add these to your `Info.plist` file in Xcode:

### Camera Usage

```xml
<key>NSCameraUsageDescription</key>
<string>FocusCore needs camera access to take photos as proof of habit completion. Photos are encrypted and stored only on your device.</string>
```

**Why**: Used for photo proof feature when completing habits
**When triggered**: User taps camera icon in habit completion flow

---

### Photo Library Usage

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>FocusCore needs access to your photo library to save habit completion photos. All photos are stored locally and encrypted.</string>
```

**Why**: Save and retrieve habit proof photos
**When triggered**: User wants to attach existing photo to habit completion

---

### Photo Library Add Usage (iOS 14+)

```xml
<key>NSPhotoLibraryAddUsageDescription</key>
<string>FocusCore can save habit completion photos to your photo library for backup.</string>
```

**Why**: Optional save to camera roll
**When triggered**: User chooses to save proof photo to Photos app

---

### User Notifications

```xml
<key>NSUserNotificationsUsageDescription</key>
<string>FocusCore sends helpful reminders to complete your habits and notifies you when unlock sessions are about to expire.</string>
```

**Why**: Habit reminders, unlock expiration, streak warnings
**When triggered**: First app launch, settings configuration

---

### Face ID (Optional)

```xml
<key>NSFaceIDUsageDescription</key>
<string>FocusCore can use Face ID to securely unlock the app and protect your habit data.</string>
```

**Why**: Biometric authentication for app lock (future feature)
**When triggered**: User enables app lock in settings

---

## 🔐 App Transport Security (Optional)

If you need to fetch remote resources (not required for MVP):

```xml
<key>NSAppTransportSecurity</key>
  
```

---

## 🌍 Supported Languages

```xml
  
```

---

## 📱 Device & Orientation Settings

```xml
  
```

**Why**: Lock to portrait on iPhone, allow all on iPad

---

## 🎨 UI Configuration

```xml
  
```

---

## ☁️ Entitlements (to be configured separately)

### CloudKit (iCloud Sync)

File: `FocusCore.entitlements`

```xml
<key>com.apple.developer.icloud-container-identifiers</key>
<array>
    <string>iCloud.com.yourteam.focuscore</string>
</array>
<key>com.apple.developer.icloud-services</key>
<array>
    <string>CloudKit</string>
</array>
<key>com.apple.developer.ubiquity-container-identifiers</key>
<array>
    <string>iCloud.com.yourteam.focuscore</string>
</array>
```

---

### Push Notifications

```xml
  
```

**Note**: Change to `production` for App Store builds

---

### Sign in with Apple (Future Feature)

```xml
  
```

---

## 🎯 Background Modes (Optional)

For background refresh and notifications:

```xml
  
```

**Why**:

- `remote-notification`: Silent push notifications for CloudKit sync
- `processing`: Background tasks for streak validation

---

## ✅ Implementation Checklist

In Xcode:

1. **Open Info.plist**

   - Select `FocusCore` target → Info tab
   - Or right-click `Info.plist` in Project Navigator
2. **Add Privacy Descriptions**

   - [X]  NSCameraUsageDescription
   - [X]  NSPhotoLibraryUsageDescription
   - [X]  NSPhotoLibraryAddUsageDescription
   - [X]  NSUserNotificationsUsageDescription
3. **Configure Capabilities**

   - Select target → Signing & Capabilities

   - [ ]  Add iCloud (if using CloudKit sync)
   - [X]  Add Push Notifications
   - [X]  Add Sign in with Apple (future)
4. **Set Deployment Info**

   - [ ]  Minimum iOS: 17.0
   - [ ]  Supported orientations: Portrait only (iPhone)
   - [ ]  Devices: iPhone only (for v1.0)
5. **Verify**

   - [ ]  Build succeeds without errors
   - [ ]  Privacy prompts appear when accessing features
   - [ ]  No missing entitlement warnings

---

## 🚨 Common Issues

### Issue: "Missing purpose string"

**Solution**: Add the required `NSCameraUsageDescription` or other privacy key

### Issue: "CloudKit not available"

**Solution**: Enable iCloud capability in Signing & Capabilities tab

### Issue: "Notifications not working"

**Solution**: Request permission in code:

```swift
UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
```

---

## 📝 Next Steps

After adding these configurations:

1. Test camera access in habit completion flow
2. Test notification scheduling
3. Verify all privacy prompts show correct descriptions
4. Test on physical device (notifications require real device)

---

**Reference**: See `ProjectSetup.md` for full environment setup
