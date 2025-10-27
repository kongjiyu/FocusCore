//
//  OnboardingView.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import SwiftUI

struct OnboardingView: View {
    // MARK: - Properties
    
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    @State private var isRequestingPermission = false
    
    private let notificationManager = NotificationManager()
    
    // MARK: - Body
    
    var body: some View {
        VStack {
            // Skip Button
            HStack {
                Spacer()
                if currentPage < 3 {
                    Button("Skip") {
                        completeOnboarding()
                    }
                    .foregroundStyle(.secondary)
                    .padding()
                }
            }
            
            TabView(selection: $currentPage) {
                welcomePage
                    .tag(0)
                
                habitsPage
                    .tag(1)
                
                focusPage
                    .tag(2)
                
                permissionsPage
                    .tag(3)
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            
            // Action Button
            VStack(spacing: 12) {
                Button {
                    handleButtonTap()
                } label: {
                    Group {
                        if isRequestingPermission {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .tint(.white)
                        } else {
                            Text(buttonTitle)
                                .font(.headline)
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.brand)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(isRequestingPermission)
                
                if currentPage == 3 {
                    Button("I'll do this later") {
                        completeOnboarding()
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .interactiveDismissDisabled()
    }
    
    // MARK: - Onboarding Pages
    
    private var welcomePage: some View {
        onboardingPage(
            title: "Welcome to FocusCore",
            subtitle: "Build healthy habits and earn the right to use distracting apps mindfully",
            image: "brain.head.profile",
            color: .blue
        )
    }
    
    private var habitsPage: some View {
        onboardingPage(
            title: "Complete Habits",
            subtitle: "Earn credits by completing healthy activities like exercise, reading, or meditation",
            image: "checkmark.circle.fill",
            color: .green
        )
    }
    
    private var focusPage: some View {
        onboardingPage(
            title: "Unlock Mindfully",
            subtitle: "Spend credits to unlock distracting apps. The more you achieve, the more you can enjoy",
            image: "lock.open.fill",
            color: .orange
        )
    }
    
    private var permissionsPage: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 100))
                .foregroundStyle(Color.purple)
                .symbolEffect(.bounce)
            
            VStack(spacing: 12) {
                Text("Stay on Track")
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                
                Text("Get reminded when it's time to complete habits and when focus sessions end")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            // Permission Benefits
            VStack(alignment: .leading, spacing: 16) {
                permissionBenefit(
                    icon: "alarm",
                    title: "Habit Reminders",
                    description: "Never miss a daily habit"
                )
                
                permissionBenefit(
                    icon: "hourglass.bottomhalf.filled",
                    title: "Focus Notifications",
                    description: "Know when sessions end"
                )
                
                permissionBenefit(
                    icon: "trophy.fill",
                    title: "Achievement Alerts",
                    description: "Celebrate your wins"
                )
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
            .padding(.horizontal)
            
            Spacer()
        }
    }
    
    private func onboardingPage(
        title: String,
        subtitle: String,
        image: String,
        color: Color
    ) -> some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: image)
                .font(.system(size: 100))
                .foregroundStyle(color)
                .symbolEffect(.bounce)
            
            VStack(spacing: 12) {
                Text(title)
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
        }
    }
    
    private func permissionBenefit(icon: String, title: String, description: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(Color.brand)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
    }
    
    // MARK: - Actions
    
    private var buttonTitle: String {
        switch currentPage {
        case 0, 1, 2:
            return "Next"
        case 3:
            return "Enable Notifications"
        default:
            return "Get Started"
        }
    }
    
    private func handleButtonTap() {
        if currentPage < 3 {
            withAnimation {
                currentPage += 1
            }
        } else {
            requestNotificationPermission()
        }
    }
    
    private func requestNotificationPermission() {
        isRequestingPermission = true
        
        Task {
            let granted = await notificationManager.requestPermission()
            
            if granted {
                Logger.info("Notification permission granted", category: "Onboarding")
            } else {
                Logger.warning("Notification permission denied", category: "Onboarding")
            }
            
            await MainActor.run {
                isRequestingPermission = false
                completeOnboarding()
            }
        }
    }
    
    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.hasCompletedOnboarding)
        withAnimation {
            isPresented = false
        }
        Logger.info("Onboarding completed", category: "Onboarding")
    }
}

// MARK: - Preview

#Preview {
    OnboardingView(isPresented: .constant(true))
}
