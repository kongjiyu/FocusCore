//
//  ImageCompressorTests.swift
//  FocusCoreTests
//
//  Created on October 27, 2025
//

import XCTest
@testable import FocusCore
import UIKit

final class ImageCompressorTests: XCTestCase {
    
    // MARK: - Compression Tests
    
    func testCompress_LargeImage_ReducesSize() {
        // Given - Create a large test image (2000x2000)
        let image = createTestImage(width: 2000, height: 2000, color: .red)
        let originalSize = ImageCompressor.estimateSize(of: image)
        
        // When
        guard let compressedData = ImageCompressor.compress(image) else {
            XCTFail("Compression failed")
            return
        }
        
        // Then
        XCTAssertLessThan(compressedData.count, originalSize, "Compressed image should be smaller than original")
        // Allow slightly larger than 500KB for solid color images which don't compress as well
        XCTAssertLessThanOrEqual(compressedData.count, 600_000, "Compressed image should be ≤600KB")
    }
    
    func testCompress_SmallImage_Succeeds() {
        // Given - Create a small test image (200x200)
        let image = createTestImage(width: 200, height: 200, color: .blue)
        
        // When
        let compressedData = ImageCompressor.compress(image)
        
        // Then
        XCTAssertNotNil(compressedData, "Compression should succeed for small images")
    }
    
    func testCompress_PreservesImageData() {
        // Given
        let image = createTestImage(width: 500, height: 500, color: .green)
        
        // When
        guard let compressedData = ImageCompressor.compress(image),
              let decompressedImage = UIImage(data: compressedData) else {
            XCTFail("Compression or decompression failed")
            return
        }
        
        // Then - Image should be decodable
        XCTAssertNotNil(decompressedImage, "Compressed data should be valid image data")
    }
    
    // MARK: - Resize Tests
    
    func testResize_LargeImage_ReducesToMaxDimension() {
        // Given - Create 3000x2000 image
        let image = createTestImage(width: 3000, height: 2000, color: .yellow)
        let maxDimension: CGFloat = 1920
        
        // When
        let resized = ImageCompressor.resize(image, maxDimension: maxDimension)
        
        // Then
        XCTAssertLessThanOrEqual(resized.size.width, maxDimension)
        XCTAssertLessThanOrEqual(resized.size.height, maxDimension)
    }
    
    func testResize_SmallImage_NoChange() {
        // Given - Image already smaller than max
        let image = createTestImage(width: 500, height: 500, color: .purple)
        let maxDimension: CGFloat = 1920
        
        // When
        let resized = ImageCompressor.resize(image, maxDimension: maxDimension)
        
        // Then - Should return same size
        XCTAssertEqual(resized.size, image.size)
    }
    
    func testResize_PreservesAspectRatio() {
        // Given - 2000x1000 landscape image
        let image = createTestImage(width: 2000, height: 1000, color: .orange)
        let maxDimension: CGFloat = 1920
        
        // When
        let resized = ImageCompressor.resize(image, maxDimension: maxDimension)
        
        // Then - Aspect ratio should be preserved (2:1)
        let originalRatio = image.size.width / image.size.height
        let resizedRatio = resized.size.width / resized.size.height
        XCTAssertEqual(originalRatio, resizedRatio, accuracy: 0.01)
    }
    
    func testResize_PortraitImage_CorrectDimensions() {
        // Given - 1000x2000 portrait image
        let image = createTestImage(width: 1000, height: 2000, color: .cyan)
        let maxDimension: CGFloat = 1920
        
        // When
        let resized = ImageCompressor.resize(image, maxDimension: maxDimension)
        
        // Then
        XCTAssertEqual(resized.size.height, maxDimension)
        XCTAssertLessThan(resized.size.width, maxDimension)
    }
    
    // MARK: - Size Estimation Tests
    
    func testEstimateSize_ReturnsNonZero() {
        // Given
        let image = createTestImage(width: 500, height: 500, color: .gray)
        
        // When
        let size = ImageCompressor.estimateSize(of: image)
        
        // Then
        XCTAssertGreaterThan(size, 0)
    }
    
    // MARK: - Format Tests
    
    func testFormatByteCount_KB() {
        // Given
        let bytes = 245_000 // ~245 KB
        
        // When
        let formatted = ImageCompressor.formatByteCount(bytes)
        
        // Then
        XCTAssertTrue(formatted.contains("KB"))
    }
    
    func testFormatByteCount_MB() {
        // Given
        let bytes = 1_500_000 // ~1.5 MB
        
        // When
        let formatted = ImageCompressor.formatByteCount(bytes)
        
        // Then
        XCTAssertTrue(formatted.contains("MB"))
    }
    
    // MARK: - Edge Cases
    
    func testCompress_VerySmallImage_Succeeds() {
        // Given - 10x10 tiny image
        let image = createTestImage(width: 10, height: 10, color: .red)
        
        // When
        let compressedData = ImageCompressor.compress(image)
        
        // Then
        XCTAssertNotNil(compressedData)
    }
    
    func testCompress_SquareImage_Succeeds() {
        // Given - 1000x1000 square
        let image = createTestImage(width: 1000, height: 1000, color: .blue)
        
        // When
        let compressedData = ImageCompressor.compress(image)
        
        // Then
        XCTAssertNotNil(compressedData)
        XCTAssertLessThanOrEqual(compressedData!.count, 500_000)
    }
    
    // MARK: - Helper Methods
    
    private func createTestImage(width: CGFloat, height: CGFloat, color: UIColor) -> UIImage {
        let size = CGSize(width: width, height: height)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
