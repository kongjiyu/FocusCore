//
//  DataExportView.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import SwiftUI

/// View for exporting user data
struct DataExportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var exportFormat: ExportFormat = .csv
    @State private var dataTypes: Set<DataType> = [.habits, .logs, .sessions, .transactions]
    @State private var isExporting = false
    @State private var exportedDataURL: URL?
    @State private var showingShareSheet = false
    @State private var errorMessage: String?
    
    enum ExportFormat: String, CaseIterable {
        case csv = "CSV"
        case json = "JSON"
    }
    
    enum DataType: String, CaseIterable, Identifiable {
        case habits = "Habits"
        case logs = "Habit Logs"
        case sessions = "Focus Sessions"
        case transactions = "Credit Transactions"
        
        var id: String { rawValue }
        var icon: String {
            switch self {
            case .habits: return "checkmark.circle"
            case .logs: return "list.bullet"
            case .sessions: return "timer"
            case .transactions: return "star"
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Export Format") {
                    Picker("Format", selection: $exportFormat) {
                        ForEach(ExportFormat.allCases, id: \.self) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Data to Export") {
                    ForEach(DataType.allCases) { dataType in
                        Toggle(isOn: Binding(
                            get: { dataTypes.contains(dataType) },
                            set: { isSelected in
                                if isSelected {
                                    dataTypes.insert(dataType)
                                } else {
                                    dataTypes.remove(dataType)
                                }
                            }
                        )) {
                            Label(dataType.rawValue, systemImage: dataType.icon)
                        }
                    }
                }
                
                Section {
                    Button(action: exportData) {
                        if isExporting {
                            HStack {
                                Spacer()
                                ProgressView()
                                    .progressViewStyle(.circular)
                                Text("Exporting...")
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Label("Export Data", systemImage: "square.and.arrow.up")
                                Spacer()
                            }
                        }
                    }
                    .disabled(dataTypes.isEmpty || isExporting)
                }
                
                if let errorMessage = errorMessage {
                    Section {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if let url = exportedDataURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }
    
    private func exportData() {
        isExporting = true
        errorMessage = nil
        
        Task {
            do {
                let exporter = DataExporter()
                let url = try await exporter.export(
                    dataTypes: dataTypes,
                    format: exportFormat
                )
                
                await MainActor.run {
                    exportedDataURL = url
                    isExporting = false
                    showingShareSheet = true
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Export failed: \(error.localizedDescription)"
                    isExporting = false
                }
            }
        }
    }
}

// MARK: - Data Exporter

@MainActor
class DataExporter {
    
    private let habitRepository = HabitRepository()
    private let sessionRepository = FocusSessionRepository()
    private let creditEngine = CreditEngine.shared
    
    func export(dataTypes: Set<DataExportView.DataType>, format: DataExportView.ExportFormat) async throws -> URL {
        var exportData: [String: [[String: Any]]] = [:]
        
        // Collect data based on selected types
        if dataTypes.contains(.habits) {
            exportData["habits"] = try exportHabits()
        }
        
        if dataTypes.contains(.logs) {
            exportData["habitLogs"] = try exportHabitLogs()
        }
        
        if dataTypes.contains(.sessions) {
            exportData["focusSessions"] = try exportFocusSessions()
        }
        
        if dataTypes.contains(.transactions) {
            exportData["creditTransactions"] = try exportCreditTransactions()
        }
        
        // Generate file
        let fileName = "FocusCore_Export_\(Date().timeIntervalSince1970)"
        let fileURL: URL
        
        switch format {
        case .csv:
            fileURL = try generateCSV(data: exportData, fileName: fileName)
        case .json:
            fileURL = try generateJSON(data: exportData, fileName: fileName)
        }
        
        return fileURL
    }
    
    private func exportHabits() throws -> [[String: Any]] {
        let habits = habitRepository.fetchAll()
        return habits.map { habit in
            [
                "id": habit.id?.uuidString ?? "",
                "name": habit.name ?? "",
                "frequency": habit.frequency ?? "",
                "creditValue": habit.creditValue,
                "requiresPhotoProof": habit.requiresPhotoProof,
                "currentStreak": habit.currentStreak,
                "totalCompletions": habit.totalCompletions,
                "createdAt": habit.createdAt?.ISO8601Format() ?? ""
            ]
        }
    }
    
    private func exportHabitLogs() throws -> [[String: Any]] {
        let habits = habitRepository.fetchAll()
        var logs: [[String: Any]] = []
        
        for habit in habits {
            let habitLogs = habitRepository.fetchLogs(for: habit, limit: 1000)
            logs.append(contentsOf: habitLogs.map { log in
                [
                    "id": log.id?.uuidString ?? "",
                    "habitName": habit.name ?? "",
                    "completedAt": log.completedAt?.ISO8601Format() ?? "",
                    "creditsEarned": log.creditsEarned,
                    "streakAtCompletion": log.streakAtCompletion,
                    "hasPhoto": log.photoProof != nil
                ]
            })
        }
        
        return logs
    }
    
    private func exportFocusSessions() throws -> [[String: Any]] {
        let calendar = Calendar.current
        let endDate = Date()
        let startDate = calendar.date(byAdding: .year, value: -1, to: endDate)!
        
        let sessions = sessionRepository.fetchSessions(from: startDate, to: endDate)
        return sessions.map { session in
            let sessionData: [String: Any] = [
                "id": session.id?.uuidString ?? "",
                "appID": session.appID ?? "",
                "appName": session.appName ?? "",
                "startedAt": session.startedAt?.ISO8601Format() ?? "",
                "expiresAt": session.expiresAt?.ISO8601Format() ?? "",
                "duration": session.duration,
                "creditsSpent": session.creditsSpent,
                "endedEarly": session.endedEarly,
                "wasReflected": session.wasReflected
            ]
            return sessionData
        }
    }
    
    private func exportCreditTransactions() throws -> [[String: Any]] {
        let transactions = creditEngine.fetchRecentTransactions(limit: 1000)
        return transactions.map { transaction in
            [
                "id": transaction.id?.uuidString ?? "",
                "type": transaction.type ?? "",
                "amount": transaction.amount,
                "source": transaction.source ?? "",
                "timestamp": transaction.timestamp?.ISO8601Format() ?? ""
            ]
        }
    }
    
    private func generateCSV(data: [String: [[String: Any]]], fileName: String) throws -> URL {
        var csvContent = ""
        
        for (category, records) in data {
            csvContent += "\(category.uppercased())\n"
            
            if let firstRecord = records.first {
                // Header
                let headers = firstRecord.keys.sorted().joined(separator: ",")
                csvContent += headers + "\n"
                
                // Rows
                for record in records {
                    let values = firstRecord.keys.sorted().map { key in
                        "\(record[key] ?? "")"
                    }.joined(separator: ",")
                    csvContent += values + "\n"
                }
            }
            
            csvContent += "\n"
        }
        
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(fileName).csv")
        try csvContent.write(to: fileURL, atomically: true, encoding: .utf8)
        
        return fileURL
    }
    
    private func generateJSON(data: [String: [[String: Any]]], fileName: String) throws -> URL {
        let jsonData = try JSONSerialization.data(withJSONObject: data, options: .prettyPrinted)
        
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(fileName).json")
        try jsonData.write(to: fileURL)
        
        return fileURL
    }
}

#Preview {
    DataExportView()
}
