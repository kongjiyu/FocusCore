//
//  HabitsView.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import SwiftUI

struct HabitsView: View {
    @StateObject private var viewModel = HabitsViewModel()
    @State private var showingArchived = false
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.habits.isEmpty {
                    emptyStateView
                } else {
                    habitListView
                }
            }
            .navigationTitle("Habits")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showingCreateHabit = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        showingArchived.toggle()
                    } label: {
                        Image(systemName: showingArchived ? "archivebox.fill" : "archivebox")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingCreateHabit) {
                CreateHabitView(viewModel: viewModel)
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
    
    // MARK: - Habit List
    
    private var habitListView: some View {
        List {
            Section {
                let habits = showingArchived ? viewModel.getArchivedHabits() : viewModel.getActiveHabits()
                
                if habits.isEmpty {
                    Text(showingArchived ? "No archived habits" : "No active habits")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    ForEach(habits, id: \.id) { habit in
                        HabitRow(
                            habit: habit,
                            isCompleted: viewModel.isCompletedToday(habit),
                            streak: viewModel.getStreak(for: habit)
                        ) { photoData in
                            viewModel.completeHabit(habit, photoData: photoData)
                        }
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { index in
                            viewModel.deleteHabit(habits[index])
                        }
                    }
                }
            }
        }
        .refreshable {
            viewModel.loadHabits()
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 64))
                .foregroundColor(.blue)
            
            Text("No Habits Yet")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Create your first habit to start building better routines")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button {
                viewModel.showingCreateHabit = true
            } label: {
                Label("Create Habit", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
        }
        .padding()
    }
}

// MARK: - Habit Row

struct HabitRow: View {
    let habit: Habit
    let isCompleted: Bool
    let streak: Int
    let onComplete: (Data?) -> Void  // Updated to accept optional photo data
    
    @State private var showingPhotoCapture = false
    @StateObject private var photoCaptureVM = PhotoCaptureViewModel()
    @State private var showCompletionAnimation = false
    @State private var showStreakBurst = false
    @State private var showCreditAnimation = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Completion Button
            Button(action: handleCompletion) {
                ZStack {
                    Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(isCompleted ? .green : .gray)
                    
                    if showCompletionAnimation {
                        Circle()
                            .stroke(Color.green, lineWidth: 2)
                            .scaleEffect(showCompletionAnimation ? 2.0 : 1.0)
                            .opacity(showCompletionAnimation ? 0 : 1)
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(isCompleted)
            
            // Habit Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(habit.name ?? "Unnamed Habit")
                        .font(.headline)
                    
                    if habit.requiresPhotoProof {
                        Image(systemName: "camera.fill")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                HStack(spacing: 12) {
                    // Credit Badge with Animation
                    Label("\(habit.creditValue) credits", systemImage: "star.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                        .scaleEffect(showCreditAnimation ? 1.2 : 1.0)
                    
                    // Streak Badge with Animation
                    if streak > 0 {
                        Label("\(streak) day streak", systemImage: "flame.fill")
                            .font(.caption)
                            .foregroundColor(.red)
                            .scaleEffect(showStreakBurst ? 1.3 : 1.0)
                    }
                    
                    Text(habit.frequency ?? "daily")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                }
            }
            
            Spacer()
            
            // Color Indicator
            if let colorHex = habit.colorHex, let color = Color(hex: colorHex) {
                Circle()
                    .fill(color)
                    .frame(width: 12, height: 12)
            }
        }
        .padding(.vertical, 4)
        .opacity(isCompleted ? 0.6 : 1.0)
        .confirmationDialog("Add Photo Proof", isPresented: $showingPhotoCapture, titleVisibility: .visible) {
            if photoCaptureVM.isCameraAvailable {
                Button("Take Photo") {
                    Task {
                        await photoCaptureVM.selectCamera()
                    }
                }
            }
            
            if photoCaptureVM.isPhotoLibraryAvailable {
                Button("Choose from Library") {
                    Task {
                        await photoCaptureVM.selectPhotoLibrary()
                    }
                }
            }
            
            if !habit.requiresPhotoProof {
                Button("Complete Without Photo") {
                    completeWithoutPhoto()
                }
            }
            
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $photoCaptureVM.showingImagePicker) {
            PhotoCaptureView(
                sourceType: photoCaptureVM.selectedSourceType,
                selectedImage: $photoCaptureVM.capturedImage
            )
        }
        .onChange(of: photoCaptureVM.capturedImage) { oldValue, newImage in
            if let image = newImage {
                completeWithPhoto(image)
            }
        }
        .alert("Error", isPresented: $photoCaptureVM.showingError) {
            Button("OK") {}
        } message: {
            Text(photoCaptureVM.errorMessage)
        }
    }
    
    private func handleCompletion() {
        if habit.requiresPhotoProof {
            showingPhotoCapture = true
        } else {
            // Optional photo - show options
            showingPhotoCapture = true
        }
    }
    
    private func completeWithPhoto(_ image: UIImage) {
        // Compress image before passing to completion
        if let compressedData = ImageCompressor.compress(image) {
            Logger.info("Compressed image from \(ImageCompressor.estimateSize(of: image)) to \(compressedData.count) bytes", category: "HabitRow")
            triggerCompletionAnimation()
            onComplete(compressedData)
        } else {
            Logger.error("Failed to compress image", category: "HabitRow")
        }
        photoCaptureVM.clearImage()
    }
    
    private func completeWithoutPhoto() {
        triggerCompletionAnimation()
        onComplete(nil)
    }
    
    private func triggerCompletionAnimation() {
        // Completion ripple
        withAnimation(.easeOut(duration: 0.6)) {
            showCompletionAnimation = true
        }
        
        // Credit pop
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            showCreditAnimation = true
        }
        
        // Streak burst (if applicable)
        if streak > 0 {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5).delay(0.1)) {
                showStreakBurst = true
            }
        }
        
        // Add haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        // Reset animations
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            showCompletionAnimation = false
            showCreditAnimation = false
            showStreakBurst = false
        }
    }
}

// MARK: - Create Habit View

struct CreateHabitView: View {
    @ObservedObject var viewModel: HabitsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var frequency = "daily"
    @State private var creditValue = 10
    @State private var requiresPhoto = false
    @State private var selectedColor = Color.blue
    
    let frequencies = ["daily", "weekly", "custom"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Info") {
                    TextField("Habit Name", text: $name)
                    
                    Picker("Frequency", selection: $frequency) {
                        ForEach(frequencies, id: \.self) { freq in
                            Text(freq.capitalized).tag(freq)
                        }
                    }
                    
                    Stepper("Credit Value: \(creditValue)", value: $creditValue, in: 10...100, step: 5)
                }
                
                Section("Options") {
                    Toggle("Require Photo Proof", isOn: $requiresPhoto)
                    
                    ColorPicker("Habit Color", selection: $selectedColor)
                }
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        viewModel.createHabit(
                            name: name,
                            frequency: frequency,
                            creditValue: creditValue,
                            iconName: nil,
                            colorHex: selectedColor.hexString,
                            requiresPhoto: requiresPhoto
                        )
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
