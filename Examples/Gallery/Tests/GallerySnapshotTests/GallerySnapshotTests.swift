import GalleryCore
import Metal
import Testing
import ThreeSnapshotTesting
import ThreeSwift

@MainActor
@Suite("Gallery snapshots", .serialized)
struct GallerySnapshotTests {
    @Test(arguments: GalleryExample.allCases)
    func snapshot(_ example: GalleryExample) async throws {
        if let only = ProcessInfo.processInfo.environment["GALLERY_ONLY"], example.rawValue != only { return }
        _ = try #require(MTLCreateSystemDefaultDevice())
        let galleryScene = try await GalleryExamples.make(example)
        let renderer = try MetalRenderer(offscreenWidth: 800, offscreenHeight: 500, parameters: .init(antialias: true))
        galleryScene.configure?(renderer)
        let time = 1.0
        galleryScene.animate?(renderer, time)
        if let render = galleryScene.render {
            render(renderer, galleryScene.scene, galleryScene.camera, time)
        } else {
            renderer.render(galleryScene.scene, galleryScene.camera)
        }
        let readback = try await renderer.readPixels()
        let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
        let store = SnapshotStore.standard(file: #filePath)
        try store.verify(
            bitmap,
            named: example.rawValue,
            module: "GallerySnapshotTests",
            file: #filePath,
            tolerance: SnapshotTolerance(),
        )
    }
}
