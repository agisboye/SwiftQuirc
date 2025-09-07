import Testing
import Foundation
import PNG
import JPEG
import JPEGSystem
@testable import SwiftQuirc

@Test func decoderInitialization() throws {
    let _ = try QRCodeDecoder()
    // Just verify it doesn't throw - no need to check for nil since it's not optional
}

@Test func versionString() {
    let version = QRCodeDecoder.version
    #expect(!version.isEmpty)
    print("Quirc library version: \(version)")
}

@Test func resizeDecoder() throws {
    let decoder = try QRCodeDecoder()
    try decoder.resize(width: 640, height: 480)
    // If we get here without throwing, the resize was successful
}

@Test func decodeEmptyImage() throws {
    let decoder = try QRCodeDecoder()
    try decoder.resize(width: 100, height: 100)
    
    // Create empty grayscale image data (all zeros)
    let imageData = Data(repeating: 0, count: 100 * 100)
    let results = try decoder.decode(from: imageData)
    
    // Empty image should have no QR codes
    #expect(results.count == 0)
}

@Test func invalidImageSize() throws {
    let decoder = try QRCodeDecoder()
    try decoder.resize(width: 100, height: 100)
    
    // Create image data with wrong size
    let imageData = Data(repeating: 0, count: 50) // Should be 10000 bytes
    
    #expect(throws: QRCodeError.invalidImageSize) {
        try decoder.decode(from: imageData)
    }
}

@Test func eccLevelDescription() {
    #expect(ECCLevel.levelL.description == "Low (~7%)")
    #expect(ECCLevel.levelM.description == "Medium (~15%)")
    #expect(ECCLevel.levelQ.description == "Quartile (~25%)")
    #expect(ECCLevel.levelH.description == "High (~30%)")
}

@Test func dataTypeDescription() {
    #expect(DataType.numeric.description == "Numeric")
    #expect(DataType.alphanumeric.description == "Alphanumeric")
    #expect(DataType.byte.description == "Byte")
    #expect(DataType.kanji.description == "Kanji")
}

@Test func qrCodeErrorDescriptions() {
    #expect(QRCodeError.memoryAllocationFailed.errorDescription != nil)
    #expect(QRCodeError.invalidImageSize.errorDescription != nil)
    #expect(QRCodeError.dataECC.errorDescription != nil)
}

@Test func decodeRealQRCodePNG() throws {
    // Load the example QR code PNG image
    let testBundle = Bundle.module
    guard let imageURL = testBundle.url(forResource: "example_1", withExtension: "png") else {
        throw TestError.imageNotFound
    }
    
    let (grayscaleData, width, height) = try loadPNGAsGrayscale(from: imageURL)
    
    // Create decoder and decode the image
    let decoder = try QRCodeDecoder()
    try decoder.resize(width: width, height: height)
    let results = try decoder.decode(from: grayscaleData)
    
    // Verify we found at least one QR code
    #expect(results.count == 1)
    let result = results.first!
    
    // Verify the result has reasonable values
    #expect(result.version == 2)
    #expect(result.payload.count > 0)
    #expect(result.corners.count == 4)
    
    // Verify it's the expected quirc repository URL
    #expect(result.payloadString == "https://github.com/dlbeer/quirc")
    #expect(result.dataType == .byte)
    #expect(result.eccLevel == .levelL)
    
    // Verify corners are within image bounds (assuming reasonable image size)
    for corner in result.corners {
        #expect(corner.x >= 0 && corner.x <= 1000) // reasonable bounds
        #expect(corner.y >= 0 && corner.y <= 1000)
    }
}

@Test func decodeRealQRCodeJPEG() throws {
    // Load the example QR code JPEG image
    let testBundle = Bundle.module
    guard let imageURL = testBundle.url(forResource: "example_1", withExtension: "jpeg") else {
        throw TestError.imageNotFound
    }
    
    let (grayscaleData, width, height) = try loadJPEGAsGrayscale(from: imageURL)
    
    // Create decoder and decode the image
    let decoder = try QRCodeDecoder()
    try decoder.resize(width: width, height: height)
    let results = try decoder.decode(from: grayscaleData)
    
    // Verify we found at least one QR code
    #expect(results.count == 1)
    let result = results.first!
    
    // Verify the result has reasonable values
    #expect(result.version == 2)
    #expect(result.payload.count > 0)
    #expect(result.corners.count == 4)
    
    // Verify it's the expected quirc repository URL
    #expect(result.payloadString == "https://github.com/dlbeer/quirc")
    #expect(result.dataType == .byte)
    #expect(result.eccLevel == .levelL)
    
    // Verify corners are within image bounds (assuming reasonable image size)
    for corner in result.corners {
        #expect(corner.x >= 0 && corner.x <= 1000) // reasonable bounds
        #expect(corner.y >= 0 && corner.y <= 1000)
    }
}

// MARK: - Helper Functions

enum TestError: Error {
    case imageNotFound
    case imageLoadingFailed
    case invalidImageFormat
}

func loadPNGAsGrayscale(from url: URL) throws -> (Data, Int, Int) {
    guard let image = try PNG.Image.decompress(path: url.path) else {
        throw TestError.imageLoadingFailed
    }
    
    let width = image.size.x
    let height = image.size.y
    
    // Convert to grayscale - we'll convert everything to RGBA8 first, then to grayscale
    let rgba = image.unpack(as: PNG.RGBA<UInt8>.self)
    
    // Convert RGBA to grayscale using luminance formula
    let grayscalePixels = rgba.map { pixel in
        let r = Double(pixel.r)
        let g = Double(pixel.g)
        let b = Double(pixel.b)
        return UInt8(0.299 * r + 0.587 * g + 0.114 * b) // Standard luminance formula
    }
    
    let grayscaleData = Data(grayscalePixels)
    return (grayscaleData, width, height)
}

func loadJPEGAsGrayscale(from url: URL) throws -> (Data, Int, Int) {
    guard let image: JPEG.Data.Rectangular<JPEG.Common> = try .decompress(path: url.path) else {
        throw TestError.imageLoadingFailed
    }
    
    let width = image.size.x
    let height = image.size.y
    
    // Convert to RGB first, then to grayscale
    let rgb = image.unpack(as: JPEG.RGB.self)
    
    // Convert RGB to grayscale using luminance formula
    let grayscalePixels = rgb.map { pixel in
        let r = Double(pixel.r)
        let g = Double(pixel.g)
        let b = Double(pixel.b)
        return UInt8(0.299 * r + 0.587 * g + 0.114 * b) // Standard luminance formula
    }
    
    let grayscaleData = Data(grayscalePixels)
    return (grayscaleData, width, height)
}
