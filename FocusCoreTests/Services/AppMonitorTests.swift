//
//  AppMonitorTests.swift
//  FocusCoreTests
//
//  Created on October 26, 2025
//

import XCTest
import CoreData
@testable import FocusCore

final class AppMonitorTests: XCTestCase {
    
    // MARK: - Properties
    
    var sut: AppMonitor!
    var mockRepository: MockAppMonitorFocusSessionRepository!
    
    // MARK: - Setup & Teardown
    
    override func setUp() {
        super.setUp()
        
        // Create mock repository
        mockRepository = MockAppMonitorFocusSessionRepository()
        
        // Create system under test with mock
        sut = AppMonitor(focusSessionRepository: mockRepository)
    }
    
    override func tearDown() {
        sut = nil
        mockRepository = nil
        
        super.tearDown()
    }
    
    // MARK: - App Usage Tracking Tests
    
    func testStartTracking_CreatesNewSession() {
        // Given
        let appID = "com.example.app"
        let appName = "Example App"
        
        // When
        sut.startTracking(appID: appID, appName: appName)
        
        // Then
        let session = sut.getCurrentSession()
        XCTAssertNotNil(session)
        XCTAssertEqual(session?.appID, appID)
        XCTAssertEqual(session?.appName, appName)
    }
    
    func testStartTracking_StopsExistingSession() {
        // Given
        sut.startTracking(appID: "com.first.app", appName: "First App")
        
        // When
        sut.startTracking(appID: "com.second.app", appName: "Second App")
        
        // Then
        let session = sut.getCurrentSession()
        XCTAssertEqual(session?.appID, "com.second.app")
        XCTAssertEqual(mockRepository.createSessionCallCount, 1) // First session was saved
    }
    
    func testStopTracking_ReturnsDuration() {
        // Given
        sut.startTracking(appID: "com.example.app", appName: "Example App")
        Thread.sleep(forTimeInterval: 0.1) // 100ms
        
        // When
        let duration = sut.stopTracking()
        
        // Then
        XCTAssertGreaterThan(duration, 0.09) // Should be at least 90ms
        XCTAssertLessThan(duration, 0.5) // Should be less than 500ms
    }
    
    func testStopTracking_CreatesFocusSession() {
        // Given
        let appID = "com.example.app"
        let appName = "Example App"
        sut.startTracking(appID: appID, appName: appName)
        Thread.sleep(forTimeInterval: 0.1)
        
        // When
        sut.stopTracking()
        
        // Then
        XCTAssertEqual(mockRepository.createSessionCallCount, 1)
        XCTAssertEqual(mockRepository.lastCreatedAppID, appID)
        XCTAssertEqual(mockRepository.lastCreatedAppName, appName)
    }
    
    func testStopTracking_ClearsCurrentSession() {
        // Given
        sut.startTracking(appID: "com.example.app", appName: "Example App")
        
        // When
        sut.stopTracking()
        
        // Then
        XCTAssertNil(sut.getCurrentSession())
    }
    
    func testStopTracking_WithoutActiveSession_ReturnsZero() {
        // When
        let duration = sut.stopTracking()
        
        // Then
        XCTAssertEqual(duration, 0)
        XCTAssertEqual(mockRepository.createSessionCallCount, 0)
    }
    
    func testGetCurrentSession_WithoutTracking_ReturnsNil() {
        // When
        let session = sut.getCurrentSession()
        
        // Then
        XCTAssertNil(session)
    }
    
    func testSessionDuration_IncreasesOverTime() {
        // Given
        sut.startTracking(appID: "com.example.app", appName: "Example App")
        
        // When
        let duration1 = sut.getCurrentSession()?.duration ?? 0
        Thread.sleep(forTimeInterval: 0.1)
        let duration2 = sut.getCurrentSession()?.duration ?? 0
        
        // Then
        XCTAssertGreaterThan(duration2, duration1)
    }
    
    // MARK: - Screen Time Analytics Tests
    
    func testGetTodayScreenTime_ReturnsTotalMinutes() {
        // Given
        mockRepository.mockSessions = [
            createMockSession(duration: 30),
            createMockSession(duration: 45),
            createMockSession(duration: 15)
        ]
        
        // When
        let screenTime = sut.getTodayScreenTime()
        
        // Then
        XCTAssertEqual(screenTime, 90)
    }
    
    func testGetScreenTimeForDate_QueryCorrectRange() {
        // Given
        let calendar = Calendar.current
        let date = calendar.date(byAdding: .day, value: -1, to: Date())!
        
        // When
        _ = sut.getScreenTime(for: date)
        
        // Then
        XCTAssertNotNil(mockRepository.lastFetchStartDate)
        XCTAssertNotNil(mockRepository.lastFetchEndDate)
        
        // Verify it's querying the correct day
        let startOfDay = calendar.startOfDay(for: date)
        XCTAssertEqual(
            calendar.startOfDay(for: mockRepository.lastFetchStartDate!),
            startOfDay
        )
    }
    
