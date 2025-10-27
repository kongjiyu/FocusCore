//
//  FocusSessionRepositoryTests.swift
//  FocusCoreTests
//
//  Created on October 26, 2025
//

import XCTest
import CoreData
@testable import FocusCore

final class FocusSessionRepositoryTests: XCTestCase {
    
    var sut: FocusSessionRepository!
    var coreDataStack: CoreDataStack!
    var context: NSManagedObjectContext!
    
    override func setUp() {
        super.setUp()
        coreDataStack = CoreDataStack.shared
        context = coreDataStack.viewContext
        sut = FocusSessionRepository(context: context)
    }
    
    override func tearDown() {
        // Clean up ALL test data to prevent pollution between tests
        deleteAllEntities(from: context)
        
        sut = nil
        context = nil
        super.tearDown()
    }
    
    // Helper to delete all entities
    private func deleteAllEntities(from context: NSManagedObjectContext) {
        let entityNames = ["AppBlockRule", "CreditTransaction", "FocusModeSchedule", 
                          "FocusSession", "Habit", "HabitLog", "MoodEntry", "UserProfile"]
        
        for entityName in entityNames {
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            if let objects = try? context.fetch(fetchRequest) as? [NSManagedObject] {
                objects.forEach { context.delete($0) }
            }
        }
        
        try? context.save()
    }
    
    // MARK: - Create Session Tests
    
    func testCreateSession_WithValidData_CreatesSession() {
        // Given
        let appID = "com.instagram.app"
        let appName = "Instagram"
        let duration: TimeInterval = 300 // 5 minutes
        let creditsSpent = 5
        
        // When
        let session = sut.createSession(
            appID: appID,
            appName: appName,
            duration: duration,
            creditsSpent: creditsSpent
        )
        
        // Then
        XCTAssertNotNil(session.id)
        XCTAssertEqual(session.appID, appID)
        XCTAssertEqual(session.appName, appName)
        XCTAssertEqual(session.duration, Int32(duration))
        XCTAssertEqual(session.creditsSpent, Int16(creditsSpent))
        XCTAssertFalse(session.wasReflected)
        XCTAssertFalse(session.endedEarly)
        XCTAssertNotNil(session.startedAt)
        XCTAssertNotNil(session.expiresAt)
    }
    
    func testCreateSession_SetsCorrectExpirationTime() {
        // Given
        let duration: TimeInterval = 600 // 10 minutes
        let beforeCreation = Date()
        
        // When
        let session = sut.createSession(
            appID: "com.tiktok.app",
            appName: "TikTok",
            duration: duration,
            creditsSpent: 10
        )
        
        // Then
        let expectedExpiration = beforeCreation.addingTimeInterval(duration)
        let actualExpiration = session.expiresAt!
        
        // Allow 2 second tolerance for test execution time
        XCTAssertEqual(actualExpiration.timeIntervalSince1970,
                      expectedExpiration.timeIntervalSince1970,
                      accuracy: 2.0)
    }
    
    // MARK: - Fetch Active Session Tests
    
    func testFetchActiveSession_WhenNoSessions_ReturnsNil() {
        // When
        let session = sut.fetchActiveSession()
        
        // Then
        XCTAssertNil(session)
    }
    
    func testFetchActiveSession_WithActiveSession_ReturnsSession() {
        // Given
        let createdSession = sut.createSession(
            appID: "com.youtube.app",
            appName: "YouTube",
            duration: 300,
            creditsSpent: 5
        )
        
        // When
        let fetchedSession = sut.fetchActiveSession()
        
        // Then
        XCTAssertNotNil(fetchedSession)
        XCTAssertEqual(fetchedSession?.id, createdSession.id)
        XCTAssertFalse(fetchedSession!.endedEarly)
    }
    
    func testFetchActiveSession_WithExpiredSession_ReturnsNil() {
        // Given
        let session = sut.createSession(
            appID: "com.twitter.app",
            appName: "Twitter",
            duration: 300,
            creditsSpent: 5
        )
        // Manually set expiration to past
        session.expiresAt = Date().addingTimeInterval(-60)
        try? context.save()
        
        // When
        let fetchedSession = sut.fetchActiveSession()
        
        // Then
        XCTAssertNil(fetchedSession)
    }
    
