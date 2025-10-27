//
//  FocusModeManagerTests.swift
//  FocusCoreTests
//
//  Created on October 27, 2025
//

import XCTest
import CoreData
@testable import FocusCore

final class FocusModeManagerTests: XCTestCase {
    
    // MARK: - Properties
    
    var sut: FocusModeManager!
    var mockSessionRepository: MockFocusSessionRepository!
    var mockCreditEngine: MockCreditEngine!
    var mockAppMonitor: MockAppMonitor!
    
    // MARK: - Setup & Teardown
    
    override func setUp() {
        super.setUp()
        
        mockSessionRepository = MockFocusSessionRepository()
        mockCreditEngine = MockCreditEngine()
        mockAppMonitor = MockAppMonitor()
        
        sut = FocusModeManager(
            focusSessionRepository: mockSessionRepository,
            creditEngine: mockCreditEngine,
            appMonitor: mockAppMonitor
        )
    }
    
    override func tearDown() {
        sut = nil
        mockSessionRepository = nil
        mockCreditEngine = nil
        mockAppMonitor = nil
        
        super.tearDown()
    }
    
    // MARK: - State Tests
    
    func testIsFocusModeActive_WithNoSession_ReturnsFalse() {
        // Given
        mockSessionRepository.mockActiveSession = nil
        
        // When
        let isActive = sut.isFocusModeActive
        
        // Then
        XCTAssertFalse(isActive)
    }
    
    func testIsFocusModeActive_WithActiveSession_ReturnsTrue() {
        // Given
        mockSessionRepository.mockActiveSession = createMockSession()
        
        // When
        let isActive = sut.isFocusModeActive
        
        // Then
        XCTAssertTrue(isActive)
    }
    
    func testCurrentFocusSession_ReturnsActiveSession() {
        // Given
        let session = createMockSession()
        mockSessionRepository.mockActiveSession = session
        
        // When
        let current = sut.currentFocusSession
        
        // Then
        XCTAssertEqual(current?.id, session.id)
    }
    
    // MARK: - Start Focus Mode Tests
    
    func testStartFocusMode_Success_CreatesSession() {
        // Given
        mockCreditEngine.mockBalance = 100
        mockSessionRepository.mockActiveSession = nil
        
        // When
        let result = sut.startFocusMode(
            appID: "com.test.app",
            appName: "Test App",
            duration: 30,
            creditsToSpend: 20
        )
        
        // Then
        XCTAssertTrue(result.isSuccess)
        XCTAssertEqual(mockCreditEngine.spendCallCount, 1)
        XCTAssertEqual(mockSessionRepository.createCallCount, 1)
        XCTAssertEqual(mockAppMonitor.startTrackingCallCount, 1)
    }
    
    func testStartFocusMode_AlreadyActive_ReturnsError() {
        // Given
        mockSessionRepository.mockActiveSession = createMockSession()
        
        // When
        let result = sut.startFocusMode(
            appID: "com.test.app",
            appName: "Test App",
            duration: 30,
            creditsToSpend: 20
        )
        
        // Then
        XCTAssertTrue(result.isFailure)
        if case .failure(let error) = result {
            XCTAssertEqual(error, .alreadyActive)
        }
    }
    
    func testStartFocusMode_InvalidDuration_TooShort_ReturnsError() {
        // Given
        mockCreditEngine.mockBalance = 100
        
        // When
        let result = sut.startFocusMode(
            appID: "com.test.app",
            appName: "Test App",
            duration: 0,
            creditsToSpend: 20
        )
        
        // Then
        XCTAssertTrue(result.isFailure)
        if case .failure(let error) = result {
            XCTAssertEqual(error, .invalidDuration)
        }
    }
    
    func testStartFocusMode_InvalidDuration_TooLong_ReturnsError() {
        // Given
        mockCreditEngine.mockBalance = 100
        
        // When
        let result = sut.startFocusMode(
            appID: "com.test.app",
            appName: "Test App",
            duration: 200,
            creditsToSpend: 20
        )
        
        // Then
        XCTAssertTrue(result.isFailure)
        if case .failure(let error) = result {
            XCTAssertEqual(error, .invalidDuration)
        }
    }
    
