#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import ThreeTextures
    import CoreGraphics

    @MainActor
    private func makeEnvironmentTexture(red: UInt8, blue: UInt8, width: Int) -> DataTexture {
        let height = width / 2
        var data = [UInt8](repeating: 0, count: width * height * 4)
        for index in stride(from: 0, to: data.count, by: 4) {
            data[index] = red
            data[index + 2] = blue
            data[index + 3] = 255
        }
        let texture = DataTexture(
            TypedArray.uint8(data),
            width,
            height,
            RGBAFormat,
            UnsignedByteType,
            EquirectangularReflectionMapping,
        )
        texture.needsUpdate = true
        return texture
    }

    private func environmentNodePixel(_ readback: MetalReadback, x: Int, y: Int) -> [UInt8] {
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    /// Tests environment-map rendering, switching, and removal on the Metal renderer.
    @MainActor
    @Suite("EnvironmentNode")
    struct EnvironmentNodeTests {
        @Test("Standard and Physical materials follow each material's envMap")
        func materialEnvMapFollowsEachMaterial() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(offscreenWidth: 96, offscreenHeight: 32)
            let red = makeEnvironmentTexture(red: 255, blue: 0, width: 32)
            let blue = makeEnvironmentTexture(red: 0, blue: 255, width: 64)
            let geometry = SphereGeometry(0.8, 16, 8)
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let camera = OrthographicCamera(-3, 3, 1, -1, 0.1, 10)
            camera.position.z = 5

            let target = try MetalRenderTarget(width: 96, height: 32, pixelFormat: .rgba8Unorm)
            let environments = [red, blue, red]

            func makeMaterials(_ Material: (Texture?) -> MeshStandardMaterial) -> [MeshStandardMaterial] {
                environments.map(Material)
            }

            func checkColors(_ channels: [Int], materials: [MeshStandardMaterial]) async throws {
                scene.children.removeAll()
                for (index, material) in materials.enumerated() {
                    let mesh = Mesh(geometry, material)
                    mesh.position.x = CGFloat(index - 1) * 2
                    scene.add(mesh)
                }
                renderer.setRenderTarget(target)
                renderer.render(scene, camera)
                let readback = try await renderer.readRenderTargetPixelsAsync(target)
                for (index, channel) in channels.enumerated() {
                    let pixel = environmentNodePixel(readback, x: 16 + index * 32, y: 16)
                    #expect(pixel[channel] > 50 && pixel[2 - channel] < 5)
                }
            }

            let standard = makeMaterials { env in
                let material = MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 0.15, metalness: 1))
                material.envMap = env
                return material
            }
            try await checkColors([0, 2, 0], materials: standard)
            standard[2].envMap = blue
            try await checkColors([0, 2, 2], materials: standard)
            standard[2].envMap = red
            try await checkColors([0, 2, 0], materials: standard)
            standard[2].envMap = nil
            scene.children.removeAll()
            renderer.render(scene, camera)
            renderer.setRenderTarget(nil)

            let physical = makeMaterials { env in
                let material = MeshPhysicalMaterial(parameters: .init(color: 0xffffff, roughness: 0.15, metalness: 1))
                material.envMap = env
                return material
            }
            try await checkColors([0, 2, 0], materials: physical)
            renderer.setRenderTarget(nil)

            for material in standard + physical { material.dispose() }
            geometry.dispose()
            target.dispose()
            red.dispose()
            blue.dispose()
            renderer.dispose()
        }
    }
#endif
