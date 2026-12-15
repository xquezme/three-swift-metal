import CoreGraphics
import Foundation
import ImageIO
import Testing
import ThreeCore
import ThreeLoaders

@MainActor
@Suite("TIFFLoader")
struct TIFFLoaderTests {
    private func makeTIFF() throws -> Data {
        let width = 2
        let height = 1
        let bytes: [UInt8] = [255, 0, 0, 255, 0, 255, 0, 255]
        let provider = try #require(CGDataProvider(data: Data(bytes) as CFData))
        let image = try #require(
            CGImage(
                width: width,
                height: height,
                bitsPerComponent: 8,
                bitsPerPixel: 32,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.last.rawValue),
                provider: provider,
                decode: nil,
                shouldInterpolate: false,
                intent: .defaultIntent,
            )
        )
        let output = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(output, "public.tiff" as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        #expect(CGImageDestinationFinalize(destination))
        return output as Data
    }

    @Test("Parses TIFF pixels into RGBA data")
    func parse() throws {
        let data = try makeTIFF()
        let result = try TIFFLoader().parse(data)
        #expect(result.width == 2)
        #expect(result.height == 1)
        #expect(result.flipY == true)
        #expect(result.magFilter == LinearFilter)
        #expect(result.minFilter == LinearMipmapLinearFilter)
        let pixels = result.data?.toArray() ?? []
        #expect(pixels.count == 8)
        #expect(pixels[0] == 255)
        #expect(pixels[1] == 0)
        #expect(pixels[4] == 0)
        #expect(pixels[5] == 255)
    }

    @Test("Rejects invalid TIFF data")
    func invalid() {
        #expect(throws: (any Error).self) {
            _ = try TIFFLoader().parse(Data([1, 2, 3]))
        }
    }
}