    func testStartFocusMode_InsufficientCredits_ReturnsError() {
        // Given
        mockCreditEngine.mockBalance = 10
        
        // When
        let result = sut.startFocusMode(
            appID: "com.test.app",
            appName: "Test App",
            duration: 30,
            creditsToSpend: 20
        )
        
        // Then
        XCTAssertTrue(result.isFailure)
        if case .failure(let error) = result {
            XCTAssertEqual(error, .insufficientCredits)
        }
    }
    
    func testStartFocusMode_SpendFails_ReturnsError() {
        // Given
        mockCreditEngine.mockBalance = 100
        mockCreditEngine.shouldSpendFail = true
        
        // When
        let result = sut.startFocusMode(
            appID: "com.test.app",
            appName: "Test App",
            duration: 30,
            creditsToSpend: 20
        )
        
        // Then
        XCTAssertTrue(result.isFailure)
    }
    
    // MARK: - End Focus Mode Tests
    
    func testEndFocusMode_WithActiveSession_EndsSession() {
        // Given
        let session = createMockSession()
        mockSessionRepository.mockActiveSession = session
        mockAppMonitor.mockDuration = 1800 // 30 minutes
        
        // When
        let duration = sut.endFocusMode(reflect: false)
        
        // Then
        XCTAssertEqual(duration, 30)
        XCTAssertEqual(mockAppMonitor.stopTrackingCallCount, 1)
        XCTAssertEqual(mockSessionRepository.endSessionCallCount, 1)
    }
    
    func testEndFocusMode_WithReflect_MarksAsReflected() {
        // Given
        let session = createMockSession()
        mockSessionRepository.mockActiveSession = session
        mockAppMonitor.mockDuration = 1800
        
        // When
        _ = sut.endFocusMode(reflect: true)
        
        // Then
        XCTAssertEqual(mockSessionRepository.markAsReflectedCallCount, 1)
    }
    
    func testEndFocusMode_NoActiveSession_ReturnsZero() {
        // Given
        mockSessionRepository.mockActiveSession = nil
        
        // When
        let duration = sut.endFocusMode(reflect: false)
        
        // Then
        XCTAssertEqual(duration, 0)
        XCTAssertEqual(mockAppMonitor.stopTrackingCallCount, 0)
    }
    
    // MARK: - Expiration Tests
    
    func testHasFocusModeExpired_NotExpired_ReturnsFalse() {
        // Given
        let session = createMockSession()
        session.expiresAt = Date().addingTimeInterval(600) // 10 minutes future
        mockSessionRepository.mockActiveSession = session
        
        // When
        let expired = sut.hasFocusModeExpired()
        
        // Then
        XCTAssertFalse(expired)
    }
    
    func testHasFocusModeExpired_Expired_ReturnsTrue() {
        // Given
        let session = createMockSession()
        session.expiresAt = Date().addingTimeInterval(-600) // 10 minutes past
        mockSessionRepository.mockActiveSession = session
        
        // When
        let expired = sut.hasFocusModeExpired()
        
        // Then
        XCTAssertTrue(expired)
    }
    
    func testGetRemainingTime_WithActiveSession_ReturnsCorrectTime() {
        // Given
        let session = createMockSession()
        session.expiresAt = Date().addingTimeInterval(300) // 5 minutes
        mockSessionRepository.mockActiveSession = session
        
        // When
        let remaining = sut.getRemainingTime()
        
        // Then
        XCTAssertGreaterThan(remaining, 290) // ~5 minutes
        XCTAssertLessThan(remaining, 310)
    }
    
    func testGetRemainingTime_NoActiveSession_ReturnsZero() {
        // Given
        mockSessionRepository.mockActiveSession = nil
        
        // When
        let remaining = sut.getRemainingTime()
        
        // Then
        XCTAssertEqual(remaining, 0)
    }
    
