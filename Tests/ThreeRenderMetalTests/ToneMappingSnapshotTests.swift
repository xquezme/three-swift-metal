#if canImport(Metal)
    import Metal
    import Testing
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import ThreeSnapshotTesting
    import CoreGraphics

    @MainActor
    @Suite("ToneMappingSnapshots")
    struct ToneMappingSnapshotTests {
        private func save(_ readback: MetalReadback, named name: String) throws {
            let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
            let store = SnapshotStore.standard(file: #filePath)
            try store.verify(
                bitmap,
                named: name,
                module: "ThreeRenderMetalTests",
                file: #filePath,
            )
        }

        private func makeScene() -> (Scene, PerspectiveCamera) {
            let scene = Scene()
            scene.background = Color(0.01, 0.015, 0.03)

            let floor = Mesh(
                PlaneGeometry(7, 7),
                MeshStandardMaterial(parameters: .init(color: 0x4c5560, roughness: 0.8, metalness: 0)),
            )
            floor.rotation.x = -CGFloat.pi / 2
            floor.position.y = -1.0
            scene.add(floor)

            let warm = Mesh(
                SphereGeometry(0.85, 40, 20),
                MeshStandardMaterial(parameters: .init(color: 0xe9d8c2, roughness: 0.35, metalness: 0.1)),
            )
            warm.position.set(-1.2, 0.0, 0.2)
            scene.add(warm)

            let metal = Mesh(
                SphereGeometry(0.85, 40, 20),
                MeshStandardMaterial(parameters: .init(color: 0xd9e2ec, roughness: 0.2, metalness: 1.0)),
            )
            metal.position.set(1.15, 0.05, -0.2)
            scene.add(metal)

            let emissive = Mesh(
                BoxGeometry(0.9, 0.9, 0.9),
                MeshStandardMaterial(
                    parameters: .init(
                        color: 0x18202a,
                        emissive: Color(1.6, 0.45, 0.15),
                        emissiveIntensity: 1.0,
                    )
                ),
            )
            emissive.position.set(0.05, -0.48, 1.1)
            emissive.rotation.y = 0.55
            emissive.rotation.x = 0.15
            scene.add(emissive)

            let strip = Mesh(
                PlaneGeometry(0.8, 5),
                MeshBasicMaterial(parameters: .init(color: Color(0.1, 0.45, 0.85))),
            )
            strip.position.set(-2.4, 0.8, -2.6)
            strip.rotation.y = 0.45
            scene.add(strip)

            scene.add(AmbientLight(0xffffff, 0.15))
            let key = DirectionalLight(0xfff0dd, 3.2)
            key.position.set(2.5, 4.0, 3.5)
            scene.add(key)
            let rim = DirectionalLight(0x88aaff, 1.8)
            rim.position.set(-3.0, 1.5, -2.5)
            scene.add(rim)

            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 1.0, 5.6)
            camera.lookAt(0, -0.15, 0)
            return (scene, camera)
        }

        @Test("ACES Filmic tone mapping scene snapshot")
        func acesScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            renderer.toneMapping = ACESFilmicToneMapping
            renderer.toneMappingExposure = 1.2
            let (scene, camera) = makeScene()
            renderer.render(scene, camera)
            try save(try await renderer.readPixels(), named: "aces-tonemapped-scene")
        }

        @Test("AgX tone mapping scene snapshot")
        func agxScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            renderer.toneMapping = AgXToneMapping
            renderer.toneMappingExposure = 1.0
            let (scene, camera) = makeScene()
            renderer.render(scene, camera)
            try save(try await renderer.readPixels(), named: "agx-tonemapped-scene")
        }
    }
#endif
