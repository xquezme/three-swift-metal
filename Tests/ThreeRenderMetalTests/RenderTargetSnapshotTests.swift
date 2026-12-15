#if canImport(Metal)
    import Metal
    import Testing
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import ThreeSnapshotTesting

    @MainActor
    @Suite("RenderTargetSnapshots")
    struct RenderTargetSnapshotTests {
        @Test("Render target scene snapshot")
        func basicScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let target = try MetalRenderTarget(width: 1024, height: 1024, sampleCount: 4)
            let scene = Scene()
            scene.background = Color(0, 0.25, 0.5)

            let red = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            let box = Mesh(BoxGeometry(1, 1, 1), red)
            box.position.set(-0.9, 0, 0)
            box.rotation.y = 0.5
            box.rotation.x = 0.3

            let blue = MeshBasicMaterial(parameters: .init(color: 0x0000ff))
            let backBox = Mesh(BoxGeometry(1, 1, 1), blue)
            backBox.position.set(0.9, 0.2, -1.5)
            backBox.scale.set(1.2, 1.2, 1.2)

            scene.add(box, backBox)

            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0, 6)
            renderer.setRenderTarget(target)
            renderer.render(scene, camera)
            let readback = try renderer.readRenderTargetPixels()
            let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
            let store = SnapshotStore.standard(file: #filePath)
            try store.verify(
                bitmap,
                named: "render-target-scene",
                module: "ThreeRenderMetalTests",
                file: #filePath,
            )
        }
    }
#endif
