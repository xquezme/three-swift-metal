#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import ThreeSnapshotTesting
    import ThreeTextures
    import CoreGraphics

    @MainActor
    private func snapshotTexture(
        width: Int,
        height: Int,
        colorSpace: ColorSpace = SRGBColorSpace,
        pixel: (Int, Int) -> (UInt8, UInt8, UInt8, UInt8),
    ) -> Texture {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                let color = pixel(x, y)
                bytes.append(contentsOf: [color.0, color.1, color.2, color.3])
            }
        }
        let texture = Texture(.data(Data(bytes), width: width, height: height))
        texture.colorSpace = colorSpace
        texture.magFilter = .nearest
        texture.minFilter = .nearest
        return texture
    }

    @MainActor
    private func snapshotMatcapTexture() -> Texture {
        let size = 16
        return snapshotTexture(width: size, height: size) { x, y in
            let fx = (CGFloat(x) + 0.5) / CGFloat(size) - 0.5
            let fy = (CGFloat(y) + 0.5) / CGFloat(size) - 0.5
            let radius = min(1, sqrt(fx * fx + fy * fy) * 2)
            let highlight = max(0, 1 - radius)
            let red = UInt8(min(255, 40 + highlight * 220))
            let green = UInt8(min(255, 70 + highlight * 180))
            let blue = UInt8(min(255, 120 + highlight * 135))
            return (red, green, blue, 255)
        }
    }

    @MainActor
    @Suite("MaterialSnapshots")
    struct MaterialSnapshotTests {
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

        @Test("Normal, matcap, and toon materials scene snapshot")
        func surfaceMaterialsScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0.02, 0.03, 0.05)

            let normal = Mesh(
                SphereGeometry(0.78, 28, 16),
                MeshNormalMaterial(),
            )
            normal.position.set(-1.35, 0.1, 0)

            let matcapMaterial = MeshMatcapMaterial(parameters: .init(color: 0xffffff))
            matcapMaterial.matcap = snapshotMatcapTexture()
            let matcap = Mesh(SphereGeometry(0.78, 28, 16), matcapMaterial)
            matcap.position.set(0.05, 0.1, -0.15)

            let toonMaterial = MeshToonMaterial(parameters: .init(color: 0x4fb7c9))
            toonMaterial.gradientMap = snapshotTexture(width: 4, height: 1) { x, _ in
                let steps: [UInt8] = [0, 70, 160, 255]
                let value = steps[min(x, 3)]
                return (value, value, value, 255)
            }
            let toon = Mesh(SphereGeometry(0.78, 28, 16), toonMaterial)
            toon.position.set(1.4, 0.1, 0.05)

            for mesh in [normal, matcap, toon] {
                mesh.rotation.y = 0.35
            }
            scene.add(normal, matcap, toon)
            scene.add(AmbientLight(0xffffff, 0.22))
            let key = DirectionalLight(0xfff1de, 1.6)
            key.position.set(3, 4, 4)
            scene.add(key)

            renderer.render(scene, lookAtCamera(position: Vector3(0, 0.55, 5.2), target: Vector3(0, 0.05, 0)))
            try save(try await renderer.readPixels(), named: "surface-materials-scene")
        }

        @Test("Shadow material, dashed line, and wireframe scene snapshot")
        func shadowDashedWireframeScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            renderer.shadowMap.enabled = true
            renderer.shadowMap.type = .pcfSoft
            let scene = Scene()
            scene.background = Color(0.55, 0.68, 0.78)

            let groundMaterial = ShadowMaterial()
            groundMaterial.color = Color(0.05, 0.05, 0.12)
            groundMaterial.opacity = 0.75
            let ground = Mesh(PlaneGeometry(6, 6), groundMaterial)
            ground.rotation.x = -CGFloat.pi / 2
            ground.position.y = -0.9
            ground.receiveShadow = true
            scene.add(ground)

            let cube = Mesh(
                BoxGeometry(1, 1, 1),
                MeshLambertMaterial(parameters: .init(color: 0xd06a3a)),
            )
            cube.position.set(-0.2, -0.2, 0)
            cube.rotation.set(0.25, 0.65, 0)
            cube.castShadow = true
            scene.add(cube)

            let wireMaterial = MeshBasicMaterial(parameters: .init(color: 0x18202a, wireframe: true))
            let wireSphere = Mesh(SphereGeometry(0.65, 10, 6), wireMaterial)
            wireSphere.position.set(1.15, -0.1, -0.4)
            scene.add(wireSphere)

            let lineGeometry = BufferGeometry()
            lineGeometry.setAttribute(
                "position",
                Float32BufferAttribute([-2.2, 0.2, 1.4, 2.2, 0.2, 1.4], 3),
            )
            let dashedMaterial = LineDashedMaterial()
            dashedMaterial.color = Color(1, 0.85, 0.2)
            dashedMaterial.dashSize = 0.35
            dashedMaterial.gapSize = 0.25
            dashedMaterial.scale = 1
            scene.add(Line(lineGeometry, dashedMaterial))

            let light = DirectionalLight(0xfff4e0, 1.3)
            light.position.set(3.5, 4, 3)
            light.castShadow = true
            scene.add(light)

            let camera = lookAtCamera(position: Vector3(0, 2.2, 5.2), target: Vector3(0, -0.35, 0))
            renderer.render(scene, camera)
            try save(try await renderer.readPixels(), named: "shadow-dashed-wireframe-scene")
        }

        @Test("Physical clearcoat and transmission materials scene snapshot")
        func physicalMaterialsScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0.05, 0.08, 0.12)

            let floor = Mesh(
                PlaneGeometry(6, 6),
                MeshStandardMaterial(parameters: .init(color: 0x3a4254, roughness: 0.85, metalness: 0)),
            )
            floor.rotation.x = -CGFloat.pi / 2
            floor.position.y = -0.95
            scene.add(floor)

            let clearcoatMaterial = MeshPhysicalMaterial(
                parameters: .init(color: 0x8a1f2c, roughness: 0.65, metalness: 0)
            )
            clearcoatMaterial.clearcoat = 1
            clearcoatMaterial.clearcoatRoughness = 0.06
            let coated = Mesh(SphereGeometry(0.8, 32, 16), clearcoatMaterial)
            coated.position.set(-1.05, 0.0, 0)

            let glassMaterial = MeshPhysicalMaterial(
                parameters: .init(color: 0xbfe7ff, roughness: 0.15, metalness: 0)
            )
            glassMaterial.transmission = 1
            glassMaterial.thickness = 0.8
            glassMaterial.attenuationDistance = 1.5
            glassMaterial.attenuationColor = Color(0.55, 0.85, 1.0)
            let glass = Mesh(SphereGeometry(0.82, 32, 16), glassMaterial)
            glass.position.set(0.95, 0.02, -0.2)

            let backdropMaterial = MeshStandardMaterial(
                parameters: .init(color: 0xffffff, roughness: 0.9, metalness: 0)
            )
            backdropMaterial.map = snapshotTexture(width: 4, height: 4) { x, y in
                if (x < 2) == (y < 2) {
                    return (210, 150, 80, 255)
                }
                return (70, 110, 170, 255)
            }
            let backdrop = Mesh(PlaneGeometry(2.4, 2.4), backdropMaterial)
            backdrop.position.set(0.95, 0.05, -1.4)

            scene.add(coated, backdrop, glass)
            scene.add(AmbientLight(0xffffff, 0.12))
            let key = DirectionalLight(0xffffff, 2.1)
            key.position.set(2.5, 3.5, 4)
            scene.add(key)
            let rim = PointLight(0x88aaff, 10, 15, 2)
            rim.position.set(-2.4, 1.2, 3)
            scene.add(rim)

            renderer.render(scene, lookAtCamera(position: Vector3(0, 0.9, 5.3), target: Vector3(0, -0.1, 0)))
            try save(try await renderer.readPixels(), named: "physical-materials-scene")
        }
    }
#endif