    func testFetchActiveSession_WithEndedEarlySession_ReturnsNil() {
        // Given
        let session = sut.createSession(
            appID: "com.facebook.app",
            appName: "Facebook",
            duration: 300,
            creditsSpent: 5
        )
        sut.endSession(session)
        
        // When
        let fetchedSession = sut.fetchActiveSession()
        
        // Then
        XCTAssertNil(fetchedSession)
    }
    
    // MARK: - End Session Tests
    
    func testEndSession_MarksSessionAsEnded() {
        // Given
        let session = sut.createSession(
            appID: "com.reddit.app",
            appName: "Reddit",
            duration: 300,
            creditsSpent: 5
        )
        XCTAssertFalse(session.endedEarly)
        
        // When
        sut.endSession(session)
        
        // Then
        XCTAssertTrue(session.endedEarly)
    }
    
    // MARK: - Mark as Reflected Tests
    
    func testMarkAsReflected_SetsWasReflectedToTrue() {
        // Given
        let session = sut.createSession(
            appID: "com.linkedin.app",
            appName: "LinkedIn",
            duration: 300,
            creditsSpent: 5
        )
        XCTAssertFalse(session.wasReflected)
        
        // When
        sut.markAsReflected(session)
        
        // Then
        XCTAssertTrue(session.wasReflected)
    }
    
    func testMarkAsReflected_PersistsChange() {
        // Given
        let session = sut.createSession(
            appID: "com.pinterest.app",
            appName: "Pinterest",
            duration: 300,
            creditsSpent: 5
        )
        let sessionID = session.id!
        
        // When
        sut.markAsReflected(session)
        
        // Then - Re-fetch and verify
        let fetchRequest: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", sessionID as CVarArg)
        let fetchedSession = try? context.fetch(fetchRequest).first
        
        XCTAssertNotNil(fetchedSession)
        XCTAssertTrue(fetchedSession!.wasReflected)
    }
    
    // MARK: - Fetch Sessions for App Tests
    
    func testFetchSessionsForApp_ReturnsCorrectSessions() {
        // Given
        let appID1 = "com.instagram.app"
        let appID2 = "com.tiktok.app"
        
        _ = sut.createSession(appID: appID1, appName: "Instagram", duration: 300, creditsSpent: 5)
        _ = sut.createSession(appID: appID1, appName: "Instagram", duration: 600, creditsSpent: 10)
        _ = sut.createSession(appID: appID2, appName: "TikTok", duration: 300, creditsSpent: 5)
        
        // When
        let instagramSessions = sut.fetchSessions(for: appID1)
        let tiktokSessions = sut.fetchSessions(for: appID2)
        
        // Then
        XCTAssertEqual(instagramSessions.count, 2)
        XCTAssertEqual(tiktokSessions.count, 1)
        XCTAssertTrue(instagramSessions.allSatisfy { $0.appID == appID1 })
    }
    
    func testFetchSessionsForApp_SortedByMostRecent() {
        // Given
        let appID = "com.youtube.app"
        
        let session1 = sut.createSession(appID: appID, appName: "YouTube", duration: 300, creditsSpent: 5)
        session1.startedAt = Date().addingTimeInterval(-7200) // 2 hours ago
        
        let session2 = sut.createSession(appID: appID, appName: "YouTube", duration: 300, creditsSpent: 5)
        session2.startedAt = Date().addingTimeInterval(-3600) // 1 hour ago
        
        let session3 = sut.createSession(appID: appID, appName: "YouTube", duration: 300, creditsSpent: 5)
        session3.startedAt = Date()
        
        try? context.save()
        
        // When
        let sessions = sut.fetchSessions(for: appID)
        
        // Then
        XCTAssertEqual(sessions.count, 3)
        XCTAssertEqual(sessions[0].id, session3.id) // Most recent first
        XCTAssertEqual(sessions[1].id, session2.id)
        XCTAssertEqual(sessions[2].id, session1.id)
    }
    
