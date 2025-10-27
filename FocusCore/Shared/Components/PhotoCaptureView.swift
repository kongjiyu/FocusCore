//
//  PhotoCaptureView.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import SwiftUI
import UIKit
import PhotosUI
import Combine

/// Reusable view for capturing photos from camera or photo library
struct PhotoCaptureView: UIViewControllerRepresentable {
    
    // MARK: - Properties
    
    let sourceType: UIImagePickerController.SourceType
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: - UIViewControllerRepresentable
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {
        // No updates needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // MARK: - Coordinator
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: PhotoCaptureView
        
        init(_ parent: PhotoCaptureView) {
            self.parent = parent
        }
        
        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.selectedImage = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.selectedImage = originalImage
            }
            
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

/// View model for managing photo capture flow
@MainActor
final class PhotoCaptureViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var showingImagePicker = false
    @Published var showingSourceSelection = false
    @Published var selectedSourceType: UIImagePickerController.SourceType = .camera
    @Published var capturedImage: UIImage?
    @Published var showingError = false
    @Published var errorMessage = ""
    
    // MARK: - Computed Properties
    
    var isCameraAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }
    
    var isPhotoLibraryAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.photoLibrary)
    }
    
    // MARK: - Public Methods
    
    func requestCameraAccess() async -> Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch status {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        case .denied, .restricted:
            await MainActor.run {
                showError("Camera access denied. Please enable in Settings.")
            }
            return false
        @unknown default:
            return false
        }
    }
    
    func requestPhotoLibraryAccess() async -> Bool {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        
        switch status {
        case .authorized, .limited:
            return true
        case .notDetermined:
            let newStatus = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            return newStatus == .authorized || newStatus == .limited
        case .denied, .restricted:
            await MainActor.run {
                showError("Photo library access denied. Please enable in Settings.")
            }
            return false
        @unknown default:
            return false
        }
    }
    
    func selectCamera() async {
        guard isCameraAvailable else {
            showError("Camera is not available on this device.")
            return
        }
        
        let hasAccess = await requestCameraAccess()
        guard hasAccess else { return }
        
        selectedSourceType = .camera
        showingImagePicker = true
    }
    
    func selectPhotoLibrary() async {
        guard isPhotoLibraryAvailable else {
            showError("Photo library is not available.")
            return
        }
        
        let hasAccess = await requestPhotoLibraryAccess()
        guard hasAccess else { return }
        
        selectedSourceType = .photoLibrary
        showingImagePicker = true
    }
    
    func showSourceSelection() {
        showingSourceSelection = true
    }
    
    func clearImage() {
        capturedImage = nil
    }
    
    // MARK: - Private Methods
    
    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }
}

// MARK: - Import AVFoundation for Camera

import AVFoundation
