import CoreGraphics
import Foundation
import ImageIO
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeTextures

@MainActor
@Suite("ImageUtils")
struct ImageUtilsTests {
    private func makeImage(width: Int, height: Int, pixels: [UInt8]) -> CGImage? {
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent,
        )
    }

    @Test("getDataURL encodes a CGImage as a PNG data URI")
    func dataURLFromCGImage() throws {
        let image = try #require(
            makeImage(
                width: 2,
                height: 1,
                pixels: [
                    255, 0, 0, 255,
                    0, 255, 0, 255,
                ],
            )
        )
        let dataURL = try #require(ImageUtils.getDataURL(image))
        #expect(dataURL.hasPrefix("data:image/png;base64,"))
        let base64 = String(dataURL.dropFirst("data:image/png;base64,".count))
        let data = try #require(Data(base64Encoded: base64))
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let decoded = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        #expect(decoded.width == 2)
        #expect(decoded.height == 1)
    }

    @Test("getDataURL encodes an ImageSource data bitmap")
    func dataURLFromData() throws {
        let source = ImageSource.data(
            Data([255, 255, 255, 255, 0, 0, 0, 255]),
            width: 2,
            height: 1,
        )
        let dataURL = try #require(ImageUtils.getDataURL(source, type: "image/jpeg"))
        #expect(dataURL.hasPrefix("data:image/jpeg;base64,"))
        let base64 = String(dataURL.dropFirst("data:image/jpeg;base64,".count))
        let data = try #require(Data(base64Encoded: base64))
        let decodedSource = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let decoded = try #require(CGImageSourceCreateImageAtIndex(decodedSource, 0, nil))
        #expect(decoded.width == 2)
        #expect(decoded.height == 1)
    }

    @Test("getDataURL encodes a canvas snapshot and ignores unsupported sources")
    func dataURLFromCanvas() throws {
        let canvas = CGContextCanvas(width: 4, height: 4)
        canvas.withContext { context in
            context.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
        let dataURL = try #require(ImageUtils.getDataURL(.canvas(canvas)))
        #expect(dataURL.hasPrefix("data:image/png;base64,"))
        #expect(ImageUtils.getDataURL(.dimensions(ImageDimensions(width: 2, height: 2))) == nil)
    }

    @Test("sRGBToLinear converts data bytes and preserves alpha")
    func sRGBToLinearData() throws {
        let input = Data([128, 64, 0, 200, 255, 255, 255, 255])
        let converted = ImageUtils.sRGBToLinear(.data(input, width: 2, height: 1))
        guard case .data(let data, let width, let height, _) = converted else {
            Issue.record("Expected data image source")
            return
        }
        #expect(width == 2)
        #expect(height == 1)
        let bytes = [UInt8](data)
        #expect(bytes[0] == UInt8(floor(SRGBToLinear(128.0 / 255.0) * 255.0)))
        #expect(bytes[1] == UInt8(floor(SRGBToLinear(64.0 / 255.0) * 255.0)))
        #expect(bytes[2] == 0)
        #expect(bytes[3] == 200)
        #expect(bytes[4] == 255)
        #expect(bytes[7] == 255)
    }

    @Test("sRGBToLinear converts typed array values")
    func sRGBToLinearTypedArray() {
        let array = TypedArray.float32([0.5, 0.25, 0.75, 1])
        let converted = ImageUtils.sRGBToLinear(.typedArray(array, width: 1, height: 1))
        guard case .typedArray(let result, let width, let height, _) = converted, let result else {
            Issue.record("Expected typed array source")
            return
        }
        #expect(width == 1)
        #expect(height == 1)
        #expect(abs(result[0] - SRGBToLinear(0.5)) < 0.0001)
        #expect(abs(result[1] - SRGBToLinear(0.25)) < 0.0001)
        #expect(abs(result[2] - SRGBToLinear(0.75)) < 0.0001)
        #expect(result[3] == 1)
    }

    @Test("sRGBToLinear converts CGImage pixels")
    func sRGBToLinearCGImage() throws {
        let image = try #require(makeImage(width: 1, height: 1, pixels: [128, 128, 128, 255]))
        let converted = ImageUtils.sRGBToLinear(.cgImage(image))
        guard case .cgImage(let output) = converted else {
            Issue.record("Expected CGImage source")
            return
        }
        #expect(output.width == 1)
        #expect(output.height == 1)
        let dataURL = try #require(ImageUtils.getDataURL(output))
        #expect(dataURL.hasPrefix("data:image/png;base64,"))
    }
}