    // MARK: - App Blocking Tests
    
    func testIsAppBlocked_NoFocusMode_RestrictedApp_ReturnsTrue() {
        // Given
        mockSessionRepository.mockActiveSession = nil
        mockAppMonitor.restrictedApps = ["com.facebook.Facebook"]
        
        // When
        let blocked = sut.isAppBlocked("com.facebook.Facebook")
        
        // Then
        XCTAssertTrue(blocked)
    }
    
    func testIsAppBlocked_NoFocusMode_NormalApp_ReturnsFalse() {
        // Given
        mockSessionRepository.mockActiveSession = nil
        mockAppMonitor.restrictedApps = []
        
        // When
        let blocked = sut.isAppBlocked("com.example.productivity")
        
        // Then
        XCTAssertFalse(blocked)
    }
    
    func testIsAppBlocked_ActiveFocusMode_SameApp_ReturnsFalse() {
        // Given
        let session = createMockSession(appID: "com.test.app")
        mockSessionRepository.mockActiveSession = session
        
        // When
        let blocked = sut.isAppBlocked("com.test.app")
        
        // Then
        XCTAssertFalse(blocked)
    }
    
    func testIsAppBlocked_ActiveFocusMode_DifferentApp_ReturnsTrue() {
        // Given
        let session = createMockSession(appID: "com.test.app")
        mockSessionRepository.mockActiveSession = session
        
        // When
        let blocked = sut.isAppBlocked("com.other.app")
        
        // Then
        XCTAssertTrue(blocked)
    }
    
    func testCanAffordApp_SufficientCredits_ReturnsTrue() {
        // Given
        mockCreditEngine.mockBalance = 100
        mockAppMonitor.mockCreditCost = 30
        
        // When
        let canAfford = sut.canAffordApp("com.test.app", duration: 30)
        
        // Then
        XCTAssertTrue(canAfford)
    }
    
    func testCanAffordApp_InsufficientCredits_ReturnsFalse() {
        // Given
        mockCreditEngine.mockBalance = 20
        mockAppMonitor.mockCreditCost = 30
        
        // When
        let canAfford = sut.canAffordApp("com.test.app", duration: 30)
        
        // Then
        XCTAssertFalse(canAfford)
    }
    
    func testGetTimeUntilAvailable_NoFocusMode_ReturnsZero() {
        // Given
        mockSessionRepository.mockActiveSession = nil
        
        // When
        let time = sut.getTimeUntilAvailable(for: "com.test.app")
        
        // Then
        XCTAssertEqual(time, 0)
    }
    
    func testGetTimeUntilAvailable_ActiveApp_ReturnsZero() {
        // Given
        let session = createMockSession(appID: "com.test.app")
        mockSessionRepository.mockActiveSession = session
        
        // When
        let time = sut.getTimeUntilAvailable(for: "com.test.app")
        
        // Then
        XCTAssertEqual(time, 0)
    }
    
    func testGetTimeUntilAvailable_DifferentApp_ReturnsRemainingTime() {
        // Given
        let session = createMockSession(appID: "com.test.app")
        session.expiresAt = Date().addingTimeInterval(600) // 10 minutes
        mockSessionRepository.mockActiveSession = session
        
        // When
        let time = sut.getTimeUntilAvailable(for: "com.other.app")
        
        // Then
        XCTAssertGreaterThan(time, 590)
        XCTAssertLessThan(time, 610)
    }
    
    // MARK: - Helper Methods
    
    private func createMockSession(appID: String = "com.test.app") -> FocusSession {
        let session = FocusSession(context: CoreDataStack.shared.viewContext)
        session.id = UUID()
        session.appID = appID
        session.appName = "Test App"
        session.startedAt = Date()
        session.expiresAt = Date().addingTimeInterval(1800)
        session.duration = 1800
        session.creditsSpent = 20
        return session
    }
}

// MARK: - Mock Focus Session Repository

