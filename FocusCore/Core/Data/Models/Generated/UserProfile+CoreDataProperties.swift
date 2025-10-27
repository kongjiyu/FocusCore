//
//  UserProfile+CoreDataProperties.swift
//  FocusCore
//
//  Created by 江积宇 on 26/10/2025.
//
//

public import Foundation
public import CoreData


public typealias UserProfileCoreDataPropertiesSet = NSSet

extension UserProfile {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserProfile> {
        return NSFetchRequest<UserProfile>(entityName: "UserProfile")
    }

    @NSManaged public var createdAt: Date?
    @NSManaged public var currentTheme: String?
    @NSManaged public var id: UUID?
    @NSManaged public var longestStreak: Int16
    @NSManaged public var name: String?
    @NSManaged public var notificationsEnabled: Bool
    @NSManaged public var totalCreditsEarned: Int64
    @NSManaged public var totalCreditsSpent: Int64

}

extension UserProfile : Identifiable {

}
