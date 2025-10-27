//
//  ChartViews.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import SwiftUI
import Charts

// MARK: - Chart Data Models

struct ChartDataPoint: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
    let date: Date?
    
    init(label: String, value: Double, date: Date? = nil) {
        self.label = label
        self.value = value
        self.date = date
    }
}

// MARK: - Line Chart

struct LineChartView: View {
    let data: [ChartDataPoint]
    let title: String
    let color: Color
    let showYAxis: Bool
    
    init(data: [ChartDataPoint], title: String, color: Color = .blue, showYAxis: Bool = true) {
        self.data = data
        self.title = title
        self.color = color
        self.showYAxis = showYAxis
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            if data.isEmpty {
                emptyChartView
            } else {
                Chart(data) { point in
                    LineMark(
                        x: .value("Date", point.label),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(color.gradient)
                    .interpolationMethod(.catmullRom)
                    
                    AreaMark(
                        x: .value("Date", point.label),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(color.opacity(0.2).gradient)
                    .interpolationMethod(.catmullRom)
                }
                .chartYAxis(showYAxis ? .automatic : .hidden)
                .frame(height: 200)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var emptyChartView: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.5))
            Text("No data available")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Bar Chart

struct BarChartView: View {
    let data: [ChartDataPoint]
    let title: String
    let color: Color
    let horizontal: Bool
    
    init(data: [ChartDataPoint], title: String, color: Color = .blue, horizontal: Bool = false) {
        self.data = data
        self.title = title
        self.color = color
        self.horizontal = horizontal
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            if data.isEmpty {
                emptyChartView
            } else {
                Chart(data) { point in
                    if horizontal {
                        BarMark(
                            x: .value("Value", point.value),
                            y: .value("Category", point.label)
                        )
                        .foregroundStyle(color.gradient)
                        .cornerRadius(4)
                    } else {
                        BarMark(
                            x: .value("Category", point.label),
                            y: .value("Value", point.value)
                        )
                        .foregroundStyle(color.gradient)
                        .cornerRadius(4)
                    }
                }
                .frame(height: 200)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var emptyChartView: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.5))
            Text("No data available")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Pie Chart (using SectorMark)

struct PieChartView: View {
    let data: [ChartDataPoint]
    let title: String
    let colors: [Color]
    
    init(data: [ChartDataPoint], title: String, colors: [Color] = [.blue, .green, .orange, .purple, .pink]) {
        self.data = data
        self.title = title
        self.colors = colors
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            if data.isEmpty {
                emptyChartView
            } else {
                HStack(spacing: 20) {
                    // Pie chart
                    Chart(data) { point in
                        SectorMark(
                            angle: .value("Value", point.value),
                            innerRadius: .ratio(0.5),
                            angularInset: 2
                        )
                        .foregroundStyle(by: .value("Category", point.label))
                    }
                    .frame(width: 150, height: 150)
                    
                    // Legend
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(data.enumerated()), id: \.offset) { index, point in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(colors[index % colors.count])
                                    .frame(width: 12, height: 12)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(point.label)
                                        .font(.caption)
                                        .foregroundColor(.primary)
                                    Text("\(Int(point.value))")
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    private var emptyChartView: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.pie")
                .font(.system(size: 40))
                .foregroundColor(.gray.opacity(0.5))
            Text("No data available")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(height: 200)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Statistic Card

struct StatisticCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let trend: Trend?
    
    enum Trend {
        case up(String)
        case down(String)
        case neutral
        
        var color: Color {
            switch self {
            case .up: return .green
            case .down: return .red
            case .neutral: return .gray
            }
        }
        
        var icon: String {
            switch self {
            case .up: return "arrow.up.right"
            case .down: return "arrow.down.right"
            case .neutral: return "minus"
            }
        }
        
        var text: String? {
            switch self {
            case .up(let value), .down(let value): return value
            case .neutral: return nil
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(color)
                
                Spacer()
                
                if let trend = trend {
                    HStack(spacing: 4) {
                        Image(systemName: trend.icon)
                            .font(.caption)
                        if let text = trend.text {
                            Text(text)
                                .font(.caption)
                        }
                    }
                    .foregroundColor(trend.color)
                }
            }
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Previews

#Preview("Line Chart") {
    LineChartView(
        data: [
            ChartDataPoint(label: "Mon", value: 25),
            ChartDataPoint(label: "Tue", value: 40),
            ChartDataPoint(label: "Wed", value: 30),
            ChartDataPoint(label: "Thu", value: 50),
            ChartDataPoint(label: "Fri", value: 45),
            ChartDataPoint(label: "Sat", value: 60),
            ChartDataPoint(label: "Sun", value: 55)
        ],
        title: "Credits Earned This Week",
        color: .orange
    )
    .padding()
}

#Preview("Bar Chart") {
    BarChartView(
        data: [
            ChartDataPoint(label: "Exercise", value: 120),
            ChartDataPoint(label: "Reading", value: 95),
            ChartDataPoint(label: "Meditation", value: 80),
            ChartDataPoint(label: "Coding", value: 150)
        ],
        title: "Habit Completions",
        color: .green
    )
    .padding()
}

#Preview("Pie Chart") {
    PieChartView(
        data: [
            ChartDataPoint(label: "Social Media", value: 120),
            ChartDataPoint(label: "Gaming", value: 80),
            ChartDataPoint(label: "Streaming", value: 60),
            ChartDataPoint(label: "Shopping", value: 40)
        ],
        title: "Screen Time Breakdown"
    )
    .padding()
}

#Preview("Statistic Card") {
    StatisticCard(
        title: "Total Credits",
        value: "1,245",
        icon: "star.fill",
        color: .orange,
        trend: .up("+15%")
    )
    .padding()
}
