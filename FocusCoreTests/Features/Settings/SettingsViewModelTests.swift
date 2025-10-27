//
//  SettingsViewModelTests.swift
//  FocusCoreTests
//
//  Created on 2025-10-27.
//

import XCTest
import Combine
import CoreData
@testable import FocusCore

@MainActor
final class SettingsViewModelTests: XCTestCase {
    // MARK: - Properties
    
    var sut: SettingsViewModel!
    var mockNotificationManager: MockNotificationManager!
    var mockHabitRepository: MockHabitRepository!
    var mockCreditEngine: MockSettingsCreditEngine!
    var cancellables: Set<AnyCancellable>!
    
    // MARK: - Setup & Teardown
    
    override func setUp() {
        super.setUp()
        
        mockNotificationManager = MockNotificationManager()
        mockHabitRepository = MockHabitRepository()
        mockCreditEngine = MockSettingsCreditEngine()
        cancellables = Set<AnyCancellable>()
        
        // Clear UserDefaults
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.habitRemindersEnabled)
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.focusEndNotificationsEnabled)
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.achievementNotificationsEnabled)
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.defaultFocusDuration)
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.breakDuration)
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.extendDuration)
        
        sut = SettingsViewModel(
            notificationManager: mockNotificationManager,
            habitRepository: mockHabitRepository,
            creditEngine: mockCreditEngine
        )
    }
    
    override func tearDown() {
        sut = nil
        mockNotificationManager = nil
        mockHabitRepository = nil
        mockCreditEngine = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testInitialization_LoadsDefaultSettings() {
        // Then
        XCTAssertEqual(sut.defaultFocusDuration, 25 * 60, "Default focus duration should be 25 minutes")
        XCTAssertEqual(sut.breakDuration, 5 * 60, "Default break duration should be 5 minutes")
        XCTAssertEqual(sut.extendDuration, 15 * 60, "Default extend duration should be 15 minutes")
    }
    
    func testInitialization_LoadsSavedSettings() {
        // Given
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: Constants.UserDefaultsKeys.habitRemindersEnabled)
        defaults.set(false, forKey: Constants.UserDefaultsKeys.focusEndNotificationsEnabled)
        defaults.set(30 * 60.0, forKey: Constants.UserDefaultsKeys.defaultFocusDuration)
        
        // When
        let viewModel = SettingsViewModel(
            notificationManager: mockNotificationManager,
            habitRepository: mockHabitRepository,
            creditEngine: mockCreditEngine
        )
        
        // Then
        XCTAssertTrue(viewModel.habitRemindersEnabled)
        XCTAssertFalse(viewModel.focusEndNotificationsEnabled)
        XCTAssertEqual(viewModel.defaultFocusDuration, 30 * 60)
    }
    
    // MARK: - Settings Management Tests
    
    func testSaveSettings_PersistsNotificationPreferences() {
        // Given
        sut.habitRemindersEnabled = true
        sut.focusEndNotificationsEnabled = false
        sut.achievementNotificationsEnabled = true
        
        // When
        sut.saveSettings()
        
        // Then
        let defaults = UserDefaults.standard
        XCTAssertTrue(defaults.bool(forKey: Constants.UserDefaultsKeys.habitRemindersEnabled))
        XCTAssertFalse(defaults.bool(forKey: Constants.UserDefaultsKeys.focusEndNotificationsEnabled))
        XCTAssertTrue(defaults.bool(forKey: Constants.UserDefaultsKeys.achievementNotificationsEnabled))
    }
    
    func testSaveSettings_PersistsFocusPreferences() {
        // Given
        sut.defaultFocusDuration = 45 * 60
        sut.breakDuration = 10 * 60
        sut.extendDuration = 20 * 60
        
        // When
        sut.saveSettings()
        
        // Then
        let defaults = UserDefaults.standard
        XCTAssertEqual(defaults.double(forKey: Constants.UserDefaultsKeys.defaultFocusDuration), 45 * 60)
        XCTAssertEqual(defaults.double(forKey: Constants.UserDefaultsKeys.breakDuration), 10 * 60)
        XCTAssertEqual(defaults.double(forKey: Constants.UserDefaultsKeys.extendDuration), 20 * 60)
    }
    
    func testLoadSettings_RestoresPersistedSettings() {
        // Given
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: Constants.UserDefaultsKeys.habitRemindersEnabled)
        defaults.set(50 * 60.0, forKey: Constants.UserDefaultsKeys.defaultFocusDuration)
        defaults.set(15 * 60.0, forKey: Constants.UserDefaultsKeys.breakDuration)
        
        // When
        sut.loadSettings()
        
        // Then
        XCTAssertTrue(sut.habitRemindersEnabled)
        XCTAssertEqual(sut.defaultFocusDuration, 50 * 60)
        XCTAssertEqual(sut.breakDuration, 15 * 60)
    }
    
    // MARK: - Notification Management Tests
    
    func testRequestNotificationPermission_Success_UpdatesState() async {
        // Given
        mockNotificationManager.shouldGrantPermission = true
        
        // When
        await sut.requestNotificationPermission()
        
        // Then
        XCTAssertTrue(sut.notificationsEnabled)
        XCTAssertTrue(mockNotificationManager.requestPermissionCalled)
    }
    
    func testRequestNotificationPermission_Denied_UpdatesState() async {
        // Given
        mockNotificationManager.shouldGrantPermission = false
        
        // When
        await sut.requestNotificationPermission()
        
        // Then
        XCTAssertFalse(sut.notificationsEnabled)
        XCTAssertTrue(mockNotificationManager.requestPermissionCalled)
    }
    
    func testRequestNotificationPermission_Error_HandlesGracefully() async {
        // Given
        mockNotificationManager.shouldThrowError = true
        
        // When
        await sut.requestNotificationPermission()
        
        // Then - Should not crash
        XCTAssertTrue(mockNotificationManager.requestPermissionCalled)
    }
    
    // MARK: - Data Management Tests
    
    func testDeleteAllData_DeletesHabits() async {
        // Given
        let habit1 = Habit(context: CoreDataStack.shared.viewContext)
        habit1.name = "Test Habit 1"
        let habit2 = Habit(context: CoreDataStack.shared.viewContext)
        habit2.name = "Test Habit 2"
        mockHabitRepository.habits = [habit1, habit2]
        
        // When
        sut.deleteAllData()
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        // Then
        XCTAssertEqual(mockHabitRepository.deleteCallCount, 2)
    }
    
    func testDeleteAllData_ResetsCredits() async {
        // Given
        mockCreditEngine.currentBalance = 100
        
        // When
        sut.deleteAllData()
        
        // Wait for async operation
        try? await Task.sleep(nanoseconds: 100_000_000)
        
        // Then
        XCTAssertTrue(mockCreditEngine.spendCreditsCalled)
    }
    
    func testDeleteAllData_UpdatesLoadingState() async {
        // Given
        XCTAssertFalse(sut.isDeletingData)
        
        // When
        sut.showDeleteConfirmation = true
        sut.deleteAllData()
        
        // Then - Should set to true during deletion
        XCTAssertTrue(sut.isDeletingData)
        
        // Wait for completion
        try? await Task.sleep(nanoseconds: 200_000_000)
        
        // Should reset to false
        XCTAssertFalse(sut.isDeletingData)
        XCTAssertFalse(sut.showDeleteConfirmation)
    }
    
    // MARK: - Onboarding Tests
    
    func testResetOnboarding_ClearsUserDefaults() {
        // Given
        UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.hasCompletedOnboarding)
        
        // When
        sut.resetOnboarding()
        
        // Then
        XCTAssertFalse(UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.hasCompletedOnboarding))
        XCTAssertTrue(sut.showOnboarding)
    }
    
    // MARK: - App Info Tests
    
    func testAppVersion_ReturnsValidVersion() {
        // When
        let version = sut.appVersion
        
        // Then
        XCTAssertFalse(version.isEmpty)
    }
    
    func testBuildNumber_ReturnsValidBuild() {
        // When
        let build = sut.buildNumber
        
        // Then
        XCTAssertFalse(build.isEmpty)
    }
    
    func testFormattedVersion_IncludesVersionAndBuild() {
        // When
        let formatted = sut.formattedVersion
        
        // Then
        XCTAssertTrue(formatted.contains("("))
        XCTAssertTrue(formatted.contains(")"))
    }
}

