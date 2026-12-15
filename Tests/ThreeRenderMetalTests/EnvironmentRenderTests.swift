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
    @testable import ThreeRenderMetal

    @MainActor
    private func makeEnvironmentRenderer(width: Int = 96, height: Int = 96) throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
    }

    @MainActor
    private func makeSphereCamera(distance: CGFloat = 3.0) -> PerspectiveCamera {
        let camera = PerspectiveCamera(45, 1, 0.1, 100)
        camera.position.set(0, 0, distance)
        camera.lookAt(0, 0, 0)
        return camera
    }

    private func environmentPixel(_ readback: MetalReadback) -> [UInt8] {
        let offset = ((readback.height / 2) * readback.width + readback.width / 2) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    private func environmentLuminance(_ pixel: [UInt8]) -> Int {
        Int(pixel[0]) + Int(pixel[1]) + Int(pixel[2])
    }

    @MainActor
    private func renderStandardSphere(
        renderer: MetalRenderer,
        material: MeshStandardMaterial,
        environment: Texture? = nil,
        sceneEnvironment: Texture? = nil,
        environmentIntensity: CGFloat = 1,
    ) async throws -> MetalReadback {
        let scene = Scene()
        scene.background = Color(0, 0, 0)
        scene.environment = sceneEnvironment
        scene.environmentIntensity = environmentIntensity
        material.envMap = environment
        let sphere = Mesh(SphereGeometry(1, 48, 24), material)
        scene.add(sphere)
        renderer.render(scene, makeSphereCamera())
        return try await renderer.readPixels()
    }

    @MainActor
    @Suite("EnvironmentRendering")
    struct EnvironmentRenderTests {
        @Test("Scene environment lights Standard and not Basic")
        func sceneEnvironmentStandardNotBasic() async throws {
            let renderer = try makeEnvironmentRenderer()
            let environment = EnvironmentFixture.equirectTexture()

            let standard = MeshStandardMaterial(
                parameters: .init(
                    color: 0xffffff,
                    roughness: 0.5,
                    metalness: 0,
                )
            )
            let dark = try await renderStandardSphere(renderer: renderer, material: standard)
            let darkCenter = environmentPixel(dark)
            #expect(environmentLuminance(darkCenter) == 0)

            let lit = try await renderStandardSphere(
                renderer: renderer,
                material: standard,
                sceneEnvironment: environment,
            )
            let litCenter = environmentPixel(lit)
            #expect(environmentLuminance(litCenter) > 80)

            let basic = MeshBasicMaterial(parameters: .init(color: Color(0.3, 0.4, 0.5)))
            let basicScene = Scene()
            basicScene.background = Color(0, 0, 0)
            basicScene.add(Mesh(PlaneGeometry(4, 4), basic))
            let camera = OrthographicCamera(-1, 1, 1, -1, 0.1, 100)
            camera.position.set(0, 0, 5)
            renderer.render(basicScene, camera)
            let before = environmentPixel(try await renderer.readPixels())
            basicScene.environment = environment
            renderer.render(basicScene, camera)
            let after = environmentPixel(try await renderer.readPixels())
            #expect(before == after)
        }

        @Test("PMREM target can be assigned as scene environment")
        func pmremTargetAsEnvironment() async throws {
            let renderer = try makeEnvironmentRenderer()
            let generator = PMREMGenerator(renderer: renderer)
            let texture = EnvironmentFixture.equirectTexture()
            let target = try generator.fromEquirectangular(texture)
            let standard = MeshStandardMaterial(
                parameters: .init(
                    color: 0xffffff,
                    roughness: 0.4,
                    metalness: 0.2,
                )
            )
            let rendered = try await renderStandardSphere(
                renderer: renderer,
                material: standard,
                sceneEnvironment: target.texture,
            )
            #expect(environmentLuminance(environmentPixel(rendered)) > 80)
            generator.dispose()
            target.dispose()
        }

        @Test("Material envMap and envMapIntensity control reflection strength")
        func envMapIntensityScalesReflection() async throws {
            let renderer = try makeEnvironmentRenderer()
            let environment = EnvironmentFixture.equirectTexture(
                top: SIMD3(0.1, 0.2, 0.6),
                bottom: SIMD3(0.5, 0.1, 0.05),
                sun: SIMD3(0.9, 0.8, 0.6),
            )
            let material = MeshStandardMaterial(
                parameters: .init(
                    color: 0xffffff,
                    roughness: 0.5,
                    metalness: 1,
                )
            )
            material.envMapIntensity = 0.25
            let low = environmentPixel(
                try await renderStandardSphere(
                    renderer: renderer,
                    material: material,
                    environment: environment,
                )
            )
            material.envMapIntensity = 2.0
            let high = environmentPixel(
                try await renderStandardSphere(
                    renderer: renderer,
                    material: material,
                    environment: environment,
                )
            )
            #expect(environmentLuminance(high) > environmentLuminance(low) + 40)

            material.envMapIntensity = 1.0
            let atOne = environmentPixel(
                try await renderStandardSphere(
                    renderer: renderer,
                    material: material,
                    environment: environment,
                )
            )
            #expect(environmentLuminance(high) > environmentLuminance(atOne))
            #expect(environmentLuminance(atOne) > environmentLuminance(low))
        }

        @Test("Roughness selects different PMREM mip levels")
        func roughnessSelectsDifferentMips() async throws {
            let renderer = try makeEnvironmentRenderer()
            let environment = EnvironmentFixture.equirectTexture()
            let smooth = MeshStandardMaterial(
                parameters: .init(
                    color: 0xffffff,
                    roughness: 0.05,
                    metalness: 1,
                )
            )
            let rough = MeshStandardMaterial(
                parameters: .init(
                    color: 0xffffff,
                    roughness: 1.0,
                    metalness: 1,
                )
            )
            let smoothReadback = try await renderStandardSphere(
                renderer: renderer,
                material: smooth,
                environment: environment,
            )
            let roughReadback = try await renderStandardSphere(
                renderer: renderer,
                material: rough,
                environment: environment,
            )
            let smoothCenter = environmentPixel(smoothReadback)
            let roughCenter = environmentPixel(roughReadback)
            #expect(smoothCenter != roughCenter)
            #expect(environmentLuminance(smoothCenter) > environmentLuminance(roughCenter))
        }

        @Test("fromScene captures a scene into a usable environment")
        func fromSceneCapture() async throws {
            let renderer = try makeEnvironmentRenderer(width: 64, height: 64)
            let generator = PMREMGenerator(renderer: renderer)
            let envScene = Scene()
            envScene.background = Color(0.1, 0.2, 0.5)
            let glow = Mesh(
                SphereGeometry(0.8, 24, 12),
                MeshBasicMaterial(parameters: .init(color: Color(2.0, 1.2, 0.4))),
            )
            glow.position.set(1.5, 1.0, 1.5)
            envScene.add(glow)
            let target = try generator.fromScene(envScene, sigma: 0.04, near: 0.1, far: 50)
            #expect(target.texture.isPMREMTexture)
            #expect(target.mipLevelCount == 6)
            let standard = MeshStandardMaterial(
                parameters: .init(
                    color: 0xffffff,
                    roughness: 0.3,
                    metalness: 1.0,
                )
            )
            let rendered = try await renderStandardSphere(
                renderer: renderer,
                material: standard,
                sceneEnvironment: target.texture,
            )
            #expect(environmentLuminance(environmentPixel(rendered)) > 30)
            generator.dispose()
            target.dispose()
        }
    }
#endif
