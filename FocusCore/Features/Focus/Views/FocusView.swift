//
//  FocusView.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import SwiftUI

struct FocusView: View {
    @StateObject private var viewModel = FocusViewModel()
    @State private var showingAppPicker = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isFocusModeActive {
                    activeFocusView
                } else {
                    inactiveFocusView
                }
            }
            .navigationTitle("Focus Mode")
            .sheet(isPresented: $showingAppPicker) {
                AppPickerView(viewModel: viewModel)
            }
            .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("OK") {
                    viewModel.errorMessage = nil
                }
            } message: {
                if let error = viewModel.errorMessage {
                    Text(error)
                }
            }
        }
    }
    
    // MARK: - Active Focus View
    
    private var activeFocusView: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // App Icon/Name
            if let session = viewModel.currentSession {
                VStack(spacing: 12) {
                    Image(systemName: "app.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.purple)
                    
                    Text(session.appName ?? "Focus Session")
                        .font(.title)
                        .fontWeight(.bold)
                }
            }
            
            // Circular Timer
            ZStack {
                Circle()
                    .stroke(Color.purple.opacity(0.2), lineWidth: 20)
                    .frame(width: 250, height: 250)
                
                Circle()
                    .trim(from: 0, to: 1 - viewModel.getProgressPercentage())
                    .stroke(Color.purple, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .frame(width: 250, height: 250)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: viewModel.remainingTime)
                
                VStack(spacing: 8) {
                    Text(viewModel.formatRemainingTime())
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    
                    Text("remaining")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Action Buttons
            VStack(spacing: 16) {
                Button {
                    viewModel.extendSession(by: 15)
                } label: {
                    Label("Extend 15 min", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                
                HStack(spacing: 16) {
                    Button {
                        viewModel.endFocusMode(reflect: false)
                    } label: {
                        Text("End Now")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.2))
                            .foregroundColor(.red)
                            .cornerRadius(12)
                    }
                    
                    Button {
                        viewModel.endFocusMode(reflect: true)
                    } label: {
                        Text("Reflect & Exit")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green.opacity(0.2))
                            .foregroundColor(.green)
                            .cornerRadius(12)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding()
    }
    
    // MARK: - Inactive Focus View
    
    private var inactiveFocusView: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon
            Image(systemName: "timer")
                .font(.system(size: 80))
                .foregroundColor(.purple)
            
            // Title
            VStack(spacing: 8) {
                Text("Start Focus Session")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Block distractions and stay focused")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // Credit Balance
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                
                Text("\(viewModel.currentBalance) credits available")
                    .font(.headline)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
            
            Spacer()
            
            // Start Button
            Button {
                viewModel.showingAppPicker = true
                showingAppPicker = true
            } label: {
                Label("Choose App", systemImage: "app.badge.checkmark")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
        }
        .padding()
    }
}

// MARK: - App Picker View

struct AppPickerView: View {
    @ObservedObject var viewModel: FocusViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedAppID = "com.facebook.Facebook"
    @State private var duration = 30
    
    let restrictedApps = [
        ("com.facebook.Facebook", "Facebook", "🔵"),
        ("com.instagram.app", "Instagram", "🟣"),
        ("com.twitter.twitter", "Twitter", "🔷"),
        ("com.tiktok.TikTok", "TikTok", "⚫"),
        ("com.snapchat.Snapchat", "Snapchat", "🟡"),
        ("com.reddit.Reddit", "Reddit", "🟠")
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Select App") {
                    ForEach(restrictedApps, id: \.0) { app in
                        Button {
                            selectedAppID = app.0
                        } label: {
                            HStack {
                                Text(app.2)
                                    .font(.title2)
                                
                                Text(app.1)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                                
                                if selectedAppID == app.0 {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                }
                
                Section("Session Duration") {
                    Picker("Duration", selection: $duration) {
                        Text("15 min").tag(15)
                        Text("30 min").tag(30)
                        Text("45 min").tag(45)
                        Text("60 min").tag(60)
                        Text("90 min").tag(90)
                        Text("120 min").tag(120)
                    }
                    .pickerStyle(.wheel)
                }
                
                Section {
                    let cost = duration // 1 credit per minute
                    let canAfford = viewModel.currentBalance >= cost
                    
                    HStack {
                        Text("Cost")
                        Spacer()
                        Text("\(cost) credits")
                            .fontWeight(.semibold)
                            .foregroundColor(canAfford ? .green : .red)
                    }
                    
                    HStack {
                        Text("Balance After")
                        Spacer()
                        Text("\(viewModel.currentBalance - cost)")
                            .fontWeight(.semibold)
                    }
                }
            }
            .navigationTitle("Start Focus Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        let appName = restrictedApps.first(where: { $0.0 == selectedAppID })?.1 ?? "App"
                        viewModel.startFocusMode(appID: selectedAppID, appName: appName, duration: duration)
                        dismiss()
                    }
                    .disabled(!viewModel.canAccessApp(selectedAppID, duration: duration))
                }
            }
        }
    }
}

#Preview {
    FocusView()
}
