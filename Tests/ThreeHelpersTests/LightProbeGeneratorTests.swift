import CoreGraphics
import Testing
import ThreeHelpers
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("LightProbeGenerator")
struct LightProbeGeneratorTests {
    @Test("Creates a light probe from six cube faces")
    func createsProbe() throws {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        var bytes = [UInt8](repeating: 200, count: 4)
        let context = CGContext(
            data: &bytes,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
        )
        let image = try #require(context?.makeImage())
        let source = ImageSource.cgImage(image)
        let texture = CubeTexture([source, source, source, source, source, source])
        let probe = try LightProbeGenerator.fromCubeTexture(texture)
        #expect(probe is LightProbe)
    }
}
