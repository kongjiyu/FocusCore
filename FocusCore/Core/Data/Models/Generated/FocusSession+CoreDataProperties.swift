//
//  FocusSession+CoreDataProperties.swift
//  FocusCore
//
//  Created by 江积宇 on 26/10/2025.
//
//

public import Foundation
public import CoreData


public typealias FocusSessionCoreDataPropertiesSet = NSSet

extension FocusSession {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FocusSession> {
        return NSFetchRequest<FocusSession>(entityName: "FocusSession")
    }

    @NSManaged public var appID: String?
    @NSManaged public var appName: String?
    @NSManaged public var creditsSpent: Int16
    @NSManaged public var duration: Int32
    @NSManaged public var endedEarly: Bool
    @NSManaged public var expiresAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var startedAt: Date?
    @NSManaged public var wasReflected: Bool

}

extension FocusSession : Identifiable {

}
