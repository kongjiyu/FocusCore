//
//  MoodRepositoryProtocol.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import Foundation

/// Protocol defining mood entry data access operations
protocol MoodRepositoryProtocol {
    /// Fetches all mood entries
    /// - Returns: Array of all mood entries
    func fetchAll() -> [MoodEntry]
    
    /// Fetches mood entry for a specific date
    /// - Parameter date: The date to fetch
    /// - Returns: Mood entry if exists, nil otherwise
    func fetchEntry(for date: Date) -> MoodEntry?
    
    /// Fetches mood entries within a date range
    /// - Parameters:
    ///   - startDate: Start of range
    ///   - endDate: End of range
    /// - Returns: Array of mood entries in range
    func fetchEntries(from startDate: Date, to endDate: Date) -> [MoodEntry]
    
    /// Creates a new mood entry
    /// - Parameters:
    ///   - date: The date of the entry
    ///   - rating: Mood rating (1-5)
    ///   - screenTime: Estimated screen time in minutes
    ///   - energyLevel: Energy level (1-5)
    ///   - notes: Optional text notes
    /// - Returns: The created mood entry
    func createEntry(
        date: Date,
        rating: Int,
        screenTime: Int?,
        energyLevel: Int?,
        notes: String?
    ) -> MoodEntry
    
    /// Updates an existing mood entry
    /// - Parameter entry: The entry to update
    func update(_ entry: MoodEntry)
    
    /// Deletes a mood entry
    /// - Parameter entry: The entry to delete
    func delete(_ entry: MoodEntry)
    
    /// Calculates average mood for a date range
    /// - Parameters:
    ///   - startDate: Start of range
    ///   - endDate: End of range
    /// - Returns: Average mood rating, or nil if no entries
    func averageMood(from startDate: Date, to endDate: Date) -> Double?
}
