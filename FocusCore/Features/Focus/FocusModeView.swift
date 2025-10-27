//
//  FocusModeView.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import SwiftUI

struct FocusModeView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 80))
                .foregroundStyle(Color.brand)
            
            Text("Focus Mode")
                .font(.largeTitle.bold())
            
            Text("Manage your blocked apps and focus sessions here")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
        .navigationTitle("Focus")
    }
}

#Preview {
    NavigationStack {
        FocusModeView()
    }
}
