//
//  AnalyticsView.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import SwiftUI

struct AnalyticsView: View {
    @StateObject private var viewModel = AnalyticsViewModel()
    @State private var showingExport = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Statistics Summary Cards
                    statisticsGrid
                    
                    // Time Range Picker
                    timeRangePicker
                    
                    // Credit Trend Chart
                    LineChartView(
                        data: viewModel.getCreditTrendData(),
                        title: "Credits Earned",
                        color: .orange
                    )
                    
                    // Screen Time Chart
                    LineChartView(
                        data: viewModel.getWeeklyScreenTimeData(),
                        title: "Screen Time (minutes)",
                        color: .blue
                    )
                    
                    // Habit Completion Bar Chart
                    BarChartView(
                        data: viewModel.getHabitCompletionData(),
                        title: "Habit Completions",
                        color: .green
                    )
                    
                    // Screen Time Breakdown Pie Chart
                    if !viewModel.mostUsedApps.isEmpty {
                        PieChartView(
                            data: viewModel.getScreenTimeBreakdownData(),
                            title: "Screen Time Breakdown"
                        )
                    }
                    
                    // Recent Transactions
                    recentTransactionsCard
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Analytics")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingExport = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .refreshable {
                viewModel.loadAnalytics()
            }
            .onAppear {
                viewModel.loadAnalytics()
            }
            .sheet(isPresented: $showingExport) {
                DataExportView()
            }
        }
    }
    
    // MARK: - Statistics Grid
    
    private var statisticsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            StatisticCard(
                title: "Total Credits",
                value: "\(viewModel.totalCredits)",
                icon: "star.fill",
                color: .orange,
                trend: nil
            )
            
            StatisticCard(
                title: "Today's Screen Time",
                value: viewModel.formatScreenTime(viewModel.todayScreenTime),
                icon: "clock.fill",
                color: .blue,
                trend: nil
            )
            
            StatisticCard(
                title: "Completion Rate",
                value: viewModel.getCompletionPercentage(),
                icon: "checkmark.circle.fill",
                color: .green,
                trend: nil
            )
            
            StatisticCard(
                title: "Active Habits",
                value: "\(viewModel.getActiveHabitsCount())",
                icon: "flame.fill",
                color: .red,
                trend: nil
            )
        }
    }
    
    // MARK: - Time Range Picker
    
    private var timeRangePicker: some View {
        Picker("Time Range", selection: $viewModel.selectedTimeRange) {
            ForEach(AnalyticsViewModel.TimeRange.allCases, id: \.self) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(.segmented)
        .onChange(of: viewModel.selectedTimeRange) { _, newValue in
            viewModel.selectTimeRange(newValue)
        }
    }
    
    // MARK: - Credit Stats Card
    
    private var creditStatsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                
                Text("Credit Balance")
                    .font(.headline)
            }
            
            Text("\(viewModel.totalCredits)")
                .font(.system(size: 48, weight: .bold))
                .foregroundColor(.blue)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Screen Time Stats Card
    
    private var screenTimeStatsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "clock.fill")
                    .foregroundColor(.orange)
                
                Text("Screen Time")
                    .font(.headline)
            }
            
            HStack(spacing: 32) {
                VStack(alignment: .leading) {
                    Text("Today")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(viewModel.formatScreenTime(viewModel.todayScreenTime))
                        .font(.title2)
                        .fontWeight(.bold)
                }
                
                VStack(alignment: .leading) {
                    Text("This Week")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(viewModel.formatScreenTime(viewModel.weekScreenTime))
                        .font(.title2)
                        .fontWeight(.bold)
                }
            }
            
            // Simple bar chart
            ScreenTimeChartView(data: viewModel.getScreenTimeData())
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Most Used Apps Card
    
    private var mostUsedAppsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "app.fill")
                    .foregroundColor(.purple)
                
                Text("Most Used Apps")
                    .font(.headline)
            }
            
            if viewModel.mostUsedApps.isEmpty {
                Text("No data available")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                ForEach(viewModel.mostUsedApps, id: \.appID) { app in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(app.appName)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            
                            Text("\(app.sessionCount) sessions")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Text(viewModel.formatScreenTime(app.totalMinutes))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Habit Completion Card
    
    private var habitCompletionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                
                Text("Habit Completion")
                    .font(.headline)
            }
            
            HStack {
                Text(viewModel.getCompletionPercentage())
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.green)
                
                Spacer()
                
                CircularProgressView(
                    progress: viewModel.habitCompletionRate,
                    lineWidth: 10,
                    color: .green
                )
                .frame(width: 80, height: 80)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Recent Transactions Card
    
    private var recentTransactionsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "list.bullet.rectangle")
                    .foregroundColor(.blue)
                
                Text("Recent Transactions")
                    .font(.headline)
            }
            
            if viewModel.recentTransactions.isEmpty {
                Text("No transactions yet")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                ForEach(viewModel.recentTransactions.prefix(5), id: \.id) { transaction in
                    TransactionRow(transaction: transaction)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Supporting Views

struct ScreenTimeChartView: View {
    let data: [(String, Int)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            let maxValue = data.map { $0.1 }.max() ?? 1
            
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(data.indices, id: \.self) { index in
                    VStack(spacing: 4) {
                        Spacer(minLength: 0)
                        
                        Rectangle()
                            .fill(Color.orange)
                            .frame(width: 20, height: CGFloat(data[index].1) / CGFloat(maxValue) * 100)
                            .cornerRadius(4)
                        
                        Text(data[index].0)
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .frame(height: 120)
        }
    }
}

struct TransactionRow: View {
    let transaction: CreditTransaction
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.type ?? "Unknown")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if let source = transaction.source {
                    Text(source)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(transaction.amount > 0 ? "+" : "")\(transaction.amount)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(transaction.amount > 0 ? .green : .red)
                
                if let timestamp = transaction.timestamp {
                    Text(timestamp, style: .time)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    AnalyticsView()
}
