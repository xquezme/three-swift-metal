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
    private func makeRenderer(width: Int = 128, height: Int = 128) throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
    }

    @MainActor
    private func shadowTestCamera(
        left: CGFloat = -2,
        right: CGFloat = 2,
        top: CGFloat = 2,
        bottom: CGFloat = -2,
    ) -> OrthographicCamera {
        let camera = OrthographicCamera(left, right, top, bottom, 0.1, 100)
        camera.position.set(0, 0, 6)
        return camera
    }

    private func shadowPixel(_ readback: MetalReadback, worldX: CGFloat, worldY: CGFloat) -> [UInt8] {
        let x = Int(((worldX + 2) / 4 * CGFloat(readback.width)).rounded())
        let y = Int(((2 - worldY) / 4 * CGFloat(readback.height)).rounded())
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    private func srgb(_ linear: CGFloat) -> Int {
        Int((LinearToSRGB(max(0, min(1, linear))) * 255).rounded())
    }

    @MainActor
    private func directionalShadowScene(
        enableShadows: Bool = true,
        castShadow: Bool = true,
        receiveShadow: Bool = true,
        materialLambert: Bool = true,
    ) throws -> (MetalRenderer, Scene, DirectionalLight, Mesh, Mesh) {
        let renderer = try makeRenderer()
        renderer.shadowMap.enabled = enableShadows
        let scene = Scene()
        scene.background = Color(0, 0, 1)
        let planeMaterial: Material =
            materialLambert
            ? MeshLambertMaterial(parameters: .init(color: 0xffffff))
            : MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 1, metalness: 0))
        let plane = Mesh(PlaneGeometry(4, 4), planeMaterial)
        plane.receiveShadow = receiveShadow
        scene.add(plane)
        let cube = Mesh(
            BoxGeometry(1, 1, 1),
            MeshLambertMaterial(parameters: .init(color: 0xffffff)),
        )
        cube.position.set(0.8, 0.8, 1.5)
        cube.castShadow = castShadow
        scene.add(cube)
        let light = DirectionalLight(0xffffff, 1)
        light.position.set(2, 3, 4)
        light.castShadow = true
        scene.add(light)
        return (renderer, scene, light, plane, cube)
    }

    @MainActor
    private func spotShadowScene(
        enableShadows: Bool = true,
        castShadow: Bool = true,
    ) throws -> (MetalRenderer, Scene, SpotLight, Mesh) {
        let renderer = try makeRenderer()
        renderer.shadowMap.enabled = enableShadows
        let scene = Scene()
        scene.background = Color(0, 0, 1)
        let plane = Mesh(
            PlaneGeometry(4, 4),
            MeshLambertMaterial(parameters: .init(color: 0xffffff)),
        )
        plane.receiveShadow = true
        scene.add(plane)
        let cube = Mesh(
            BoxGeometry(0.5, 0.5, 0.5),
            MeshLambertMaterial(parameters: .init(color: 0xffffff)),
        )
        cube.position.set(0.5, 0, 2)
        cube.castShadow = castShadow
        scene.add(cube)
        let light = SpotLight(0xffffff, 25, 0, 0.2, 0, 2)
        light.position.set(0, 0, 5)
        light.castShadow = true
        scene.add(light)
        return (renderer, scene, light, cube)
    }

    @MainActor
    private func pointShadowScene(
        enableShadows: Bool = true,
        lightCastShadow: Bool = true,
        castShadow: Bool = true,
        receiveShadow: Bool = true,
        material: Material? = nil,
    ) throws -> (MetalRenderer, Scene, PointLight, Mesh, Mesh) {
        let renderer = try makeRenderer()
        renderer.shadowMap.enabled = enableShadows
        let scene = Scene()
        scene.background = Color(0, 0, 1)
        let plane = Mesh(
            PlaneGeometry(4, 4),
            material ?? MeshLambertMaterial(parameters: .init(color: 0xffffff)),
        )
        plane.receiveShadow = receiveShadow
        scene.add(plane)
        let cube = Mesh(
            BoxGeometry(0.6, 0.6, 0.6),
            MeshLambertMaterial(parameters: .init(color: 0xffffff)),
        )
        cube.position.set(0.5, 0, 2)
        cube.castShadow = castShadow
        scene.add(cube)
        let light = PointLight(0xffffff, 25, 0, 2)
        light.position.set(0, 0, 5)
        light.castShadow = lightCastShadow
        scene.add(light)
        return (renderer, scene, light, plane, cube)
    }

    @MainActor
    @Suite("ShadowMap")
    struct ShadowMapTests {
        @Test("Renderer shadow map configuration mirrors Three.js defaults")
        func configurationDefaults() throws {
            let config = ShadowMapConfig()
            #expect(config.enabled == false)
            #expect(config.type == .pcf)
            #expect(config.autoUpdate == true)
            #expect(config.needsUpdate == false)
            #expect(MetalRenderer.Parameters().shadowMapEnabled == false)
            #expect(ShadowMapType.basic.rawValue == 0)
            #expect(ShadowMapType.pcf.rawValue == 1)
            #expect(ShadowMapType.pcfSoft.rawValue == 2)

            let renderer = try MetalRenderer(
                offscreenWidth: 4,
                offscreenHeight: 4,
                parameters: MetalRenderer.Parameters(shadowMapEnabled: true),
            )
            #expect(renderer.shadowMap.enabled)
        }

        @Test("Shadow uniform mirrors match the MSL layout")
        func shadowUniformLayout() {
            #expect(GPUUniformPacker.bytes(of: ThreeShadowSlot()).count == 96)
            #expect(GPUUniformPacker.bytes(of: ThreeShadowUniforms()).count == 768)
            let offsets: [(String, Int)] = [
                ("matrix", 0),
                ("params", 64),
                ("texelSize", 80),
            ]
            for (name, expected) in offsets {
                #expect(GPUUniformPacker.fieldOffsets(of: ThreeShadowSlot())[name] == expected, "\(name)")
            }
            let uniformOffsets: [(String, Int)] = [
                ("directional", 0),
                ("spot", 384),
            ]
            for (name, expected) in uniformOffsets {
                #expect(GPUUniformPacker.fieldOffsets(of: ThreeShadowUniforms())[name] == expected, "\(name)")
            }
        }

        @Test("Point shadow uniform mirrors match the MSL layout")
        func pointShadowUniformLayout() {
            #expect(GPUUniformPacker.bytes(of: ThreePointShadowSlot()).count == 48)
            #expect(GPUUniformPacker.bytes(of: ThreePointShadowUniforms()).count == 192)
            let offsets: [(String, Int)] = [
                ("lightPosition", 0),
                ("params", 16),
                ("texelSize", 32),
            ]
            for (name, expected) in offsets {
                #expect(GPUUniformPacker.fieldOffsets(of: ThreePointShadowSlot())[name] == expected, "\(name)")
            }
            var uniforms = ThreePointShadowUniforms()
            var slots: [ThreePointShadowSlot] = []
            var slot = ThreePointShadowSlot()
            slot.lightPosition = SIMD4<Double>(1, 2, 3, 1)
            slot.params = SIMD4<Double>(0.1, 0.2, 0.3, 0.4)
            slot.texelSize = SIMD4<Double>(0.5, 0.6, 0.7, 0.8)
            slots.append(slot)
            uniforms.setPoint(slots)
            #expect(uniforms.point.0.lightPosition == slot.lightPosition)
            #expect(uniforms.point.1.params == .zero)
        }

        @Test("Directional light casts a shadow onto a receiving plane")
        func directionalShadow() async throws {
            let (renderer, scene, light, _, _) = try directionalShadowScene()
            renderer.render(scene, shadowTestCamera())
            let readback = try await renderer.readPixels()
            let shadowed = shadowPixel(readback, worldX: -0.15, worldY: 0.15)
            let lit = shadowPixel(readback, worldX: -1.0, worldY: 1.0)
            #expect(lit[0] > 100)
            #expect(shadowed[0] < 30)
            #expect(Int(lit[0]) > Int(shadowed[0]) + 60)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light)?.width == 512)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light)?.height == 512)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)
        }

        @Test("Standard material receives directional light shadows")
        func standardMaterialShadow() async throws {
            let (renderer, scene, _, _, _) = try directionalShadowScene(materialLambert: false)
            renderer.render(scene, shadowTestCamera())
            let readback = try await renderer.readPixels()
            let shadowed = shadowPixel(readback, worldX: -0.15, worldY: 0.15)
            let lit = shadowPixel(readback, worldX: -1.0, worldY: 1.0)
            #expect(lit[0] > 100)
            #expect(shadowed[0] < 30)
        }

        @Test("Disabled shadow maps leave the scene lit")
        func shadowsDisabled() async throws {
            let (renderer, scene, _, _, _) = try directionalShadowScene(enableShadows: false)
            renderer.render(scene, shadowTestCamera())
            let shadowed = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(shadowed[0] > 100)
        }

        @Test("Casters without castShadow do not darken receivers")
        func casterFlagDisabled() async throws {
            let (renderer, scene, _, _, _) = try directionalShadowScene(castShadow: false)
            renderer.render(scene, shadowTestCamera())
            let shadowed = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(shadowed[0] > 100)
        }

        @Test("Lights without castShadow skip shadow map rendering")
        func lightCastShadowDisabled() async throws {
            let (renderer, scene, light, _, _) = try directionalShadowScene()
            light.castShadow = false
            renderer.render(scene, shadowTestCamera())
            let pixel = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(pixel[0] > 100)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light) == nil)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)
        }

        @Test("Receivers without receiveShadow ignore shadow maps")
        func receiverFlagDisabled() async throws {
            let (renderer, scene, _, _, _) = try directionalShadowScene(receiveShadow: false)
            renderer.render(scene, shadowTestCamera())
            let shadowed = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(shadowed[0] > 100)
        }

        @Test("Spot light casts a shadow inside its cone")
        func spotLightShadow() async throws {
            let (renderer, scene, light, cube) = try spotShadowScene()
            renderer.render(scene, shadowTestCamera())
            let readback = try await renderer.readPixels()
            let shadowed = shadowPixel(readback, worldX: 0.9, worldY: 0)
            let lit = shadowPixel(readback, worldX: -0.5, worldY: 0)
            #expect(lit[0] > 100)
            #expect(shadowed[0] < 30)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light)?.width == 512)

            cube.castShadow = false
            renderer.render(scene, shadowTestCamera())
            let unshadowed = shadowPixel(try await renderer.readPixels(), worldX: 0.9, worldY: 0)
            #expect(unshadowed[0] > 100)

            cube.castShadow = true
            renderer.shadowMap.enabled = false
            renderer.render(scene, shadowTestCamera())
            let disabled = shadowPixel(try await renderer.readPixels(), worldX: 0.9, worldY: 0)
            #expect(disabled[0] > 100)
        }

        @Test("Shadow factor leaves ambient lighting untouched")
        func ambientUnaffected() async throws {
            let (renderer, scene, light, _, _) = try directionalShadowScene()
            scene.add(AmbientLight(0xffffff, .pi * 0.25))
            renderer.render(scene, shadowTestCamera())
            let shadowedWithAmbient = shadowPixel(
                try await renderer.readPixels(),
                worldX: -0.15,
                worldY: 0.15,
            )
            #expect(abs(Int(shadowedWithAmbient[0]) - srgb(0.25)) <= 3)

            light.intensity = 0
            renderer.render(scene, shadowTestCamera())
            let ambientOnly = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(abs(Int(ambientOnly[0]) - Int(shadowedWithAmbient[0])) <= 2)
            #expect(abs(Int(ambientOnly[0]) - srgb(0.25)) <= 3)
        }

        @Test("Multiple shadow-casting lights keep per-light shadow flags")
        func multipleLights() async throws {
            let (renderer, scene, _, _, _) = try directionalShadowScene()
            let second = DirectionalLight(0xffffff, 0.5)
            second.position.set(2, 3, 4)
            second.castShadow = true
            let first = scene.children.compactMap { $0 as? DirectionalLight }.first!
            first.intensity = 0.5
            scene.add(second)

            renderer.render(scene, shadowTestCamera())
            let bothShadow = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            let lit = shadowPixel(try await renderer.readPixels(), worldX: -1.0, worldY: 1.0)
            #expect(bothShadow[0] < 30)
            #expect(lit[0] > 100)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 2)

            second.castShadow = false
            renderer.render(scene, shadowTestCamera())
            let singleShadow = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(singleShadow[0] > bothShadow[0] + 40)
            #expect(singleShadow[0] < lit[0])
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)
        }

        @Test("Point light casts a cube shadow onto a receiving plane")
        func pointLightShadow() async throws {
            let renderer = try makeRenderer()
            renderer.shadowMap.enabled = true
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let plane = Mesh(
                PlaneGeometry(4, 4),
                MeshLambertMaterial(parameters: .init(color: 0xffffff)),
            )
            plane.receiveShadow = true
            scene.add(plane)
            let cube = Mesh(
                BoxGeometry(0.6, 0.6, 0.6),
                MeshLambertMaterial(parameters: .init(color: 0xffffff)),
            )
            cube.position.set(0.5, 0, 2)
            cube.castShadow = true
            scene.add(cube)
            let light = PointLight(0xffffff, 25, 0, 2)
            light.position.set(0, 0, 5)
            light.castShadow = true
            scene.add(light)

            renderer.render(scene, shadowTestCamera())
            let readback = try await renderer.readPixels()
            let shadowed = shadowPixel(readback, worldX: 0.85, worldY: 0)
            let lit = shadowPixel(readback, worldX: -0.6, worldY: 0)
            #expect(lit[0] > 100)
            #expect(shadowed[0] < 30)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light)?.width == 512)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light)?.height == 512)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)
        }

        @Test("Point light castShadow can be toggled off and on after caching")
        func pointShadowCastShadowToggle() async throws {
            let (renderer, scene, light, _, _) = try pointShadowScene()
            renderer.render(scene, shadowTestCamera())
            #expect(shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)[0] < 30)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)

            light.castShadow = false
            renderer.render(scene, shadowTestCamera())
            #expect(shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)[0] > 100)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)

            light.castShadow = true
            renderer.render(scene, shadowTestCamera())
            #expect(shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)[0] < 30)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)
        }

        @Test("MSAA render targets preserve point shadow rendering")
        func pointShadowMSAA() async throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            guard device.supportsTextureSampleCount(4) else { return }
            let (renderer, scene, _, _, _) = try pointShadowScene()
            let target = try MetalRenderTarget(width: 128, height: 128, sampleCount: 4)
            renderer.setRenderTarget(target)
            renderer.render(scene, shadowTestCamera())
            let readback = try renderer.readRenderTargetPixels()
            #expect(shadowPixel(readback, worldX: 0.85, worldY: 0)[0] < 30)
            #expect(shadowPixel(readback, worldX: -0.6, worldY: 0)[0] > 100)
        }

        @Test("Point light shadows affect Lambert, Phong, and Standard materials")
        func pointShadowMaterials() async throws {
            let materials: [Material] = [
                MeshPhongMaterial(parameters: .init(color: 0xffffff)),
                MeshStandardMaterial(parameters: .init(color: 0xffffff, roughness: 1, metalness: 0)),
            ]
            for material in materials {
                let (renderer, scene, _, _, _) = try pointShadowScene(material: material)
                renderer.render(scene, shadowTestCamera())
                let readback = try await renderer.readPixels()
                let shadowed = shadowPixel(readback, worldX: 0.85, worldY: 0)
                let lit = shadowPixel(readback, worldX: -0.6, worldY: 0)
                #expect(lit[0] > 100)
                #expect(shadowed[0] < 30)
            }
        }

        @Test("Point light shadow castShadow and receiveShadow flags gate shadows")
        func pointShadowFlags() async throws {
            do {
                let (renderer, scene, _, _, _) = try pointShadowScene(enableShadows: false)
                renderer.render(scene, shadowTestCamera())
                let pixel = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
                #expect(pixel[0] > 100)
                #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)
            }
            do {
                let (renderer, scene, light, _, _) = try pointShadowScene(lightCastShadow: false)
                renderer.render(scene, shadowTestCamera())
                let pixel = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
                #expect(pixel[0] > 100)
                #expect(renderer.sceneRenderer.shadowMapResolution(for: light) == nil)
                #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)
            }
            do {
                let (renderer, scene, _, _, _) = try pointShadowScene(castShadow: false)
                renderer.render(scene, shadowTestCamera())
                let pixel = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
                #expect(pixel[0] > 100)
            }
            do {
                let (renderer, scene, _, _, _) = try pointShadowScene(receiveShadow: false)
                renderer.render(scene, shadowTestCamera())
                let pixel = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
                #expect(pixel[0] > 100)
            }
        }

        @Test("Point shadow bias and normalBias parameters reach the shader")
        func pointShadowBias() async throws {
            let (renderer, scene, light, _, _) = try pointShadowScene()
            renderer.render(scene, shadowTestCamera())
            let shadowed = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(shadowed[0] < 30)

            light.shadow.normalBias = 4
            renderer.render(scene, shadowTestCamera())
            let lifted = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(lifted[0] > 100)

            light.shadow.normalBias = 0
            light.shadow.bias = -0.1
            renderer.render(scene, shadowTestCamera())
            let biasLifted = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(biasLifted[0] > 100)

            light.shadow.bias = 0
            renderer.render(scene, shadowTestCamera())
            let restored = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(restored[0] < 30)
        }

        @Test("Point shadow map size follows mapSize and clamps oversized faces")
        func pointShadowMapSize() async throws {
            let (renderer, scene, light, _, _) = try pointShadowScene()
            light.shadow.mapSize.set(64, 48)
            renderer.render(scene, shadowTestCamera())
            var resolution = try #require(renderer.sceneRenderer.shadowMapResolution(for: light))
            #expect(resolution.width == 64)
            #expect(resolution.height == 64)
            let pixel = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(pixel[0] < 30)

            light.shadow.mapSize.set(128, 128)
            renderer.render(scene, shadowTestCamera())
            resolution = try #require(renderer.sceneRenderer.shadowMapResolution(for: light))
            #expect(resolution.width == 128)
            #expect(resolution.height == 128)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)

            light.shadow.mapSize.set(8192, 8192)
            renderer.render(scene, shadowTestCamera())
            resolution = try #require(renderer.sceneRenderer.shadowMapResolution(for: light))
            #expect(resolution.width == 4096)
            #expect(resolution.height == 4096)
            let resized = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(resized[0] < 30)
        }

        @Test("Point shadow filtering types compile distinct pipelines and render shadows")
        func pointShadowTypes() async throws {
            let (renderer, scene, _, _, _) = try pointShadowScene()
            renderer.shadowMap.type = .pcf
            renderer.render(scene, shadowTestCamera())
            let pcfPipelines = renderer.pipelineCache.pipelineCount
            var pixel = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(pixel[0] < 30)

            renderer.shadowMap.type = .basic
            renderer.render(scene, shadowTestCamera())
            #expect(renderer.pipelineCache.pipelineCount > pcfPipelines)
            let basicPipelines = renderer.pipelineCache.pipelineCount
            pixel = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(pixel[0] < 30)

            renderer.shadowMap.type = .pcfSoft
            renderer.render(scene, shadowTestCamera())
            #expect(renderer.pipelineCache.pipelineCount > basicPipelines)
            pixel = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(pixel[0] < 30)
        }

        @Test("Point shadows coexist with directional and spot shadows and multiple point lights")
        func pointShadowMultipleLights() async throws {
            let (renderer, scene, light, _, _) = try pointShadowScene()
            let secondPoint = PointLight(0xffffff, 0, 0, 2)
            secondPoint.position.set(-1, 1, 5)
            secondPoint.castShadow = true
            scene.add(secondPoint)
            let directional = DirectionalLight(0xffffff, 0)
            directional.position.set(2, 3, 4)
            directional.castShadow = true
            scene.add(directional)
            let spot = SpotLight(0xffffff, 0, 0, 0.2, 0, 2)
            spot.position.set(0, 0, 5)
            spot.castShadow = true
            scene.add(spot)

            renderer.render(scene, shadowTestCamera())
            let readback = try await renderer.readPixels()
            #expect(shadowPixel(readback, worldX: 0.85, worldY: 0)[0] < 30)
            #expect(shadowPixel(readback, worldX: -0.6, worldY: 0)[0] > 100)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 4)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light)?.width == 512)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: secondPoint)?.width == 512)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: directional)?.width == 512)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: spot)?.width == 512)
        }

        @Test("Moving a point light updates its cube shadow")
        func pointShadowLightMovement() async throws {
            let (renderer, scene, light, _, _) = try pointShadowScene()
            renderer.render(scene, shadowTestCamera())
            var readback = try await renderer.readPixels()
            #expect(shadowPixel(readback, worldX: 0.85, worldY: 0)[0] < 30)
            #expect(shadowPixel(readback, worldX: -0.6, worldY: 0)[0] > 100)

            light.position.set(1, 0, 5)
            renderer.render(scene, shadowTestCamera())
            readback = try await renderer.readPixels()
            #expect(shadowPixel(readback, worldX: 0.85, worldY: 0)[0] > 100)
            #expect(shadowPixel(readback, worldX: -0.35, worldY: 0)[0] < 30)
        }

        @Test("Point shadow autoUpdate and needsUpdate control map refreshes")
        func pointShadowUpdateFlags() async throws {
            let (renderer, scene, light, _, _) = try pointShadowScene()
            light.shadow.autoUpdate = false
            renderer.render(scene, shadowTestCamera())
            let noMap = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(noMap[0] > 100)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)

            light.shadow.needsUpdate = true
            renderer.render(scene, shadowTestCamera())
            let rendered = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(rendered[0] < 30)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light)?.width == 512)
            #expect(light.shadow.needsUpdate == false)

            renderer.render(scene, shadowTestCamera())
            let cached = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(cached[0] < 30)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)

            let fresh = try pointShadowScene()
            fresh.0.shadowMap.autoUpdate = false
            fresh.0.render(fresh.1, shadowTestCamera())
            #expect(shadowPixel(try await fresh.0.readPixels(), worldX: 0.85, worldY: 0)[0] > 100)
            fresh.0.shadowMap.needsUpdate = true
            fresh.0.render(fresh.1, shadowTestCamera())
            #expect(shadowPixel(try await fresh.0.readPixels(), worldX: 0.85, worldY: 0)[0] < 30)
        }

        @Test("Point shadow factor leaves ambient lighting untouched")
        func pointShadowAmbientUnaffected() async throws {
            let (renderer, scene, light, _, _) = try pointShadowScene()
            scene.add(AmbientLight(0xffffff, .pi * 0.25))
            renderer.render(scene, shadowTestCamera())
            let shadowedWithAmbient = shadowPixel(
                try await renderer.readPixels(),
                worldX: 0.85,
                worldY: 0,
            )
            #expect(abs(Int(shadowedWithAmbient[0]) - srgb(0.25)) <= 3)

            light.intensity = 0
            renderer.render(scene, shadowTestCamera())
            let ambientOnly = shadowPixel(try await renderer.readPixels(), worldX: 0.85, worldY: 0)
            #expect(abs(Int(ambientOnly[0]) - Int(shadowedWithAmbient[0])) <= 2)
            #expect(abs(Int(ambientOnly[0]) - srgb(0.25)) <= 3)
        }

        @Test("Point cube shadows appear on the expected cube faces around a light")
        func pointShadowFaces() async throws {
            let renderer = try makeRenderer()
            renderer.shadowMap.enabled = true
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let plane = Mesh(
                PlaneGeometry(4, 4),
                MeshLambertMaterial(parameters: .init(color: 0xffffff)),
            )
            plane.receiveShadow = true
            scene.add(plane)
            let cube = Mesh(
                BoxGeometry(0.2, 0.2, 0.2),
                MeshLambertMaterial(parameters: .init(color: 0xffffff)),
            )
            cube.castShadow = true
            scene.add(cube)
            let light = PointLight(0xffffff, 1, 0, 0)
            light.position.set(0, 0, 0.5)
            light.castShadow = true
            let shadowCamera = try #require(light.shadow.camera as? PerspectiveCamera)
            shadowCamera.near = 0.05
            shadowCamera.far = 10
            light.shadow.mapSize.set(128, 128)
            scene.add(light)

            let cases: [(position: Vector3, shadowX: CGFloat, shadowY: CGFloat)] = [
                (Vector3(0.5, 0, 0.3), 1.25, 0),
                (Vector3(-0.5, 0, 0.3), -1.25, 0),
                (Vector3(0, 0.5, 0.3), 0, 1.25),
                (Vector3(0, -0.5, 0.3), 0, -1.25),
                (Vector3(0, 0, 0.25), 0.18, 0),
            ]
            for entry in cases {
                cube.position.copy(entry.position)
                renderer.render(scene, shadowTestCamera())
                let readback = try await renderer.readPixels()
                let shadowed = shadowPixel(readback, worldX: entry.shadowX, worldY: entry.shadowY)
                let lit = shadowPixel(readback, worldX: -0.4, worldY: 0.6)
                #expect(lit[0] > 100)
                #expect(shadowed[0] < 30, "shadow at (\(entry.shadowX), \(entry.shadowY))")
            }
        }

        @Test("Point cube shadows sample the positive Z face")
        func pointShadowPositiveZFace() async throws {
            let renderer = try makeRenderer()
            renderer.shadowMap.enabled = true
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let plane = Mesh(
                PlaneGeometry(4, 4),
                MeshLambertMaterial(parameters: .init(color: 0xffffff)),
            )
            plane.rotation.y = .pi
            plane.receiveShadow = true
            scene.add(plane)
            let cube = Mesh(
                BoxGeometry(0.6, 0.6, 0.6),
                MeshLambertMaterial(parameters: .init(color: 0xffffff)),
            )
            cube.position.set(0, 0, -2)
            cube.castShadow = true
            scene.add(cube)
            let light = PointLight(0xffffff, 25, 0, 2)
            light.position.set(1, 0, -5)
            light.castShadow = true
            scene.add(light)

            let camera = OrthographicCamera(-2, 2, 2, -2, 0.1, 100)
            camera.position.set(0, 0, -6)
            camera.rotation.y = .pi
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let shadowOffset = (64 * readback.width + 91) * 4
            let shadowPixelValue = Array(readback.pixels[shadowOffset..<(shadowOffset + 4)])
            let litOffset = (64 * readback.width + 32) * 4
            let litPixel = Array(readback.pixels[litOffset..<(litOffset + 4)])
            #expect(shadowPixelValue[0] < 30)
            #expect(litPixel[0] > 100)
        }

        @Test("Dispose releases cached point shadow maps")
        func disposePointShadowMaps() async throws {
            let (renderer, scene, light, _, _) = try pointShadowScene()
            renderer.render(scene, shadowTestCamera())
            _ = try await renderer.readPixels()
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light) != nil)
            renderer.dispose()
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light) == nil)
        }

        @Test("Shadow map resolution follows mapSize and clamps oversized maps")
        func mapSizeResize() async throws {
            let (renderer, scene, light, _, _) = try directionalShadowScene()
            light.shadow.mapSize.set(64, 32)
            renderer.render(scene, shadowTestCamera())
            var resolution = try #require(renderer.sceneRenderer.shadowMapResolution(for: light))
            #expect(resolution.width == 64)
            #expect(resolution.height == 32)
            var pixel = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(pixel[0] < 30)

            light.shadow.mapSize.set(128, 128)
            renderer.render(scene, shadowTestCamera())
            resolution = try #require(renderer.sceneRenderer.shadowMapResolution(for: light))
            #expect(resolution.width == 128)
            #expect(resolution.height == 128)
            pixel = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(pixel[0] < 30)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)

            light.shadow.mapSize.set(8192, 512)
            renderer.render(scene, shadowTestCamera())
            resolution = try #require(renderer.sceneRenderer.shadowMapResolution(for: light))
            #expect(resolution.width == 4096)
            #expect(resolution.height == 512)
            pixel = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(pixel[0] < 30)
        }

        @Test("Shadow bias parameters reach the shader")
        func normalBiasEffect() async throws {
            let (renderer, scene, light, _, _) = try directionalShadowScene()
            renderer.render(scene, shadowTestCamera())
            let shadowed = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(shadowed[0] < 30)

            light.shadow.normalBias = 2.0
            renderer.render(scene, shadowTestCamera())
            let lifted = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(lifted[0] > 100)
        }

        @Test("Shadow bias sign matches Three.js")
        func biasSign() async throws {
            let renderer = try makeRenderer()
            renderer.shadowMap.enabled = true
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let plane = Mesh(
                PlaneGeometry(4, 4),
                MeshLambertMaterial(parameters: .init(side: .double, color: 0xffffff)),
            )
            plane.receiveShadow = true
            plane.castShadow = true
            scene.add(plane)
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(2, 3, 4)
            light.castShadow = true
            scene.add(light)

            light.shadow.bias = -0.0005
            renderer.render(scene, shadowTestCamera())
            let lit = shadowPixel(try await renderer.readPixels(), worldX: 0, worldY: 0)
            #expect(lit[0] > 100)

            light.shadow.bias = 0.0005
            renderer.render(scene, shadowTestCamera())
            let shadowed = shadowPixel(try await renderer.readPixels(), worldX: 0, worldY: 0)
            #expect(shadowed[0] < 30)
        }

        @Test("Shadow filtering types compile distinct pipelines and render shadows")
        func shadowTypes() async throws {
            let (renderer, scene, _, _, _) = try directionalShadowScene()
            renderer.shadowMap.type = .pcf
            renderer.render(scene, shadowTestCamera())
            let pcfPipelines = renderer.pipelineCache.pipelineCount
            var pixel = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(pixel[0] < 30)

            renderer.shadowMap.type = .basic
            renderer.render(scene, shadowTestCamera())
            #expect(renderer.pipelineCache.pipelineCount > pcfPipelines)
            let basicPipelines = renderer.pipelineCache.pipelineCount
            pixel = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(pixel[0] < 30)

            renderer.shadowMap.type = .pcfSoft
            renderer.render(scene, shadowTestCamera())
            #expect(renderer.pipelineCache.pipelineCount > basicPipelines)
            pixel = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(pixel[0] < 30)
        }

        @Test("Shadow matrices map known world positions into texture space")
        func shadowMatrixMapping() async throws {
            let (renderer, scene, light, _, _) = try directionalShadowScene()
            renderer.render(scene, shadowTestCamera())

            var origin = Vector4(0, 0, 0, 1)
            origin.applyMatrix4(light.shadow.matrix)
            let originX = origin.x / origin.w
            let originY = origin.y / origin.w
            let originZ = origin.z / origin.w
            #expect(abs(originX - 0.5) < 0.02)
            #expect(abs(originY - 0.5) < 0.02)
            #expect(originZ >= 0 && originZ <= 1)

            var caster = Vector4(0.8, 0.8, 1.5, 1)
            caster.applyMatrix4(light.shadow.matrix)
            let casterX = caster.x / caster.w
            let casterY = caster.y / caster.w
            let casterZ = caster.z / caster.w
            #expect(casterX > 0 && casterX < 1)
            #expect(casterY > 0 && casterY < 1)
            #expect(casterZ > 0 && casterZ < 1)
            #expect(casterZ < originZ)

            let camera = shadowTestCamera()
            camera.updateProjectionMatrix()
            let clip = metalClipProjection(
                from: camera.projectionMatrix,
                coordinateSystem: camera.coordinateSystem,
            )
            var near = Vector4(0, 0, -0.1, 1)
            near.applyMatrix4(clip)
            let nearZ = near.z / near.w
            var far = Vector4(0, 0, -100, 1)
            far.applyMatrix4(clip)
            let farZ = far.z / far.w
            #expect(abs(nearZ) < 1e-4)
            #expect(abs(farZ - 1) < 1e-4)
        }

        @Test("Shadow autoUpdate and needsUpdate control map refreshes")
        func shadowUpdateFlags() async throws {
            let (renderer, scene, light, _, _) = try directionalShadowScene()
            light.shadow.autoUpdate = false
            renderer.render(scene, shadowTestCamera())
            let noMap = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(noMap[0] > 100)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)

            light.shadow.needsUpdate = true
            renderer.render(scene, shadowTestCamera())
            let rendered = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(rendered[0] < 30)
            #expect(renderer.sceneRenderer.shadowMapResolution(for: light)?.width == 512)
            #expect(light.shadow.needsUpdate == false)

            renderer.render(scene, shadowTestCamera())
            let cached = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(cached[0] < 30)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)
        }

        @Test("Renderer shadow autoUpdate flag forces one refresh")
        func rendererUpdateFlags() async throws {
            let (renderer, scene, _, _, _) = try directionalShadowScene()
            renderer.shadowMap.autoUpdate = false
            renderer.render(scene, shadowTestCamera())
            let noMap = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(noMap[0] > 100)
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)

            renderer.shadowMap.needsUpdate = true
            renderer.render(scene, shadowTestCamera())
            let rendered = shadowPixel(try await renderer.readPixels(), worldX: -0.15, worldY: 0.15)
            #expect(rendered[0] < 30)
            #expect(renderer.shadowMap.needsUpdate == false)
        }

        @Test("Dispose releases cached shadow maps")
        func disposeShadowMaps() async throws {
            let (renderer, scene, _, _, _) = try directionalShadowScene()
            renderer.render(scene, shadowTestCamera())
            _ = try await renderer.readPixels()
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 1)
            renderer.dispose()
            #expect(renderer.sceneRenderer.shadowMapCacheCount == 0)
        }

        @Test("Shadow-enabled lit shader variants compile with Metal")
        @MainActor
        func shadowShadersCompile() throws {
            let device = try #require(MTLCreateSystemDefaultDevice())
            let baseDefines: [String: String] = [
                "NUM_DIR_LIGHTS": "1",
                "NUM_POINT_LIGHTS": "1",
                "NUM_SPOT_LIGHTS": "1",
                "NUM_HEMI_LIGHTS": "0",
                "USE_SHADOWMAP": "",
                "NUM_DIR_LIGHT_SHADOWS": "1",
                "NUM_SPOT_LIGHT_SHADOWS": "1",
                "NUM_POINT_LIGHT_SHADOWS": "1",
            ]
            for (_, typeDefine) in [
                ("basic", "SHADOWMAP_TYPE_BASIC"),
                ("pcf", "SHADOWMAP_TYPE_PCF"),
                ("pcfSoft", "SHADOWMAP_TYPE_PCF_SOFT"),
            ] {
                var defines = baseDefines
                defines[typeDefine] = ""
                let shaders: [(String, String, String)] = [
                    ("lambert", try MeshLambertShader.make(defines: defines), "lambert_frag"),
                    ("phong", try MeshPhongShader.make(defines: defines), "phong_frag"),
                    ("standard", try MeshStandardShader.make(defines: defines), "standard_frag"),
                ]
                for (name, source, fragment) in shaders {
                    let library = try device.makeLibrary(source: source, options: nil)
                    #expect(library.makeFunction(name: "\(name)_vert") != nil)
                    #expect(library.makeFunction(name: fragment) != nil)
                }
            }

            var pointOnlyDefines: [String: String] = [
                "NUM_DIR_LIGHTS": "0",
                "NUM_POINT_LIGHTS": "1",
                "NUM_SPOT_LIGHTS": "0",
                "NUM_HEMI_LIGHTS": "0",
                "USE_SHADOWMAP": "",
                "NUM_DIR_LIGHT_SHADOWS": "0",
                "NUM_SPOT_LIGHT_SHADOWS": "0",
                "NUM_POINT_LIGHT_SHADOWS": "1",
                "SHADOWMAP_TYPE_PCF": "",
            ]
            for (name, source, fragment) in [
                ("lambert", try MeshLambertShader.make(defines: pointOnlyDefines), "lambert_frag"),
                ("phong", try MeshPhongShader.make(defines: pointOnlyDefines), "phong_frag"),
                ("standard", try MeshStandardShader.make(defines: pointOnlyDefines), "standard_frag"),
            ] {
                let library = try device.makeLibrary(source: source, options: nil)
                #expect(library.makeFunction(name: "\(name)_vert") != nil)
                #expect(library.makeFunction(name: fragment) != nil)
            }
            pointOnlyDefines.removeValue(forKey: "NUM_POINT_LIGHT_SHADOWS")
            for (name, source, fragment) in [
                ("lambert", try MeshLambertShader.make(defines: pointOnlyDefines), "lambert_frag"),
                ("phong", try MeshPhongShader.make(defines: pointOnlyDefines), "phong_frag"),
                ("standard", try MeshStandardShader.make(defines: pointOnlyDefines), "standard_frag"),
            ] {
                let library = try device.makeLibrary(source: source, options: nil)
                #expect(library.makeFunction(name: "\(name)_vert") != nil)
                #expect(library.makeFunction(name: fragment) != nil)
            }

            let depthSource = try ShadowDepthShader.make()
            let depthLibrary = try device.makeLibrary(source: depthSource, options: nil)
            #expect(depthLibrary.makeFunction(name: "shadow_depth_vert") != nil)
        }
    }
#endif
