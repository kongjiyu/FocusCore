//
//  Habit+CoreDataProperties.swift
//  FocusCore
//
//  Created by 江积宇 on 26/10/2025.
//
//

public import Foundation
public import CoreData


public typealias HabitCoreDataPropertiesSet = NSSet

extension Habit {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Habit> {
        return NSFetchRequest<Habit>(entityName: "Habit")
    }

    @NSManaged public var colorHex: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var creditValue: Int16
    @NSManaged public var currentStreak: Int16
    @NSManaged public var frequency: String?
    @NSManaged public var habitDescription: String?
    @NSManaged public var iconName: String?
    @NSManaged public var id: UUID?
    @NSManaged public var isActive: Bool
    @NSManaged public var lastCompletedAt: Date?
    @NSManaged public var longestStreak: Int16
    @NSManaged public var name: String?
    @NSManaged public var requiresPhotoProof: Bool
    @NSManaged public var totalCompletions: Int32
    @NSManaged public var logs: NSSet?

}

// MARK: Generated accessors for logs
extension Habit {

    @objc(addLogsObject:)
    @NSManaged public func addToLogs(_ value: HabitLog)

    @objc(removeLogsObject:)
    @NSManaged public func removeFromLogs(_ value: HabitLog)

    @objc(addLogs:)
    @NSManaged public func addToLogs(_ values: NSSet)

    @objc(removeLogs:)
    @NSManaged public func removeFromLogs(_ values: NSSet)

}

extension Habit : Identifiable {

}
