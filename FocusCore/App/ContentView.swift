//
//  ContentView.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import SwiftUI

struct ContentView: View {
    // MARK: - State
    
    @State private var selectedTab = 0
    @State private var showOnboarding = !UserDefaults.standard.bool(
        forKey: Constants.UserDefaultsKeys.hasCompletedOnboarding
    )
    
    // MARK: - Body
    
    var body: some View {
        Group {
            if showOnboarding {
                OnboardingView(isPresented: $showOnboarding)
            } else {
                mainTabView
            }
        }
    }
    
    // MARK: - Main Tab View
    
    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            // Home Tab
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)
            
            // Habits Tab
            NavigationStack {
                HabitListView()
            }
            .tabItem {
                Label("Habits", systemImage: "list.bullet")
            }
            .tag(1)
            
            // Focus Tab
            NavigationStack {
                FocusModeView()
            }
            .tabItem {
                Label("Focus", systemImage: "brain.head.profile")
            }
            .tag(2)
            
            // Analytics Tab
            NavigationStack {
                AnalyticsView()
            }
            .tabItem {
                Label("Analytics", systemImage: "chart.bar.fill")
            }
            .tag(3)
            
            // Settings Tab
            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
            .tag(4)
        }
        .accentColor(.brand)
    }
}

// MARK: - Preview

#Preview {
    ContentView()
}