    // MARK: - Fetch All Sessions Tests
    
    func testFetchAll_ReturnsAllSessions() {
        // Given
        _ = sut.createSession(appID: "app1", appName: "App1", duration: 300, creditsSpent: 5)
        _ = sut.createSession(appID: "app2", appName: "App2", duration: 600, creditsSpent: 10)
        _ = sut.createSession(appID: "app3", appName: "App3", duration: 120, creditsSpent: 2)
        
        // When
        let allSessions = sut.fetchAll()
        
        // Then
        XCTAssertEqual(allSessions.count, 3)
    }
    
    func testFetchAll_SortedByMostRecent() {
        // Given
        let session1 = sut.createSession(appID: "app1", appName: "First", duration: 300, creditsSpent: 5)
        session1.startedAt = Date().addingTimeInterval(-7200)
        
        let session2 = sut.createSession(appID: "app2", appName: "Second", duration: 300, creditsSpent: 5)
        session2.startedAt = Date().addingTimeInterval(-3600)
        
        let session3 = sut.createSession(appID: "app3", appName: "Third", duration: 300, creditsSpent: 5)
        session3.startedAt = Date()
        
        try? context.save()
        
        // When
        let allSessions = sut.fetchAll()
        
        // Then
        XCTAssertEqual(allSessions.count, 3)
        XCTAssertEqual(allSessions[0].appName, "Third") // Most recent first
        XCTAssertEqual(allSessions[1].appName, "Second")
        XCTAssertEqual(allSessions[2].appName, "First")
    }
    
    // MARK: - Delete Expired Sessions Tests
    
    func testDeleteExpiredSessions_RemovesOldSessions() {
        // Given
        let now = Date()
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: now)!
        
        let oldSession = sut.createSession(appID: "app1", appName: "Old", duration: 300, creditsSpent: 5)
        oldSession.expiresAt = twoDaysAgo
        
        let recentSession = sut.createSession(appID: "app2", appName: "Recent", duration: 300, creditsSpent: 5)
        recentSession.expiresAt = now.addingTimeInterval(3600) // 1 hour from now
        
        try? context.save()
        
        var allSessions = sut.fetchAll()
        XCTAssertEqual(allSessions.count, 2)
        
        // When
        let oneDayAgo = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        sut.deleteExpiredSessions(before: oneDayAgo)
        
        // Then
        allSessions = sut.fetchAll()
        XCTAssertEqual(allSessions.count, 1)
        XCTAssertEqual(allSessions.first?.appName, "Recent")
    }
    
    // MARK: - Edge Cases
    
    func testCreateSession_WithZeroDuration_Succeeds() {
        // When
        let session = sut.createSession(
            appID: "com.quick.app",
            appName: "QuickCheck",
            duration: 0,
            creditsSpent: 1
        )
        
        // Then
        XCTAssertNotNil(session)
        XCTAssertEqual(session.duration, 0)
    }
    
    func testFetchSessionsForApp_WithNoSessions_ReturnsEmptyArray() {
        // When
        let sessions = sut.fetchSessions(for: "com.nonexistent.app")
        
        // Then
        XCTAssertEqual(sessions.count, 0)
    }
    
    func testMultipleSessions_SameApp_DifferentTimes() {
        // Given
        let appID = "com.same.app"
        
        // When - Create sessions at different times
        let session1 = sut.createSession(appID: appID, appName: "Same App", duration: 300, creditsSpent: 5)
        Thread.sleep(forTimeInterval: 0.1) // Small delay to ensure different timestamps
        
        let session2 = sut.createSession(appID: appID, appName: "Same App", duration: 600, creditsSpent: 10)
        
        // Then
        let sessions = sut.fetchSessions(for: appID)
        XCTAssertEqual(sessions.count, 2)
        XCTAssertNotEqual(session1.startedAt, session2.startedAt)
    }
}
