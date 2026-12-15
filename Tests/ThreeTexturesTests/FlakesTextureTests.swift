import CoreGraphics
import Testing
import ThreeTextures

@MainActor
@Suite("FlakesTexture")
struct FlakesTextureTests {
    @Test("Generates an image with the requested size")
    func generatesImage() {
        let flakes = FlakesTexture(width: 64, height: 32)
        #expect(flakes.width == 64)
        #expect(flakes.height == 32)
        #expect(flakes.canvas.cgImage?.width == 64)
        #expect(flakes.canvas.cgImage?.height == 32)
        let image = flakes.canvas.cgImage
        #expect(image != nil)
        var pixel = [UInt8](repeating: 0, count: 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let context = CGContext(
            data: &pixel,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
        )
        if let image, let context {
            context.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        #expect(pixel.contains { $0 != 0 })
    }
}
