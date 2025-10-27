//
//  FocusSessionRepositoryProtocol.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import Foundation

/// Protocol defining focus session data access operations
protocol FocusSessionRepositoryProtocol {
    /// Fetches all focus sessions
    /// - Returns: Array of all session entities
    func fetchAll() -> [FocusSession]
    
    /// Fetches the currently active session (not expired)
    /// - Returns: The active session if one exists
    func fetchActiveSession() -> FocusSession?
    
    /// Fetches sessions for a specific app
    /// - Parameter appID: The app bundle identifier
    /// - Returns: Array of sessions for that app
    func fetchSessions(for appID: String) -> [FocusSession]
    
    /// Fetches sessions within a date range
    /// - Parameters:
    ///   - startDate: Start of date range
    ///   - endDate: End of date range
    /// - Returns: Array of sessions within the range
    func fetchSessions(from startDate: Date, to endDate: Date) -> [FocusSession]
    
    /// Creates a new focus session
    /// - Parameters:
    ///   - appID: App bundle identifier
    ///   - appName: Display name of the app
    ///   - duration: Session duration in seconds
    ///   - creditsSpent: Credits deducted
    /// - Returns: The created session entity
    func createSession(
        appID: String,
        appName: String,
        duration: TimeInterval,
        creditsSpent: Int
    ) -> FocusSession
    
    /// Ends a session early
    /// - Parameter session: The session to end
    func endSession(_ session: FocusSession)
    
    /// Marks a session as reflected (user chose "Reflect & Exit")
    /// - Parameter session: The session to update
    func markAsReflected(_ session: FocusSession)
    
    /// Deletes expired sessions older than specified date
    /// - Parameter date: Sessions before this date will be deleted
    func deleteExpiredSessions(before date: Date)
}
