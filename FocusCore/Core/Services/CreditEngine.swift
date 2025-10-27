//
//  CreditEngine.swift
//  FocusCore
//
//  Created on October 26, 2025
//

import Foundation
import CoreData

/// Service for managing credit calculations and transactions
final class CreditEngine: CreditEngineProtocol {
    
    // MARK: - Constants
    
    private enum Constants {
        static let dailyCreditCap = 100
        static let balanceKey = "creditBalance"
        static let dailyEarnedKey = "creditsEarnedToday"
        static let lastResetDateKey = "lastDailyResetDate"
        
        // Streak bonus multipliers
        static let streak5Bonus = 1.10  // +10%
        static let streak10Bonus = 1.20 // +20%
        static let streak30Bonus = 1.50 // +50%
    }
    
    // MARK: - Properties
    
    static let shared = CreditEngine()
    
    private let userDefaults: UserDefaults
    private let context: NSManagedObjectContext
    
    var currentBalance: Int {
        return fetchBalance()
    }
    
    var creditsEarnedToday: Int {
        checkAndResetDaily()
        return userDefaults.integer(forKey: Constants.dailyEarnedKey)
    }
    
    // MARK: - Initialization
    
    init(userDefaults: UserDefaults = .standard,
         context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.userDefaults = userDefaults
        self.context = context
        
        // Check if daily reset is needed on init
        checkAndResetDaily()
    }
    
    // MARK: - Balance Management
    
    func fetchBalance() -> Int {
        return userDefaults.integer(forKey: Constants.balanceKey)
    }
    
    private func updateBalance(_ newBalance: Int) {
        userDefaults.set(newBalance, forKey: Constants.balanceKey)
    }
    
    // MARK: - Credit Calculation
    
    func calculateCredits(baseValue: Int, streak: Int) -> Int {
        guard baseValue > 0 else { return 0 }
        
        let multiplier: Double
        
        switch streak {
        case 30...:
            multiplier = Constants.streak30Bonus
        case 10..<30:
            multiplier = Constants.streak10Bonus
        case 5..<10:
            multiplier = Constants.streak5Bonus
        default:
            multiplier = 1.0
        }
        
        let calculatedCredits = Int(Double(baseValue) * multiplier)
        return calculatedCredits
    }
    
    // MARK: - Credit Operations
    
    @discardableResult
    func awardCredits(amount: Int, habitID: UUID, habitName: String) -> (success: Bool, creditsAwarded: Int) {
        guard amount > 0 else {
            return (false, 0)
        }
        
        checkAndResetDaily()
        
        let currentDaily = creditsEarnedToday
        let remainingDailyCapacity = Constants.dailyCreditCap - currentDaily
        
        // Cap credits if exceeds daily limit
        let creditsToAward = min(amount, remainingDailyCapacity)
        
        guard creditsToAward > 0 else {
            // Daily cap reached
            return (false, 0)
        }
        
        // Update balance
        let newBalance = currentBalance + creditsToAward
        updateBalance(newBalance)
        
        // Update daily earned
        let newDailyEarned = currentDaily + creditsToAward
        userDefaults.set(newDailyEarned, forKey: Constants.dailyEarnedKey)
        
        // Log transaction
        logTransaction(
            amount: creditsToAward,
            type: "earned",
            relatedID: habitID.uuidString,
            relatedName: habitName,
            balanceAfter: newBalance
        )
        
        return (true, creditsToAward)
    }
    
    @discardableResult
    func spendCredits(amount: Int, appID: String, appName: String) -> Bool {
        guard amount > 0 else { return false }
        
        let balance = currentBalance
        guard balance >= amount else {
            // Insufficient balance
            return false
        }
        
        let newBalance = balance - amount
        updateBalance(newBalance)
        
        // Log transaction
        logTransaction(
            amount: -amount,
            type: "spent",
            relatedID: appID,
            relatedName: appName,
            balanceAfter: newBalance
        )
        
        return true
    }
    
    // MARK: - Transaction Logging
    
    private func logTransaction(amount: Int, type: String, relatedID: String, relatedName: String, balanceAfter: Int) {
        let transaction = CreditTransaction(context: context)
        transaction.id = UUID()
        transaction.amount = Int16(amount)
        transaction.type = type
        transaction.source = relatedName
        transaction.metadata = relatedID
        transaction.timestamp = Date()
        transaction.balanceAfter = Int32(balanceAfter)
        
        CoreDataStack.shared.saveContext()
    }
    
    func fetchRecentTransactions(limit: Int) -> [CreditTransaction] {
        let fetchRequest: NSFetchRequest<CreditTransaction> = CreditTransaction.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        fetchRequest.fetchLimit = limit
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            Logger.error("Failed to fetch transactions: \(error)", category: "CreditEngine")
            return []
        }
    }
    
    func fetchTransactions(from startDate: Date, to endDate: Date) -> [CreditTransaction] {
        let fetchRequest: NSFetchRequest<CreditTransaction> = CreditTransaction.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "timestamp >= %@ AND timestamp <= %@",
            startDate as NSDate,
            endDate as NSDate
        )
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            Logger.error("Failed to fetch transactions: \(error)", category: "CreditEngine")
            return []
        }
    }
    
    // MARK: - Daily Reset
    
    func resetDailyCredits() {
        userDefaults.set(0, forKey: Constants.dailyEarnedKey)
        userDefaults.set(Date(), forKey: Constants.lastResetDateKey)
    }
    
    private func checkAndResetDaily() {
        let calendar = Calendar.current
        let now = Date()
        
        if let lastReset = userDefaults.object(forKey: Constants.lastResetDateKey) as? Date {
            // Check if it's a new day
            if !calendar.isDate(lastReset, inSameDayAs: now) {
                resetDailyCredits()
            }
        } else {
            // First time - initialize reset date
            resetDailyCredits()
        }
    }
}
