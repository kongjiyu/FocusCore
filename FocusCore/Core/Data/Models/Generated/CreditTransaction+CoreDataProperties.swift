//
//  CreditTransaction+CoreDataProperties.swift
//  FocusCore
//
//  Created by 江积宇 on 26/10/2025.
//
//

public import Foundation
public import CoreData


public typealias CreditTransactionCoreDataPropertiesSet = NSSet

extension CreditTransaction {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<CreditTransaction> {
        return NSFetchRequest<CreditTransaction>(entityName: "CreditTransaction")
    }

    @NSManaged public var amount: Int16
    @NSManaged public var balanceAfter: Int32
    @NSManaged public var id: UUID?
    @NSManaged public var metadata: String?
    @NSManaged public var relatedHabitID: UUID?
    @NSManaged public var relatedSessionID: UUID?
    @NSManaged public var source: String?
    @NSManaged public var timestamp: Date?
    @NSManaged public var type: String?

}

extension CreditTransaction : Identifiable {

}