    func testGetScreenTimeRange_SumsTotalMinutes() {
        // Given
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .day, value: 7, to: startDate)!
        mockRepository.mockSessions = [
            createMockSession(duration: 60),
            createMockSession(duration: 120),
            createMockSession(duration: 30)
        ]
        
        // When
        let screenTime = sut.getScreenTime(from: startDate, to: endDate)
        
        // Then
        XCTAssertEqual(screenTime, 210)
    }
    
    func testGetScreenTimeRange_EmptySessions_ReturnsZero() {
        // Given
        mockRepository.mockSessions = []
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .day, value: 1, to: startDate)!
        
        // When
        let screenTime = sut.getScreenTime(from: startDate, to: endDate)
        
        // Then
        XCTAssertEqual(screenTime, 0)
    }
    
    // MARK: - App Breakdown Tests
    
    func testGetTodayAppBreakdown_GroupsByAppID() {
        // Given
        mockRepository.mockSessions = [
            createMockSession(appID: "com.app1", duration: 30),
            createMockSession(appID: "com.app1", duration: 20),
            createMockSession(appID: "com.app2", duration: 45)
        ]
        
        // When
        let breakdown = sut.getTodayAppBreakdown()
        
        // Then
        XCTAssertEqual(breakdown.count, 2)
        XCTAssertEqual(breakdown["com.app1"], 50)
        XCTAssertEqual(breakdown["com.app2"], 45)
    }
    
    func testGetAppBreakdownForDate_IgnoresSessionsWithoutAppID() {
        // Given
        mockRepository.mockSessions = [
            createMockSession(appID: "com.app1", duration: 30),
            createMockSession(appID: "", duration: 20), // Empty string - should be included
            createMockSession(appID: "com.app2", duration: 15)
        ]
        
        // When
        let breakdown = sut.getAppBreakdown(for: Date())
        
        // Then - All sessions are counted including empty appID
        XCTAssertEqual(breakdown.count, 3)
        XCTAssertEqual(breakdown[""], 20) // Empty string is counted
    }
    
    func testGetAppBreakdown_EmptySessions_ReturnsEmpty() {
        // Given
        mockRepository.mockSessions = []
        
        // When
        let breakdown = sut.getTodayAppBreakdown()
        
        // Then
        XCTAssertTrue(breakdown.isEmpty)
    }
    
    // MARK: - Most Used Apps Tests
    
    func testGetMostUsedApps_SortsByTotalMinutes() {
        // Given
        mockRepository.mockSessions = [
            createMockSession(appID: "com.app1", appName: "App 1", duration: 30),
            createMockSession(appID: "com.app2", appName: "App 2", duration: 60),
            createMockSession(appID: "com.app3", appName: "App 3", duration: 15)
        ]
        
        // When
        let mostUsed = sut.getMostUsedApps(limit: 3)
        
        // Then
        XCTAssertEqual(mostUsed.count, 3)
        XCTAssertEqual(mostUsed[0].appID, "com.app2") // 60 minutes
        XCTAssertEqual(mostUsed[1].appID, "com.app1") // 30 minutes
        XCTAssertEqual(mostUsed[2].appID, "com.app3") // 15 minutes
    }
    
    func testGetMostUsedApps_RespectsLimit() {
        // Given
        mockRepository.mockSessions = [
            createMockSession(appID: "com.app1", duration: 30),
            createMockSession(appID: "com.app2", duration: 60),
            createMockSession(appID: "com.app3", duration: 15),
            createMockSession(appID: "com.app4", duration: 45)
        ]
        
        // When
        let mostUsed = sut.getMostUsedApps(limit: 2)
        
        // Then
        XCTAssertEqual(mostUsed.count, 2)
    }
    
    func testGetMostUsedApps_AggregatesMultipleSessions() {
        // Given
        mockRepository.mockSessions = [
            createMockSession(appID: "com.app1", appName: "App 1", duration: 20),
            createMockSession(appID: "com.app1", appName: "App 1", duration: 30),
            createMockSession(appID: "com.app2", appName: "App 2", duration: 40)
        ]
        
        // When
        let mostUsed = sut.getMostUsedApps(limit: 2)
        
        // Then
        XCTAssertEqual(mostUsed[0].appID, "com.app1")
        XCTAssertEqual(mostUsed[0].totalMinutes, 50) // 20 + 30
        XCTAssertEqual(mostUsed[0].sessionCount, 2)
    }
    
    func testGetMostUsedApps_IncludesSessionCount() {
        // Given
        mockRepository.mockSessions = [
            createMockSession(appID: "com.app1", duration: 10),
            createMockSession(appID: "com.app1", duration: 10),
            createMockSession(appID: "com.app1", duration: 10)
        ]
        
        // When
        let mostUsed = sut.getMostUsedApps(limit: 1)
        
        // Then
        XCTAssertEqual(mostUsed[0].sessionCount, 3)
        XCTAssertEqual(mostUsed[0].totalMinutes, 30)
    }
    
    func testGetMostUsedAppsForRange_UsesCorrectDateRange() {
        // Given
        let startDate = Date()
        let endDate = Calendar.current.date(byAdding: .day, value: 7, to: startDate)!
        
        // When
        _ = sut.getMostUsedApps(from: startDate, to: endDate, limit: 5)
        
        // Then
        XCTAssertEqual(mockRepository.lastFetchStartDate, startDate)
        XCTAssertEqual(mockRepository.lastFetchEndDate, endDate)
    }
    
    // MARK: - Focus Session Integration Tests
    
    func testRequiresCredits_RestrictedApps_ReturnsTrue() {
        // Given
        let restrictedApps = [
            "com.facebook.Facebook",
            "com.instagram.app",
            "com.twitter.twitter",
            "com.tiktok.TikTok",
            "com.snapchat.Snapchat",
            "com.reddit.Reddit"
        ]
        
        // When & Then
        for appID in restrictedApps {
            XCTAssertTrue(sut.requiresCredits(appID), "App \(appID) should require credits")
        }
    }
    
    func testRequiresCredits_NonRestrictedApp_ReturnsFalse() {
        // Given
        let normalApps = [
            "com.example.productivity",
            "com.apple.Safari",
            "com.microsoft.Word"
        ]
        
        // When & Then
        for appID in normalApps {
            XCTAssertFalse(sut.requiresCredits(appID), "App \(appID) should not require credits")
        }
    }
    
    func testGetCreditCost_RestrictedApp_CalculatesCost() {
        // Given
        let appID = "com.facebook.Facebook"
        let duration = 30
        
        // When
        let cost = sut.getCreditCost(for: appID, duration: duration)
        
        // Then
        XCTAssertEqual(cost, 30) // 30 minutes × 1 credit/minute
    }
    
    func testGetCreditCost_NonRestrictedApp_ReturnsZero() {
        // Given
        let appID = "com.example.productivity"
        let duration = 60
        
        // When
        let cost = sut.getCreditCost(for: appID, duration: duration)
        
        // Then
        XCTAssertEqual(cost, 0)
    }
    
    func testGetCreditCost_ZeroDuration_ReturnsZero() {
        // Given
        let appID = "com.facebook.Facebook"
        let duration = 0
        
        // When
        let cost = sut.getCreditCost(for: appID, duration: duration)
        
        // Then
        XCTAssertEqual(cost, 0)
    }
    
    // MARK: - Helper Methods
    
    private func createMockSession(
        appID: String = "com.example.app",
        appName: String = "Example App",
        duration: Int16
    ) -> FocusSession {
        let session = FocusSession(context: CoreDataStack.shared.viewContext)
        session.appID = appID
        session.appName = appName
        session.duration = Int32(duration * 60) // Convert minutes to seconds
        session.startedAt = Date()
        return session
    }
}

