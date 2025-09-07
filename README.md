# SwiftQuirc

A Swift package that wraps the [quirc](https://github.com/dlbeer/quirc) QR code decoding library, providing a cross-platform Swift API for QR code recognition and decoding.

## Features

- Fast QR code detection and decoding
- Support for multiple QR codes in a single image
- Robust recognition algorithm that handles rotated and oblique codes
- Support for mirrored QR codes (ISO 18004:2015 compliance)
- Memory efficient with small footprint
- Thread-safe operation
- Comprehensive error handling

## Installation

### Swift Package Manager

Add SwiftQuirc to your project by adding the following to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/SwiftQuirc.git", from: "1.0.0")
]
```

Or add it through Xcode by going to File → Add Package Dependencies and entering the repository URL.

## Usage

### Basic Usage

```swift
import SwiftQuirc

do {
    // Create a decoder instance
    let decoder = try QRCodeDecoder()

    // Set the image size (width x height)
    try decoder.resize(width: 640, height: 480)

    // Decode QR codes from grayscale image data
    // imageData should be grayscale (1 byte per pixel)
    let results = try decoder.decode(from: imageData)

    // Process the results
    for result in results {
        print("Decoded: \(result.payloadString ?? "Invalid UTF-8")")
        print("Version: \(result.version)")
        print("ECC Level: \(result.eccLevel.description)")
        print("Data Type: \(result.dataType.description)")
        print("Corners: \(result.corners)")
    }
} catch {
    print("Error: \(error)")
}
```

### Error Handling

SwiftQuirc provides comprehensive error handling through the `QRCodeError` enum:

```swift
do {
    let results = try decoder.decode(from: imageData)
} catch QRCodeError.memoryAllocationFailed {
    print("Failed to allocate memory")
} catch QRCodeError.invalidImageSize {
    print("Image data size doesn't match expected dimensions")
} catch {
    print("Other error: \(error)")
}
```

### QR Code Result Information

Each decoded QR code provides detailed information:

- `payload`: Raw decoded data as `Data`
- `payloadString`: Decoded data as UTF-8 string (if valid)
- `version`: QR code version (1-40)
- `eccLevel`: Error correction level (L, M, Q, H)
- `dataType`: Data encoding type (numeric, alphanumeric, byte, kanji)
- `corners`: Four corner points of the QR code in the image
- `eci`: ECI assignment number for character encoding

### Image Processing

To decode QR codes from images, you'll need to convert them to grayscale data first. You can use the following libraries to decode PNG and JPEG images across platforms.

- [SwiftPNG](https://github.com/tayloraswift/swift-png):
- [SwiftJPEG](https://github.com/tayloraswift/swift-jpeg):

For an example on how to decode PNG and JPEG images, see the tests in [SwiftQuircTests](Tests/SwiftQuircTests/SwiftQuircTests.swift).

## License

The SwiftQuirc package is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
The quirc library is licensed under the ISC License.

## Contributing

Contributions are welcome! Please feel free to submit a pull request.

## Credits

This package wraps [quirc](https://github.com/dlbeer/quirc) by Daniel Beer.
