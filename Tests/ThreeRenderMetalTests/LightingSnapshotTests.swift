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
    @Suite("LightingSnapshots")
    struct LightingSnapshotTests {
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

        private func lookAtCamera(position: Vector3, target: Vector3) -> PerspectiveCamera {
            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.copy(position)
            camera.lookAt(target)
            return camera
        }

        @Test("Lambert lighting scene snapshot")
        func lambertScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0.02, 0.03, 0.06)

            let floor = Mesh(
                PlaneGeometry(6, 6),
                MeshLambertMaterial(parameters: .init(color: 0x607080)),
            )
            floor.rotation.x = -CGFloat.pi / 2
            floor.position.y = -0.9
            scene.add(floor)

            let cube = Mesh(
                BoxGeometry(1, 1, 1),
                MeshLambertMaterial(parameters: .init(color: 0xd94f2b)),
            )
            cube.position.set(-1.05, 0.05, 0.1)
            cube.rotation.set(0.25, 0.6, 0)
            cube.scale.set(0.9, 0.9, 0.9)

            let sphere = Mesh(
                SphereGeometry(0.8, 32, 16),
                MeshLambertMaterial(parameters: .init(color: 0x2fa7a0)),
            )
            sphere.position.set(0.95, 0.05, -0.2)

            scene.add(cube, sphere)
            scene.add(AmbientLight(0xffffff, 0.2))
            scene.add(HemisphereLight(0x88bbff, 0x442200, 0.35))
            let key = DirectionalLight(0xfff4e0, 1.4)
            key.position.set(3, 4, 3)
            scene.add(key)
            let fill = PointLight(0xff5522, 8, 12, 2)
            fill.position.set(-2, -0.5, 2)
            scene.add(fill)

            renderer.render(scene, lookAtCamera(position: Vector3(0, 1.1, 5), target: Vector3(0, -0.1, 0)))
            try save(try await renderer.readPixels(), named: "lambert-lit-scene")
        }

        @Test("Phong and Standard lighting scene snapshot")
        func phongStandardScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0.01, 0.01, 0.02)

            let floor = Mesh(
                PlaneGeometry(6, 6),
                MeshStandardMaterial(parameters: .init(color: 0x404050, roughness: 0.9, metalness: 0)),
            )
            floor.rotation.x = -CGFloat.pi / 2
            floor.position.y = -1.0
            scene.add(floor)

            let phongSphere = Mesh(
                SphereGeometry(0.8, 32, 16),
                MeshPhongMaterial(
                    parameters: .init(color: 0xc03040, specular: 0xffffff, shininess: 60)
                ),
            )
            phongSphere.position.set(-1.05, 0.0, 0.0)

            let metalSphere = Mesh(
                SphereGeometry(0.8, 32, 16),
                MeshStandardMaterial(parameters: .init(color: 0xdfe4ea, roughness: 0.3, metalness: 1)),
            )
            metalSphere.position.set(0.95, 0.02, -0.15)

            let cube = Mesh(
                BoxGeometry(0.75, 0.75, 0.75),
                MeshStandardMaterial(parameters: .init(color: 0x30a060, roughness: 0.55, metalness: 0)),
            )
            cube.position.set(0.05, -0.58, 0.85)
            cube.rotation.y = 0.5

            scene.add(phongSphere, metalSphere, cube)
            scene.add(AmbientLight(0xffffff, 0.15))
            let key = DirectionalLight(0xffffff, 2)
            key.position.set(2, 3, 4)
            scene.add(key)
            let rim = PointLight(0x88aaff, 10, 15, 2)
            rim.position.set(-2.5, 1, 3)
            scene.add(rim)

            renderer.render(scene, lookAtCamera(position: Vector3(0, 0.9, 5.4), target: Vector3(0, -0.15, 0)))
            try save(try await renderer.readPixels(), named: "phong-standard-scene")
        }
    }
#endif