// MARK: - Mock Notification Manager

class MockNotificationManager: NotificationManagerProtocol {
    var requestPermissionCalled = false
    var shouldGrantPermission = true
    var shouldThrowError = false
    
    func requestPermission() async -> Bool {
        requestPermissionCalled = true
        return shouldGrantPermission
    }
    
    func isAuthorized() async -> Bool {
        return shouldGrantPermission
    }
    
    func scheduleHabitReminder(for habit: Habit, at time: Date) {
        // No-op
    }
    
    func cancelHabitReminder(for habit: Habit) {
        // No-op
    }
    
    func updateHabitReminder(for habit: Habit, to time: Date) {
        // No-op
    }
    
    func scheduleFocusEndNotification(for session: FocusSession, appName: String) {
        // No-op
    }
    
    func cancelFocusEndNotification(for session: FocusSession) {
        // No-op
    }
    
    func notifyStreakMilestone(for habit: Habit, days: Int) {
        // No-op
    }
    
    func notifyCreditMilestone(credits: Int) {
        // No-op
    }
    
    func cancelAllNotifications() {
        // No-op
    }
    
    func getPendingNotificationCount() async -> Int {
        return 0
    }
}

// MARK: - Mock Habit Repository

class MockHabitRepository: HabitRepositoryProtocol {
    var habits: [Habit] = []
    var deleteCallCount = 0
    
