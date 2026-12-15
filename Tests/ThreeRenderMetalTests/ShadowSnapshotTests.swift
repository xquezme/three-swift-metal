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
    @Suite("ShadowSnapshots")
    struct ShadowSnapshotTests {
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

        @Test("Shadow mapping scene snapshot")
        func shadowScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            renderer.shadowMap.enabled = true
            renderer.shadowMap.type = .pcf

            let scene = Scene()
            scene.background = Color(0.02, 0.03, 0.06)

            let floor = Mesh(
                PlaneGeometry(6, 6),
                MeshStandardMaterial(parameters: .init(color: 0x8090a8, roughness: 0.95, metalness: 0)),
            )
            floor.rotation.x = -CGFloat.pi / 2
            floor.position.y = -0.9
            floor.receiveShadow = true
            scene.add(floor)

            let cube = Mesh(
                BoxGeometry(1, 1, 1),
                MeshStandardMaterial(parameters: .init(color: 0xd94f2b, roughness: 0.65, metalness: 0)),
            )
            cube.position.set(-0.95, -0.35, 0.25)
            cube.rotation.set(0, 0.55, 0)
            cube.castShadow = true
            scene.add(cube)

            let sphere = Mesh(
                SphereGeometry(0.65, 32, 16),
                MeshLambertMaterial(parameters: .init(color: 0x2fa7a0)),
            )
            sphere.position.set(0.85, -0.25, -0.15)
            sphere.castShadow = true
            scene.add(sphere)

            let post = Mesh(
                BoxGeometry(0.35, 1.4, 0.35),
                MeshLambertMaterial(parameters: .init(color: 0xe0c060)),
            )
            post.position.set(0.25, -0.2, 1.15)
            post.rotation.y = 0.3
            post.castShadow = true
            scene.add(post)

            scene.add(AmbientLight(0xffffff, 0.18))
            scene.add(HemisphereLight(0x88bbff, 0x442200, 0.3))
            let key = DirectionalLight(0xfff2dc, 1.6)
            key.position.set(3, 4.5, 2.5)
            key.castShadow = true
            key.shadow.mapSize.set(512, 512)
            scene.add(key)

            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 1.15, 5.2)
            camera.lookAt(Vector3(0, -0.15, 0))
            renderer.render(scene, camera)
            try save(try await renderer.readPixels(), named: "shadow-lit-scene")
        }

        @Test("Point light shadow scene snapshot")
        func pointShadowScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            renderer.shadowMap.enabled = true
            renderer.shadowMap.type = .pcf

            let scene = Scene()
            scene.background = Color(0.02, 0.025, 0.04)

            let floor = Mesh(
                PlaneGeometry(7, 7),
                MeshStandardMaterial(parameters: .init(color: 0x8b93a6, roughness: 0.95, metalness: 0)),
            )
            floor.rotation.x = -CGFloat.pi / 2
            floor.position.y = -0.95
            floor.receiveShadow = true
            scene.add(floor)

            let cube = Mesh(
                BoxGeometry(1.0, 1.0, 1.0),
                MeshStandardMaterial(parameters: .init(color: 0xd94f2b, roughness: 0.65, metalness: 0)),
            )
            cube.position.set(-0.85, -0.35, 0.15)
            cube.rotation.set(0, 0.55, 0)
            cube.castShadow = true
            scene.add(cube)

            let sphere = Mesh(
                SphereGeometry(0.62, 32, 16),
                MeshLambertMaterial(parameters: .init(color: 0x2fa7a0)),
            )
            sphere.position.set(0.8, -0.3, -0.1)
            sphere.castShadow = true
            scene.add(sphere)

            let post = Mesh(
                BoxGeometry(0.32, 1.25, 0.32),
                MeshLambertMaterial(parameters: .init(color: 0xe0c060)),
            )
            post.position.set(0.15, -0.3, 1.1)
            post.rotation.y = 0.3
            post.castShadow = true
            scene.add(post)

            scene.add(AmbientLight(0xffffff, 0.08))
            scene.add(HemisphereLight(0x88bbff, 0x442200, 0.22))
            let light = PointLight(0xffd8a8, 22, 0, 2)
            light.position.set(0.35, 1.9, 2.0)
            light.castShadow = true
            light.shadow.mapSize.set(512, 512)
            scene.add(light)

            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 1.35, 5.3)
            camera.lookAt(Vector3(0, -0.15, 0))
            renderer.render(scene, camera)
            try save(try await renderer.readPixels(), named: "point-shadow-lit-scene")
        }
    }
#endif
