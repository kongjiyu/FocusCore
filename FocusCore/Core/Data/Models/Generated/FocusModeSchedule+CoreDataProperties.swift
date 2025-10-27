//
//  FocusModeSchedule+CoreDataProperties.swift
//  FocusCore
//
//  Created by 江积宇 on 26/10/2025.
//
//

public import Foundation
public import CoreData


public typealias FocusModeScheduleCoreDataPropertiesSet = NSSet

extension FocusModeSchedule {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FocusModeSchedule> {
        return NSFetchRequest<FocusModeSchedule>(entityName: "FocusModeSchedule")
    }

    @NSManaged public var autoDismissInterventions: Bool
    @NSManaged public var daysOfWeek: String?
    @NSManaged public var endTime: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var isActive: Bool
    @NSManaged public var name: String?
    @NSManaged public var startTime: Date?

}

extension FocusModeSchedule : Identifiable {

}
