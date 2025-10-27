//
//  HomeView.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Greeting Header
                    greetingSection
                    
                    // Credit Balance Card
                    creditBalanceCard
                    
                    // Today's Progress
                    todayProgressCard
                    
                    // Quick Actions
                    quickActionsSection
                    
                    // Stats Overview
                    statsOverviewSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("FocusCore")
            .refreshable {
                viewModel.loadDashboard()
            }
        }
    }
    
    // MARK: - Greeting Section
    
    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.getGreeting())
                .font(.title)
                .fontWeight(.bold)
            
            Text(viewModel.getMotivationalMessage())
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Credit Balance Card
    
    private var creditBalanceCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "star.fill")
                    .font(.title2)
                    .foregroundColor(.yellow)
                
                VStack(alignment: .leading) {
                    Text("Credit Balance")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("\(viewModel.currentBalance)")
                        .font(.system(size: 36, weight: .bold))
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Today")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("+\(viewModel.creditsEarnedToday)")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Today's Progress Card
    
    private var todayProgressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Habits")
                .font(.headline)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(viewModel.completedToday)/\(viewModel.todayHabits.count)")
                        .font(.system(size: 32, weight: .bold))
                    
                    Text("Completed")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                CircularProgressView(
                    progress: viewModel.getCompletionPercentage(),
                    lineWidth: 8,
                    color: .blue
                )
                .frame(width: 80, height: 80)
            }
            
            ProgressView(value: viewModel.getCompletionPercentage())
                .tint(.blue)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Quick Actions
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
            
            HStack(spacing: 12) {
                QuickActionButton(
                    title: "Start Focus",
                    icon: "timer",
                    color: .purple,
                    isActive: viewModel.isFocusModeActive
                ) {
                    // Navigate to Focus view
                }
                
                QuickActionButton(
                    title: "Add Habit",
                    icon: "plus.circle.fill",
                    color: .green,
                    isActive: false
                ) {
                    // Navigate to Add Habit
                }
            }
        }
    }
    
    // MARK: - Stats Overview
    
    private var statsOverviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Overview")
                .font(.headline)
            
            HStack(spacing: 12) {
                StatCard(
                    title: "Screen Time",
                    value: viewModel.formatScreenTime(),
                    icon: "clock.fill",
                    color: .orange
                )
                
                StatCard(
                    title: "Longest Streak",
                    value: "\(viewModel.longestStreak) days",
                    icon: "flame.fill",
                    color: .red
                )
            }
        }
    }
}

// MARK: - Supporting Views

struct CircularProgressView: View {
    let progress: Double
    let lineWidth: CGFloat
    let color: Color
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut, value: progress)
            
            Text("\(Int(progress * 100))%")
                .font(.system(size: 16, weight: .bold))
        }
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isActive ? .white : color)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(isActive ? .white : .primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(isActive ? color : Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    HomeView()
}
