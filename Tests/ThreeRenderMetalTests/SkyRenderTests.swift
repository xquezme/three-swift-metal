#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import CoreGraphics
    @testable import ThreeRenderMetal

    @MainActor
    private func makeSkyRenderer(width: Int = 96, height: Int = 96) throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
    }

    private func skyPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    @MainActor
    @Suite("Sky rendering")
    struct SkyRenderTests {
        @Test("Renders the Preetham sky dome with clouds and sun disc")
        func rendersSky() async throws {
            let renderer = try makeSkyRenderer()
            renderer.toneMapping = .acesFilmic
            renderer.toneMappingExposure = 0.5
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let sky = Sky()
            sky.scale.setScalar(10000)
            let material = sky.material as! ShaderMaterial
            material.uniforms["sunPosition"]?.value = Vector3(0.5, 0.4, -1)
            scene.add(sky)

            let camera = PerspectiveCamera(60, 1, 0.1, 20000)
            camera.position.set(0, 0, 0)
            camera.lookAt(0, 0.4, -1)
            renderer.render(scene, camera)
            if let error = renderer.lastShaderMaterialError {
                Issue.record("Sky shader error: \(error)")
            }
            let readback = try await renderer.readPixels()

            let zenith = skyPixel(readback, 48, 8)
            let horizon = skyPixel(readback, 48, 72)
            let zenithSum = Int(zenith[0]) + Int(zenith[1]) + Int(zenith[2])
            let horizonSum = Int(horizon[0]) + Int(horizon[1]) + Int(horizon[2])
            #expect(zenithSum > 40, "zenith \(zenith)")
            #expect(horizonSum > 40, "horizon \(horizon)")
            #expect(zenith[2] > zenith[0], "zenith \(zenith)")
            #expect(horizon[2] >= horizon[0], "horizon \(horizon)")
        }

        @Test("Uniform changes affect the rendered sky")
        func uniformChanges() async throws {
            let renderer = try makeSkyRenderer(width: 48, height: 48)
            renderer.toneMapping = .acesFilmic
            renderer.toneMappingExposure = 0.5
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            let sky = Sky()
            sky.scale.setScalar(10000)
            let material = sky.material as! ShaderMaterial
            material.uniforms["sunPosition"]?.value = Vector3(0.5, 0.4, -1)
            material.uniforms["cloudCoverage"]?.value = CGFloat(0)
            scene.add(sky)

            let camera = PerspectiveCamera(60, 1, 0.1, 20000)
            camera.position.set(0, 0, 0)
            camera.lookAt(0, 0.4, -1)
            renderer.render(scene, camera)
            let clear = try await renderer.readPixels()

            material.uniforms["cloudCoverage"]?.value = CGFloat(1)
            material.uniforms["cloudDensity"]?.value = CGFloat(1)
            material.uniforms["time"]?.value = CGFloat(20)
            renderer.render(scene, camera)
            let cloudy = try await renderer.readPixels()

            #expect(clear.pixels != cloudy.pixels)
        }
    }
#endif