    func fetchAll() -> [Habit] {
        return habits
    }
    
    func fetchActive() -> [Habit] {
        return habits
    }
    
    func fetch(by id: UUID) -> Habit? {
        return habits.first { $0.id == id }
    }
    
    func create(
        name: String,
        frequency: String,
        creditValue: Int,
        iconName: String,
        colorHex: String,
        requiresPhoto: Bool
    ) -> Habit {
        let habit = Habit(context: CoreDataStack.shared.viewContext)
        return habit
    }
    
    func update(_ habit: Habit) {
        // No-op
    }
    
    func delete(_ habit: Habit) {
        deleteCallCount += 1
    }
    
    func completeHabit(_ habit: Habit, photoProof: Data?, creditsEarned: Int) -> HabitLog {
        let log = HabitLog(context: CoreDataStack.shared.viewContext)
        return log
    }
    
    func isCompletedToday(_ habit: Habit) -> Bool {
        return false
    }
    
    func fetchLogs(for habit: Habit, limit: Int) -> [HabitLog] {
        return []
    }
}

// MARK: - Mock Credit Engine

class MockSettingsCreditEngine: CreditEngineProtocol {
    var currentBalance: Int = 0
    var creditsEarnedToday: Int = 0
    var spendCreditsCalled = false
    
    func fetchBalance() -> Int {
        return currentBalance
    }
    
    func calculateCredits(baseValue: Int, streak: Int) -> Int {
        return baseValue
    }
    
    func awardCredits(amount: Int, habitID: UUID, habitName: String) -> (success: Bool, creditsAwarded: Int) {
        return (true, amount)
    }
    
    func spendCredits(amount: Int, appID: String, appName: String) -> Bool {
        spendCreditsCalled = true
        return true
    }
    
    func fetchRecentTransactions(limit: Int) -> [CreditTransaction] {
        return []
    }
    
    func fetchTransactions(from startDate: Date, to endDate: Date) -> [CreditTransaction] {
        return []
    }
    
    func resetDailyCredits() {
        // No-op
    }
}
