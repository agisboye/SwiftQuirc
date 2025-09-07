import CQuirc
import Foundation

/// Swift wrapper for the quirc QR code decoding library
public class QRCodeDecoder {
    private let decoder: OpaquePointer
    
    /// Initialize a new QR code decoder
    /// - Throws: `QRCodeError.memoryAllocationFailed` if memory allocation fails
    public init() throws {
        guard let decoder = quirc_new() else {
            throw QRCodeError.memoryAllocationFailed
        }
        self.decoder = decoder
    }
    
    deinit {
        quirc_destroy(decoder)
    }
    
    /// Resize the decoder for a specific image size
    /// - Parameters:
    ///   - width: Image width in pixels
    ///   - height: Image height in pixels
    /// - Throws: `QRCodeError.memoryAllocationFailed` if memory allocation fails
    public func resize(width: Int, height: Int) throws {
        let result = quirc_resize(decoder, Int32(width), Int32(height))
        if result < 0 {
            throw QRCodeError.memoryAllocationFailed
        }
    }
    
    /// Decode QR codes from grayscale image data
    /// - Parameter imageData: Grayscale image data (one byte per pixel)
    /// - Returns: Array of decoded QR codes
    /// - Throws: Various `QRCodeError` cases for different failure modes
    public func decode(from imageData: Data) throws -> [QRCodeResult] {
        var width: Int32 = 0
        var height: Int32 = 0
        
        guard let buffer = quirc_begin(decoder, &width, &height) else {
            throw QRCodeError.invalidImageBuffer
        }
        
        let expectedSize = Int(width * height)
        guard imageData.count == expectedSize else {
            throw QRCodeError.invalidImageSize
        }
        
        // Copy image data to quirc buffer
        imageData.withUnsafeBytes { bytes in
            buffer.initialize(from: bytes.bindMemory(to: UInt8.self).baseAddress!, count: expectedSize)
        }
        
        quirc_end(decoder)
        
        let codeCount = quirc_count(decoder)
        var results: [QRCodeResult] = []
        
        for i in 0..<codeCount {
            var code = quirc_code()
            quirc_extract(decoder, Int32(i), &code)
            
            var data = quirc_data()
            let error = quirc_decode(&code, &data)
            
            if error == QUIRC_SUCCESS {
                let result = try QRCodeResult(from: data, code: code)
                results.append(result)
            } else if error == QUIRC_ERROR_DATA_ECC {
                // Try flipping the code for mirrored QR codes
                quirc_flip(&code)
                let flippedError = quirc_decode(&code, &data)
                if flippedError == QUIRC_SUCCESS {
                    let result = try QRCodeResult(from: data, code: code)
                    results.append(result)
                }
                // If still fails, we skip this code
            }
            // For other errors, we skip this code
        }
        
        return results
    }
    
    /// Get the library version
    /// - Returns: Version string of the quirc library
    public static var version: String {
        return String(cString: quirc_version())
    }
}

/// Represents a decoded QR code result
public struct QRCodeResult {
    /// The decoded payload data
    public let payload: Data
    
    /// The decoded payload as a string (if valid UTF-8)
    public let payloadString: String?
    
    /// QR code version (1-40)
    public let version: Int
    
    /// Error correction level
    public let eccLevel: ECCLevel
    
    /// Data type of the QR code
    public let dataType: DataType
    
    /// The four corners of the QR code in the image
    public let corners: [CGPoint]
    
    /// ECI assignment number
    public let eci: UInt32
    
    internal init(from data: quirc_data, code: quirc_code) throws {
        // Get payload data using helper function
        var mutableData = data
        var mutableCode = code
        
        let payloadLen = quirc_get_payload_len(&mutableData)
        var payloadBuffer = [UInt8](repeating: 0, count: Int(payloadLen))
        quirc_get_payload(&mutableData, &payloadBuffer, Int32(payloadLen))
        
        self.payload = Data(payloadBuffer)
        self.payloadString = String(data: payload, encoding: .utf8)
        self.version = Int(data.version)
        self.eccLevel = ECCLevel(rawValue: Int(data.ecc_level)) ?? .levelL
        self.dataType = DataType(rawValue: Int(data.data_type)) ?? .byte
        self.eci = data.eci
        
        // Get corner points using helper function
        var corners: [CGPoint] = []
        for i in 0..<4 {
            var x: Int32 = 0
            var y: Int32 = 0
            quirc_get_corner(&mutableCode, Int32(i), &x, &y)
            corners.append(CGPoint(x: Double(x), y: Double(y)))
        }
        self.corners = corners
    }
}

/// QR code error correction levels
public enum ECCLevel: Int, CaseIterable {
    case levelM = 0
    case levelL = 1
    case levelH = 2
    case levelQ = 3
    
    public var description: String {
        switch self {
        case .levelM: return "Medium (~15%)"
        case .levelL: return "Low (~7%)"
        case .levelH: return "High (~30%)"
        case .levelQ: return "Quartile (~25%)"
        }
    }
}

/// QR code data types
public enum DataType: Int, CaseIterable {
    case numeric = 1
    case alphanumeric = 2
    case byte = 4
    case kanji = 8
    
    public var description: String {
        switch self {
        case .numeric: return "Numeric"
        case .alphanumeric: return "Alphanumeric"
        case .byte: return "Byte"
        case .kanji: return "Kanji"
        }
    }
}

/// Errors that can occur during QR code decoding
public enum QRCodeError: Error, LocalizedError {
    case memoryAllocationFailed
    case invalidImageBuffer
    case invalidImageSize
    case invalidGridSize
    case invalidVersion
    case formatECC
    case dataECC
    case unknownDataType
    case dataOverflow
    case dataUnderflow
    
    public var errorDescription: String? {
        switch self {
        case .memoryAllocationFailed:
            return "Failed to allocate memory"
        case .invalidImageBuffer:
            return "Invalid image buffer"
        case .invalidImageSize:
            return "Invalid image size"
        case .invalidGridSize:
            return "Invalid grid size"
        case .invalidVersion:
            return "Invalid version"
        case .formatECC:
            return "Format ECC error"
        case .dataECC:
            return "Data ECC error"
        case .unknownDataType:
            return "Unknown data type"
        case .dataOverflow:
            return "Data overflow"
        case .dataUnderflow:
            return "Data underflow"
        }
    }
}
