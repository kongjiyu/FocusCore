//
//  HabitLog+CoreDataProperties.swift
//  FocusCore
//
//  Created by 江积宇 on 26/10/2025.
//
//

public import Foundation
public import CoreData


public typealias HabitLogCoreDataPropertiesSet = NSSet

extension HabitLog {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<HabitLog> {
        return NSFetchRequest<HabitLog>(entityName: "HabitLog")
    }

    @NSManaged public var completedAt: Date?
    @NSManaged public var creditsEarned: Int16
    @NSManaged public var id: UUID?
    @NSManaged public var photoProof: Data?
    @NSManaged public var streakAtCompletion: Int16
    @NSManaged public var habit: Habit?

}

extension HabitLog : Identifiable {

}
