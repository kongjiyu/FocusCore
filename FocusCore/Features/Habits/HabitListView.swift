//
//  HabitListView.swift
//  FocusCore
//
//  Created on 2025-10-26.
//

import SwiftUI

struct HabitListView: View {
    var body: some View {
        List {
            Text("Your habits will appear here")
                .foregroundStyle(.secondary)
        }
        .navigationTitle("Habits")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    // Add habit action
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        HabitListView()
    }
}
