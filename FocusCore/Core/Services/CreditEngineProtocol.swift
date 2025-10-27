//
//  CreditEngineProtocol.swift
//  FocusCore
//
//  Created on October 26, 2025
//

import Foundation

/// Protocol for the credit calculation and management system
protocol CreditEngineProtocol {
    // MARK: - Balance Management
    
    /// Current credit balance
    var currentBalance: Int { get }
    
    /// Credits earned today
    var creditsEarnedToday: Int { get }
    
    /// Fetch current credit balance
    func fetchBalance() -> Int
    
    // MARK: - Credit Operations
    
    /// Calculate credits for completing a habit
    /// - Parameters:
    ///   - baseValue: Base credit value of the habit
    ///   - streak: Current streak count
    /// - Returns: Total credits to award (base + streak bonus)
    func calculateCredits(baseValue: Int, streak: Int) -> Int
    
    /// Award credits for habit completion
    /// - Parameters:
    ///   - amount: Credits to award
    ///   - habitID: ID of the habit being completed
    ///   - habitName: Name of the habit
    /// - Returns: Success status and actual credits awarded (may be capped)
    @discardableResult
    func awardCredits(amount: Int, habitID: UUID, habitName: String) -> (success: Bool, creditsAwarded: Int)
    
    /// Spend credits for app usage
    /// - Parameters:
    ///   - amount: Credits to spend
    ///   - appID: App bundle identifier
    ///   - appName: Display name of the app
    /// - Returns: Success status
    @discardableResult
    func spendCredits(amount: Int, appID: String, appName: String) -> Bool
    
    // MARK: - Transaction History
    
    /// Fetch recent transactions
    /// - Parameter limit: Maximum number of transactions to return
    /// - Returns: Array of credit transactions
    func fetchRecentTransactions(limit: Int) -> [CreditTransaction]
    
    /// Fetch transactions for a specific date range
    /// - Parameters:
    ///   - startDate: Start of date range
    ///   - endDate: End of date range
    /// - Returns: Array of credit transactions in range
    func fetchTransactions(from startDate: Date, to endDate: Date) -> [CreditTransaction]
    
    // MARK: - Daily Reset
    
    /// Reset daily credit counter (called at midnight)
    func resetDailyCredits()
}