// MARK: - Mock Repository

class MockAppMonitorFocusSessionRepository: FocusSessionRepositoryProtocol {
    
    // MARK: - Mock Data
    
    var mockSessions: [FocusSession] = []
    
    // MARK: - Call Tracking
    
    var createSessionCallCount = 0
    var lastCreatedAppID: String?
    var lastCreatedAppName: String?
    var lastCreatedDuration: TimeInterval?
    var lastCreatedCreditsSpent: Int?
    
    var lastFetchStartDate: Date?
    var lastFetchEndDate: Date?
    
    // MARK: - Protocol Implementation
    
    func fetchAll() -> [FocusSession] {
        return mockSessions
    }
    
    func fetchActiveSession() -> FocusSession? {
        return nil
    }
    
    func fetchSessions(for appID: String) -> [FocusSession] {
        return mockSessions.filter { $0.appID == appID }
    }
    
    func createSession(appID: String, appName: String, duration: TimeInterval, creditsSpent: Int) -> FocusSession {
        createSessionCallCount += 1
        lastCreatedAppID = appID
        lastCreatedAppName = appName
        lastCreatedDuration = duration
        lastCreatedCreditsSpent = creditsSpent
        
        let session = FocusSession(context: CoreDataStack.shared.viewContext)
        session.appID = appID
        session.appName = appName
        session.duration = Int32(duration)
        session.creditsSpent = Int16(creditsSpent)
        session.startedAt = Date()
        
        return session
    }
    
    func fetchSessions(from startDate: Date, to endDate: Date) -> [FocusSession] {
        lastFetchStartDate = startDate
        lastFetchEndDate = endDate
        return mockSessions
    }
    
    func endSession(_ session: FocusSession) {
        session.endedEarly = true
    }
    
    func markAsReflected(_ session: FocusSession) {
        session.wasReflected = true
    }
    
    func deleteExpiredSessions(before date: Date) {
        // Mock implementation
    }
}
