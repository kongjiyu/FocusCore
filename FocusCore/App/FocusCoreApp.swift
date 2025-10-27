//
//  FocusCoreApp.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import SwiftUI

@main
struct FocusCoreApp: App {
    // MARK: - State Objects
    
    init() {
        setupApp()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    checkOnboardingStatus()
                }
        }
    }
    
    // MARK: - Setup
    
    private func setupApp() {
        Logger.info("App launched", category: "Lifecycle")
        
        #if DEBUG
        Logger.debug("Running in DEBUG mode", category: "Lifecycle")
        #endif
        
        // Configure app appearance
        configureAppearance()
    }
    
    private func configureAppearance() {
        // Customize navigation bar appearance
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
    
    private func checkOnboardingStatus() {
        let hasCompletedOnboarding = UserDefaults.standard.bool(
            forKey: Constants.UserDefaultsKeys.hasCompletedOnboarding
        )
        
        if !hasCompletedOnboarding {
            Logger.info("First launch - showing onboarding", category: "Lifecycle")
            // Onboarding will be shown in ContentView
        }
    }
}