class MockFocusSessionRepository: FocusSessionRepositoryProtocol {
    var mockActiveSession: FocusSession?
    var createCallCount = 0
    var endSessionCallCount = 0
    var markAsReflectedCallCount = 0
    
    func fetchAll() -> [FocusSession] { [] }
    
    func fetchActiveSession() -> FocusSession? {
        return mockActiveSession
    }
    
    func fetchSessions(for appID: String) -> [FocusSession] { [] }
    
    func createSession(appID: String, appName: String, duration: TimeInterval, creditsSpent: Int) -> FocusSession {
        createCallCount += 1
        let session = FocusSession(context: CoreDataStack.shared.viewContext)
        session.id = UUID()
        session.appID = appID
        session.appName = appName
        session.duration = Int32(duration)
        session.creditsSpent = Int16(creditsSpent)
        session.startedAt = Date()
        session.expiresAt = Date().addingTimeInterval(duration)
        return session
    }
    
    func fetchSessions(from startDate: Date, to endDate: Date) -> [FocusSession] { [] }
    
    func endSession(_ session: FocusSession) {
        endSessionCallCount += 1
        session.endedEarly = true
    }
    
    func markAsReflected(_ session: FocusSession) {
        markAsReflectedCallCount += 1
        session.wasReflected = true
    }
    
    func deleteExpiredSessions(before date: Date) {}
}

// MARK: - Mock Credit Engine

class MockCreditEngine: CreditEngineProtocol {
    var mockBalance = 0
    var shouldSpendFail = false
    var spendCallCount = 0
    
    var currentBalance: Int { mockBalance }
    var creditsEarnedToday: Int { 0 }
    
    func fetchBalance() -> Int {
        return mockBalance
    }
    
    func calculateCredits(baseValue: Int, streak: Int) -> Int {
        return baseValue
    }
    
    func awardCredits(amount: Int, habitID: UUID, habitName: String) -> (success: Bool, creditsAwarded: Int) {
        mockBalance += amount
        return (true, amount)
    }
    
    func spendCredits(amount: Int, appID: String, appName: String) -> Bool {
        spendCallCount += 1
        if shouldSpendFail { return false }
        if amount > mockBalance { return false }
        mockBalance -= amount
        return true
    }
    
    func fetchRecentTransactions(limit: Int) -> [CreditTransaction] { [] }
    func fetchTransactions(from: Date, to: Date) -> [CreditTransaction] { [] }
    func resetDailyCredits() {}
}
// MARK: - Mock App Monitor

class MockAppMonitor: AppMonitorProtocol {
    var startTrackingCallCount = 0
    var stopTrackingCallCount = 0
    var mockDuration: TimeInterval = 0
    var mockCreditCost = 0
    var restrictedApps: [String] = []
    
    func startTracking(appID: String, appName: String) {
        startTrackingCallCount += 1
    }
    
    func stopTracking() -> TimeInterval {
        stopTrackingCallCount += 1
        return mockDuration
    }
    
    func getCurrentSession() -> AppTrackingSession? { nil }
    func getTodayScreenTime() -> Int { 0 }
    func getScreenTime(for date: Date) -> Int { 0 }
    func getScreenTime(from: Date, to: Date) -> Int { 0 }
    func getTodayAppBreakdown() -> [String: Int] { [:] }
    func getAppBreakdown(for date: Date) -> [String: Int] { [:] }
    func getMostUsedApps(limit: Int) -> [AppUsageInfo] { [] }
    func getMostUsedApps(from: Date, to: Date, limit: Int) -> [AppUsageInfo] { [] }
    
    func requiresCredits(_ appID: String) -> Bool {
        return restrictedApps.contains(appID)
    }
    
    func getCreditCost(for appID: String, duration: Int) -> Int {
        return mockCreditCost
    }
}

// MARK: - Result Extension

extension Result {
    var isSuccess: Bool {
        if case .success = self { return true }
        return false
    }
    
    var isFailure: Bool {
        if case .failure = self { return true }
        return false
    }
}
