//
//  AppBlockRule+CoreDataProperties.swift
//  FocusCore
//
//  Created by 江积宇 on 26/10/2025.
//
//

public import Foundation
public import CoreData


public typealias AppBlockRuleCoreDataPropertiesSet = NSSet

extension AppBlockRule {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<AppBlockRule> {
        return NSFetchRequest<AppBlockRule>(entityName: "AppBlockRule")
    }

    @NSManaged public var appID: String?
    @NSManaged public var appName: String?
    @NSManaged public var iconData: Data?
    @NSManaged public var id: UUID?
    @NSManaged public var isBlocked: Bool
    @NSManaged public var unlockCost15Min: Int16
    @NSManaged public var unlockCost30Min: Int16
    @NSManaged public var unlockCost5Min: Int16

}

extension AppBlockRule : Identifiable {

}
