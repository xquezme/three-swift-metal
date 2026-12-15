import Metal
import Testing

@testable import ThreeSnapshotTesting

@MainActor
@Suite("MetalSnapshotCapture")
struct MetalSnapshotCaptureTests {
    private func requireDevice() throws -> MTLDevice {
        try #require(MTLCreateSystemDefaultDevice())
    }

    private func expectSolid(
        _ bitmap: SnapshotBitmap,
        r: UInt8,
        g: UInt8,
        b: UInt8,
        a: UInt8,
        width: Int,
        height: Int,
    ) {
        #expect(bitmap.width == width)
        #expect(bitmap.height == height)
        #expect(bitmap.pixels.count == width * height * 4)
        #expect(bitmap == SnapshotComparator.makeSolid(width: width, height: height, r: r, g: g, b: b, a: a))
    }

    @Test("clear pass captures pure red")
    func pureRed() throws {
        let device = try requireDevice()
        let bitmap = try MetalSnapshotCapture.captureClearColor(
            red: 1,
            green: 0,
            blue: 0,
            alpha: 1,
            width: 4,
            height: 3,
            device: device,
        )
        expectSolid(bitmap, r: 255, g: 0, b: 0, a: 255, width: 4, height: 3)
    }

    @Test("clear pass captures pure green")
    func pureGreen() throws {
        _ = try requireDevice()
        let bitmap = try MetalSnapshotCapture.captureClearColor(
            red: 0,
            green: 1,
            blue: 0,
            alpha: 1,
            width: 5,
            height: 2,
        )
        expectSolid(bitmap, r: 0, g: 255, b: 0, a: 255, width: 5, height: 2)
    }

    @Test("clear pass captures pure blue with BGRA to RGBA swizzle")
    func pureBlue() throws {
        let device = try requireDevice()
        let bitmap = try MetalSnapshotCapture.captureClearColor(
            red: 0,
            green: 0,
            blue: 1,
            alpha: 1,
            width: 3,
            height: 3,
            device: device,
        )
        expectSolid(bitmap, r: 0, g: 0, b: 255, a: 255, width: 3, height: 3)
    }

    @Test("capture preserves requested dimensions")
    func dimensions() throws {
        let device = try requireDevice()
        let bitmap = try MetalSnapshotCapture.captureClearColor(
            red: 0.5,
            green: 0.25,
            blue: 0.75,
            alpha: 1,
            width: 7,
            height: 5,
            device: device,
        )
        #expect(bitmap.width == 7)
        #expect(bitmap.height == 5)
        #expect(bitmap.pixels.count == 7 * 5 * 4)
    }

    @Test("bgra8Unorm_srgb clear maps unit channels exactly")
    func srgbUnitChannels() throws {
        let device = try requireDevice()
        let target = try MetalOffscreenTarget(width: 2, height: 2, device: device)
        #expect(target.pixelFormat == .bgra8Unorm_srgb)
        #expect(target.texture.pixelFormat == .bgra8Unorm_srgb)
        #expect(target.texture.usage.contains(.renderTarget))

        let descriptor = target.makeRenderPassDescriptor(
            clearColor: MetalClearColor(red: 0, green: 1, blue: 1, alpha: 1)
        )
        #expect(descriptor.colorAttachments[0]?.texture === target.texture)
        #expect(descriptor.colorAttachments[0]?.loadAction == .clear)

        try target.renderClearPass(clearColor: MetalClearColor(red: 0, green: 1, blue: 1, alpha: 1))
        let bitmap = try target.readPixels(from: target.texture)
        expectSolid(bitmap, r: 0, g: 255, b: 255, a: 255, width: 2, height: 2)
    }

    @Test("invalid dimensions and unsupported texture formats throw")
    func errorPaths() throws {
        let device = try requireDevice()

        #expect(throws: MetalSnapshotError.self) {
            _ = try MetalSnapshotCapture.captureClearColor(
                red: 1,
                green: 0,
                blue: 0,
                alpha: 1,
                width: 0,
                height: 4,
                device: device,
            )
        }

        do {
            _ = try MetalOffscreenTarget(width: 4, height: 0, device: device)
            Issue.record("expected textureCreationFailed")
        } catch let error as MetalSnapshotError {
            guard case .textureCreationFailed = error else {
                Issue.record("unexpected error: \(error)")
                return
            }
            #expect(error.description.contains("texture"))
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        let target = try MetalOffscreenTarget(width: 2, height: 2, device: device)
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .r8Unorm,
            width: 2,
            height: 2,
            mipmapped: false,
        )
        let unsupportedTexture = try #require(device.makeTexture(descriptor: descriptor))
        do {
            _ = try target.readPixels(from: unsupportedTexture)
            Issue.record("expected readbackFailed")
        } catch let error as MetalSnapshotError {
            guard case .readbackFailed = error else {
                Issue.record("unexpected error: \(error)")
                return
            }
            #expect(error.description.contains("readback"))
        } catch {
            Issue.record("unexpected error: \(error)")
        }

        #expect(MetalSnapshotError.noDevice.description.contains("no Metal device"))
        #expect(MetalSnapshotError.commandBufferFailed.description.contains("command buffer"))
    }
}
