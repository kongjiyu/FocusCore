//
//  SettingsView.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import SwiftUI

struct SettingsView: View {
    // MARK: - Properties
    
    @StateObject private var viewModel = SettingsViewModel()
    
    // MARK: - Body
    
    var body: some View {
        Form {
            // Notifications Section
            notificationsSection
            
            // Focus Settings Section
            focusSettingsSection
            
            // Data Management Section
            dataManagementSection
            
            // About Section
            aboutSection
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $viewModel.showOnboarding) {
            OnboardingView(isPresented: $viewModel.showOnboarding)
        }
        .confirmationDialog(
            "Delete All Data",
            isPresented: $viewModel.showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete All Data", role: .destructive) {
                viewModel.deleteAllData()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete all habits, logs, focus sessions, and credits. This action cannot be undone.")
        }
        .onAppear {
            viewModel.loadSettings()
        }
    }
    
    // MARK: - Notifications Section
    
    private var notificationsSection: some View {
        Section {
            if viewModel.notificationsEnabled {
                Toggle("Habit Reminders", isOn: $viewModel.habitRemindersEnabled)
                    .onChange(of: viewModel.habitRemindersEnabled) { _, _ in
                        viewModel.saveSettings()
                    }
                
                Toggle("Focus End Notifications", isOn: $viewModel.focusEndNotificationsEnabled)
                    .onChange(of: viewModel.focusEndNotificationsEnabled) { _, _ in
                        viewModel.saveSettings()
                    }
                
                Toggle("Achievement Notifications", isOn: $viewModel.achievementNotificationsEnabled)
                    .onChange(of: viewModel.achievementNotificationsEnabled) { _, _ in
                        viewModel.saveSettings()
                    }
            } else {
                Button {
                    Task {
                        await viewModel.requestNotificationPermission()
                    }
                } label: {
                    HStack {
                        Image(systemName: "bell.badge.fill")
                            .foregroundStyle(.orange)
                        Text("Enable Notifications")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Text("Get reminders for habits and notifications when focus sessions end.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Notifications")
        }
    }
    
    // MARK: - Focus Settings Section
    
    private var focusSettingsSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Default Focus Duration")
                    Spacer()
                    Text("\(Int(viewModel.defaultFocusDuration / 60)) min")
                        .foregroundStyle(.secondary)
                }
                
                Slider(
                    value: $viewModel.defaultFocusDuration,
                    in: 5*60...90*60,
                    step: 5*60
                )
                .onChange(of: viewModel.defaultFocusDuration) { _, _ in
                    viewModel.saveSettings()
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Break Duration")
                    Spacer()
                    Text("\(Int(viewModel.breakDuration / 60)) min")
                        .foregroundStyle(.secondary)
                }
                
                Slider(
                    value: $viewModel.breakDuration,
                    in: 1*60...30*60,
                    step: 1*60
                )
                .onChange(of: viewModel.breakDuration) { _, _ in
                    viewModel.saveSettings()
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Extend Duration")
                    Spacer()
                    Text("\(Int(viewModel.extendDuration / 60)) min")
                        .foregroundStyle(.secondary)
                }
                
                Slider(
                    value: $viewModel.extendDuration,
                    in: 5*60...60*60,
                    step: 5*60
                )
                .onChange(of: viewModel.extendDuration) { _, _ in
                    viewModel.saveSettings()
                }
            }
        } header: {
            Text("Focus Settings")
        } footer: {
            Text("Customize your default focus session duration, break time, and extension length.")
        }
    }
    
    // MARK: - Data Management Section
    
    private var dataManagementSection: some View {
        Section {
            Button {
                viewModel.exportData()
            } label: {
                Label("Export Data", systemImage: "square.and.arrow.up")
            }
            
            Button(role: .destructive) {
                viewModel.showDeleteConfirmation = true
            } label: {
                Label("Delete All Data", systemImage: "trash")
            }
            .disabled(viewModel.isDeletingData)
        } header: {
            Text("Data Management")
        } footer: {
            if viewModel.isDeletingData {
                HStack {
                    ProgressView()
                    Text("Deleting data...")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    // MARK: - About Section
    
    private var aboutSection: some View {
        Section {
            HStack {
                Text("Version")
                Spacer()
                Text(viewModel.formattedVersion)
                    .foregroundStyle(.secondary)
            }
            
            Button {
                viewModel.resetOnboarding()
            } label: {
                Label("Show Onboarding", systemImage: "info.circle")
            }
            
            Link(destination: URL(string: "https://github.com/focuscore/focuscore")!) {
                Label("GitHub Repository", systemImage: "link")
            }
            
            Link(destination: URL(string: "https://focuscore.app/privacy")!) {
                Label("Privacy Policy", systemImage: "hand.raised")
            }
            
            Link(destination: URL(string: "https://focuscore.app/terms")!) {
                Label("Terms of Service", systemImage: "doc.text")
            }
        } header: {
            Text("About")
        } footer: {
            VStack(alignment: .center, spacing: 4) {
                Text("FocusCore")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Build habits, unlock focus")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        SettingsView()
    }
}
