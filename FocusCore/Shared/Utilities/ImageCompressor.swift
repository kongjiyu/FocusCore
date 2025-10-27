//
//  ImageCompressor.swift
//  FocusCore
//
//  Created on October 27, 2025
//

import UIKit

/// Utility for compressing images to reduce storage usage
enum ImageCompressor {
    
    // MARK: - Constants
    
    private enum Constants {
        static let targetMaxBytes = 500_000 // 500KB
        static let initialCompressionQuality: CGFloat = 0.8
        static let minCompressionQuality: CGFloat = 0.3
        static let compressionQualityStep: CGFloat = 0.1
        static let maxImageDimension: CGFloat = 1920 // Full HD
    }
    
    // MARK: - Public Methods
    
    /// Compresses an image to approximately 500KB or less while maintaining quality
    /// - Parameter image: Original UIImage to compress
    /// - Returns: Compressed image data, or nil if compression fails
    static func compress(_ image: UIImage) -> Data? {
        // First, resize if needed
        let resizedImage = resize(image, maxDimension: Constants.maxImageDimension)
        
        // Start with high quality and reduce until we meet size target
        var compressionQuality = Constants.initialCompressionQuality
        var imageData: Data?
        
        repeat {
            imageData = resizedImage.jpegData(compressionQuality: compressionQuality)
            
            guard let data = imageData else {
                Logger.error("Failed to generate JPEG data", category: "ImageCompressor")
                return nil
            }
            
            // If size is acceptable, return
            if data.count <= Constants.targetMaxBytes {
                Logger.info("Compressed image to \(data.count) bytes (quality: \(compressionQuality))", category: "ImageCompressor")
                return data
            }
            
            // Reduce quality and try again
            compressionQuality -= Constants.compressionQualityStep
            
        } while compressionQuality >= Constants.minCompressionQuality
        
        // If we still haven't met target, return best effort
        Logger.warning("Could not compress image below target size. Final size: \(imageData?.count ?? 0) bytes", category: "ImageCompressor")
        return imageData
    }
    
    /// Resizes an image to fit within a maximum dimension while maintaining aspect ratio
    /// - Parameters:
    ///   - image: Original image
    ///   - maxDimension: Maximum width or height
    /// - Returns: Resized image
    static func resize(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        
        // Check if resize is needed
        guard size.width > maxDimension || size.height > maxDimension else {
            return image
        }
        
        // Calculate new size maintaining aspect ratio
        let aspectRatio = size.width / size.height
        let newSize: CGSize
        
        if size.width > size.height {
            // Landscape
            newSize = CGSize(width: maxDimension, height: maxDimension / aspectRatio)
        } else {
            // Portrait or square
            newSize = CGSize(width: maxDimension * aspectRatio, height: maxDimension)
        }
        
        // Render resized image
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resizedImage = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        
        Logger.info("Resized image from \(size) to \(newSize)", category: "ImageCompressor")
        return resizedImage
    }
    
    /// Calculates the file size of an image in bytes
    /// - Parameter image: Image to measure
    /// - Returns: Size in bytes, or 0 if measurement fails
    static func estimateSize(of image: UIImage) -> Int {
        // Return uncompressed bitmap size (width × height × 4 bytes per pixel for RGBA)
        let width = Int(image.size.width * image.scale)
        let height = Int(image.size.height * image.scale)
        return width * height * 4
    }
    
    /// Formats byte count into human-readable string (KB, MB)
    /// - Parameter bytes: Number of bytes
    /// - Returns: Formatted string (e.g., "245 KB", "1.2 MB")
    static func formatByteCount(_ bytes: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }
}
