//
//  FocusSessionRepository.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import Foundation
import CoreData

/// Repository for managing FocusSession entities
final class FocusSessionRepository: FocusSessionRepositoryProtocol {
    
    // MARK: - Properties
    
    private let context: NSManagedObjectContext
    
    // MARK: - Initialization
    
    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }
    
    // MARK: - Fetch Operations
    
    func fetchAll() -> [FocusSession] {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FocusSession.startedAt, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            Logger.error("Failed to fetch all sessions: \(error)", category: "Data")
            return []
        }
    }
    
    func fetchActiveSession() -> FocusSession? {
        let now = Date()
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.predicate = NSPredicate(format: "expiresAt > %@ AND endedEarly == %@", now as NSDate, NSNumber(value: false))
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FocusSession.expiresAt, ascending: true)]
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            Logger.error("Failed to fetch active session: \(error)", category: "Data")
            return nil
        }
    }
    
    func fetchSessions(for appID: String) -> [FocusSession] {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.predicate = NSPredicate(format: "appID == %@", appID)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FocusSession.startedAt, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            Logger.error("Failed to fetch sessions for app: \(error)", category: "Data")
            return []
        }
    }
    
    func fetchSessions(from startDate: Date, to endDate: Date) -> [FocusSession] {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.predicate = NSPredicate(
            format: "startedAt >= %@ AND startedAt <= %@",
            startDate as NSDate,
            endDate as NSDate
        )
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FocusSession.startedAt, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            Logger.error("Failed to fetch sessions for date range: \(error)", category: "Data")
            return []
        }
    }
    
    // MARK: - Create/Update
    
    func createSession(
        appID: String,
        appName: String,
        duration: TimeInterval,
        creditsSpent: Int
    ) -> FocusSession {
        let session = FocusSession(context: context)
        session.id = UUID()
        session.appID = appID
        session.appName = appName
        session.startedAt = Date()
        session.expiresAt = Date().addingTimeInterval(duration)
        session.duration = Int32(duration)
        session.creditsSpent = Int16(creditsSpent)
        session.wasReflected = false
        session.endedEarly = false
        
        saveContext()
        Logger.info("Created session for \(appName), duration: \(duration)s", category: "Data")
        
        return session
    }
    
    func endSession(_ session: FocusSession) {
        session.endedEarly = true
        saveContext()
        Logger.info("Ended session early for \(session.appName ?? "unknown")", category: "Data")
    }
    
    func markAsReflected(_ session: FocusSession) {
        session.wasReflected = true
        saveContext()
        Logger.info("Marked session as reflected for \(session.appName ?? "unknown")", category: "Data")
    }
    
    // MARK: - Delete
    
    func deleteExpiredSessions(before date: Date) {
        let request: NSFetchRequest<FocusSession> = FocusSession.fetchRequest()
        request.predicate = NSPredicate(format: "expiresAt < %@", date as NSDate)
        
        do {
            let sessions = try context.fetch(request)
            sessions.forEach { context.delete($0) }
            saveContext()
            Logger.info("Deleted \(sessions.count) expired sessions", category: "Data")
        } catch {
            Logger.error("Failed to delete expired sessions: \(error)", category: "Data")
        }
    }
    
    // MARK: - Private Helpers
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            Logger.error("Failed to save context in FocusSessionRepository: \(error)", category: "Data")
        }
    }
}
