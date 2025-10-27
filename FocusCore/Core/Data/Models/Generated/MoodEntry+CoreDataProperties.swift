//
//  MoodEntry+CoreDataProperties.swift
//  FocusCore
//
//  Created by 江积宇 on 26/10/2025.
//
//

public import Foundation
public import CoreData


public typealias MoodEntryCoreDataPropertiesSet = NSSet

extension MoodEntry {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<MoodEntry> {
        return NSFetchRequest<MoodEntry>(entityName: "MoodEntry")
    }

    @NSManaged public var aiGeneratedInsight: String?
    @NSManaged public var date: Date?
    @NSManaged public var energyLevel: Int16
    @NSManaged public var id: UUID?
    @NSManaged public var moodRating: Int16
    @NSManaged public var notes: String?
    @NSManaged public var screenTimeMinutes: Int32
    @NSManaged public var tags: String?

}

extension MoodEntry : Identifiable {

}
