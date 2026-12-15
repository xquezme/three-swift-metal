#if canImport(Metal)
    import CoreGraphics
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreeRenderMetal
    import ThreeTextures
    @testable import ThreeRenderMetal

    @MainActor
    private func makeRenderer(width: Int = 128, height: Int = 128) throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
    }

    @MainActor
    private func makeOrthoCamera(
        left: CGFloat = -1,
        right: CGFloat = 1,
        top: CGFloat = 1,
        bottom: CGFloat = -1,
        near: CGFloat = 0.1,
        far: CGFloat = 100,
        position: Vector3 = Vector3(0, 0, 5),
    ) -> OrthographicCamera {
        let camera = OrthographicCamera(left, right, top, bottom, near, far)
        camera.position.copy(position)
        return camera
    }

    private func pixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    private func srgb(_ linear: CGFloat) -> Int {
        Int((LinearToSRGB(max(0, min(1, linear))) * 255).rounded())
    }

    private func solidColorImage(
        width: Int,
        height: Int,
        red: CGFloat,
        green: CGFloat,
        blue: CGFloat,
        alpha: CGFloat = 1,
    ) -> CGImage {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
        )!
        context.setFillColor(red: red, green: green, blue: blue, alpha: alpha)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        return context.makeImage()!
    }

    @MainActor
    @Suite("LightingRender")
    struct LightingRenderTests {
        @Test("Lambert material responds to directional light")
        func lambertDirectional() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)

            let material = MeshLambertMaterial(parameters: .init(color: 0xffffff))
            let plane = Mesh(PlaneGeometry(4, 4), material)
            scene.add(plane)

            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let front = pixel(try await renderer.readPixels(), 64, 64)
            let expected = srgb(1 / .pi)
            #expect(abs(Int(front[0]) - expected) <= 2)
            #expect(abs(Int(front[1]) - expected) <= 2)
            #expect(abs(Int(front[2]) - expected) <= 2)

            light.position.set(0, 0, -5)
            renderer.render(scene, camera)
            let back = pixel(try await renderer.readPixels(), 64, 64)
            #expect(Array(back.prefix(3)) == [0, 0, 0])

            light.position.set(0, 0, 5)
            light.color = Color(1, 0, 0)
            renderer.render(scene, camera)
            let red = pixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(red[0]) - expected) <= 2)
            #expect(red[1] == 0)
            #expect(red[2] == 0)
        }

        @Test("Lambert cube with ambient and directional light matches expected brightness")
        func lambertCubeAmbientDirectional() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(BoxGeometry(1, 1, 1), MeshLambertMaterial(parameters: .init(color: 0xffffff))))
            scene.add(AmbientLight(0xffffff, 0.25))
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 2, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let center = pixel(try await renderer.readPixels(), 64, 64)
            let cosTheta = 5 / sqrt(CGFloat(29))
            let expected = srgb((0.25 + cosTheta) / .pi)
            #expect(abs(Int(center[0]) - expected) <= 3)
            #expect(abs(Int(center[1]) - expected) <= 3)
            #expect(abs(Int(center[2]) - expected) <= 3)
        }

        @Test("Lambert sphere is brighter on the side facing the light")
        func lambertSphereGradient() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera(left: -1.5, right: 1.5, top: 1.5, bottom: -1.5)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(SphereGeometry(1, 32, 16), MeshLambertMaterial(parameters: .init(color: 0xffffff))))
            scene.add(AmbientLight(0xffffff, 0.1))
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(5, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let left = pixel(readback, 44, 64)
            let right = pixel(readback, 84, 64)
            #expect(right[0] > left[0] + 30)
            #expect(pixel(readback, 2, 2) == [0, 0, 255, 255])
        }

        @Test("Point light attenuation decreases with distance")
        func pointLightAttenuation() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(PlaneGeometry(4, 4), MeshLambertMaterial(parameters: .init(color: 0xffffff))))
            let light = PointLight(0xffffff, 4, 0, 2)
            light.position.set(0, 0, 2)
            scene.add(light)
            renderer.render(scene, camera)
            let near = pixel(try await renderer.readPixels(), 64, 64)
            let nearExpected = srgb(1 / .pi)
            #expect(abs(Int(near[0]) - nearExpected) <= 2)

            light.position.set(0, 0, 6)
            renderer.render(scene, camera)
            let far = pixel(try await renderer.readPixels(), 64, 64)
            let farExpected = srgb(1 / (9 * .pi))
            #expect(abs(Int(far[0]) - farExpected) <= 3)
            #expect(near[0] > far[0])
        }

        @Test("Hemisphere light tints top with sky and bottom with ground")
        func hemisphereTint() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera(left: -1.5, right: 1.5, top: 1.5, bottom: -1.5)
            let scene = Scene()
            scene.background = Color(0, 0, 0)
            scene.add(Mesh(SphereGeometry(1, 32, 16), MeshLambertMaterial(parameters: .init(color: 0xffffff))))
            scene.add(HemisphereLight(0xff0000, 0x0000ff, 1))
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let top = pixel(readback, 64, 36)
            let bottom = pixel(readback, 64, 92)
            #expect(Int(top[0]) > Int(top[2]) + 30)
            #expect(Int(bottom[2]) > Int(bottom[0]) + 30)
        }

        @Test("Multiple directional lights add linearly")
        func additiveLights() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(PlaneGeometry(4, 4), MeshLambertMaterial(parameters: .init(color: 0xffffff))))
            let first = DirectionalLight(0xffffff, 0.5)
            first.position.set(0, 0, 5)
            let second = DirectionalLight(0xffffff, 0.5)
            second.position.set(0, 0, 5)
            scene.add(first, second)
            renderer.render(scene, camera)
            let additive = pixel(try await renderer.readPixels(), 64, 64)
            let expected = srgb(1 / .pi)
            #expect(abs(Int(additive[0]) - expected) <= 2)

            second.intensity = 0
            renderer.render(scene, camera)
            let single = pixel(try await renderer.readPixels(), 64, 64)
            let singleExpected = srgb(0.5 / .pi)
            #expect(abs(Int(single[0]) - singleExpected) <= 2)
            #expect(additive[0] > single[0])
        }

        @Test("Phong material produces a specular highlight near the reflection direction")
        func phongSpecular() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera(left: -1.5, right: 1.5, top: 1.5, bottom: -1.5)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshPhongMaterial(
                parameters: .init(color: 0x000000, specular: 0xffffff, shininess: 100)
            )
            scene.add(Mesh(SphereGeometry(1, 32, 16), material))
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let center = pixel(readback, 64, 64)
            let offset = pixel(readback, 84, 64)
            #expect(center[0] > 200)
            #expect(center[1] > 200)
            #expect(center[2] > 200)
            #expect(offset[0] < 40)
        }

        @Test("Emissive adds constant radiance without lights")
        func emissiveContribution() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshLambertMaterial(
                parameters: .init(color: 0x000000, emissive: 0x00ff00, emissiveIntensity: 1)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, camera)
            let full = pixel(try await renderer.readPixels(), 64, 64)
            #expect(full == [0, 255, 0, 255])

            material.emissiveIntensity = 0.5
            renderer.render(scene, camera)
            let half = pixel(try await renderer.readPixels(), 64, 64)
            let expected = srgb(0.5)
            #expect(abs(Int(half[1]) - expected) <= 2)
            #expect(half[0] == 0)
            #expect(half[2] == 0)
        }

        @Test("Lambert material samples map textures")
        func lambertMap() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let texture = Texture(.cgImage(solidColorImage(width: 4, height: 4, red: 0, green: 1, blue: 1)))
            texture.colorSpace = SRGBColorSpace
            let material = MeshLambertMaterial(parameters: .init(color: 0xffffff, map: texture))
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            scene.add(AmbientLight(0xffffff, .pi))
            renderer.render(scene, camera)
            let center = pixel(try await renderer.readPixels(), 64, 64)
            #expect(center == [0, 255, 255, 255])
            #expect(renderer.sceneRenderer.textureCacheCount == 1)
        }

        @Test("Lambert vertex colors modulate lit diffuse color")
        func lambertVertexColors() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let geometry = PlaneGeometry(4, 4)
            let position = try #require(geometry.attributes["position"])
            var colors: [CGFloat] = []
            colors.reserveCapacity(position.count * 3)
            for _ in 0..<position.count {
                colors.append(contentsOf: [0, 0, 1])
            }
            geometry.setAttribute("color", Float32BufferAttribute(colors, 3))
            let scene = Scene()
            scene.background = Color(0, 1, 0)
            let material = MeshLambertMaterial(parameters: .init(vertexColors: true, color: 0xffffff))
            scene.add(Mesh(geometry, material))
            scene.add(AmbientLight(0xffffff, .pi))
            renderer.render(scene, camera)
            let center = pixel(try await renderer.readPixels(), 64, 64)
            #expect(center == [0, 0, 255, 255])
        }

        @Test("Lambert transparency and alpha test reuse material state")
        func lambertTransparencyAndAlphaTest() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshLambertMaterial(
                parameters: .init(opacity: 0.5, transparent: true, color: 0xff0000)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            scene.add(AmbientLight(0xffffff, .pi))
            renderer.render(scene, camera)
            let blended = pixel(try await renderer.readPixels(), 64, 64)
            let expected = UInt8((LinearToSRGB(0.5) * 255).rounded())
            #expect(abs(Int(blended[0]) - Int(expected)) <= 1)
            #expect(blended[1] == 0)
            #expect(abs(Int(blended[2]) - Int(expected)) <= 1)

            let discardedScene = Scene()
            discardedScene.background = Color(0, 0, 1)
            let discarded = MeshLambertMaterial(
                parameters: .init(opacity: 0.25, alphaTest: 0.5, color: 0xff0000)
            )
            discardedScene.add(Mesh(PlaneGeometry(4, 4), discarded))
            discardedScene.add(AmbientLight(0xffffff, .pi))
            renderer.render(discardedScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 0, 255, 255])

            discarded.opacity = 1
            renderer.render(discardedScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
        }

        @Test("Standard material changes brightness with roughness and metalness")
        func standardPBR() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshStandardMaterial(
                parameters: .init(color: 0xffffff, roughness: 1, metalness: 0)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 0, 5)
            scene.add(light)

            renderer.render(scene, camera)
            let dielectric = pixel(try await renderer.readPixels(), 64, 64)
            let dielectricExpected = srgb(0.3183099 * 0.96 + 0.04 * 0.25 / .pi)
            #expect(abs(Int(dielectric[0]) - dielectricExpected) <= 4)

            material.metalness = 1
            material.roughness = 1
            renderer.render(scene, camera)
            let roughMetal = pixel(try await renderer.readPixels(), 64, 64)
            let roughMetalExpected = srgb(0.25 / .pi)
            #expect(abs(Int(roughMetal[0]) - roughMetalExpected) <= 4)
            #expect(roughMetal[0] < dielectric[0])

            material.roughness = 0.2
            renderer.render(scene, camera)
            let smoothMetal = pixel(try await renderer.readPixels(), 64, 64)
            #expect(smoothMetal[0] > 240)
            #expect(smoothMetal[0] > roughMetal[0] + 80)
        }

        @Test("Spot light illuminates inside the cone and misses outside")
        func spotLightCone() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera(left: -2, right: 2, top: 2, bottom: -2)
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(PlaneGeometry(2, 2), MeshLambertMaterial(parameters: .init(color: 0xffffff))))
            let light = SpotLight(0xffffff, 25, 0, 0.2, 0, 2)
            light.position.set(0, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let readback = try await renderer.readPixels()
            let center = pixel(readback, 64, 64)
            let expected = srgb(1 / .pi)
            #expect(abs(Int(center[0]) - expected) <= 3)
            #expect(pixel(readback, 4, 4) == [0, 0, 255, 255])
        }

        @Test("Geometry without normals receives computed vertex normals")
        func fallbackNormals() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let geometry = BufferGeometry()
            geometry.setAttribute(
                "position",
                Float32BufferAttribute(
                    [
                        -2, -2, 0,
                        2, -2, 0,
                        2, 2, 0,
                        -2, -2, 0,
                        2, 2, 0,
                        -2, 2, 0,
                    ],
                    3,
                ),
            )
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(geometry, MeshLambertMaterial(parameters: .init(color: 0xffffff))))
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let center = pixel(try await renderer.readPixels(), 64, 64)
            let expected = srgb(1 / .pi)
            #expect(abs(Int(center[0]) - expected) <= 2)
        }

        @Test("Standard material samples emissive, roughness, and metalness maps")
        func standardMaps() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshStandardMaterial(
                parameters: .init(color: 0xffffff, roughness: 1, metalness: 0)
            )
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 0, 5)
            scene.add(light)

            material.color = Color(0, 0, 0)
            material.emissive = Color(1, 1, 1)
            let green = Texture(.data(Data([0, 255, 0, 255]), width: 1, height: 1))
            green.colorSpace = SRGBColorSpace
            material.emissiveMap = green
            light.intensity = 0
            renderer.render(scene, camera)
            let emissive = pixel(try await renderer.readPixels(), 64, 64)
            #expect(emissive == [0, 255, 0, 255])

            let metalScene = Scene()
            metalScene.background = Color(0, 0, 1)
            let metalMaterial = MeshStandardMaterial(
                parameters: .init(color: 0xff0000, roughness: 1, metalness: 1)
            )
            metalScene.add(Mesh(PlaneGeometry(4, 4), metalMaterial))
            metalScene.add(AmbientLight(0xffffff, .pi))
            renderer.render(metalScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 0, 0, 255])

            let black = Texture(.data(Data([0, 0, 0, 255]), width: 1, height: 1))
            metalMaterial.metalnessMap = black
            renderer.render(metalScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])

            let smoothScene = Scene()
            smoothScene.background = Color(0, 0, 1)
            let smoothMaterial = MeshStandardMaterial(
                parameters: .init(color: 0xffffff, roughness: 1, metalness: 1)
            )
            smoothScene.add(Mesh(PlaneGeometry(4, 4), smoothMaterial))
            let smoothLight = DirectionalLight(0xffffff, 1)
            smoothLight.position.set(0, 0, 5)
            smoothScene.add(smoothLight)
            renderer.render(smoothScene, camera)
            let roughPixel = pixel(try await renderer.readPixels(), 64, 64)
            #expect(roughPixel[0] < 120)

            let smoothRoughness = Texture(.data(Data([255, 0, 0, 255]), width: 1, height: 1))
            smoothMaterial.roughnessMap = smoothRoughness
            renderer.render(smoothScene, camera)
            let smoothPixel = pixel(try await renderer.readPixels(), 64, 64)
            #expect(smoothPixel[0] > 240)
        }

        @Test("Scene fog blends lit color toward the fog color")
        func fogBlend() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            scene.add(Mesh(PlaneGeometry(4, 4), MeshLambertMaterial(parameters: .init(color: 0xffffff))))
            scene.add(AmbientLight(0xffffff, .pi))
            scene.fog = Fog(0xff0000, 2, 8)
            renderer.render(scene, camera)
            let center = pixel(try await renderer.readPixels(), 64, 64)
            #expect(center[0] == 255)
            #expect(abs(Int(center[1]) - srgb(0.5)) <= 3)
            #expect(abs(Int(center[2]) - srgb(0.5)) <= 3)

            let unfoggedScene = Scene()
            unfoggedScene.background = Color(0, 0, 1)
            let material = MeshLambertMaterial(parameters: .init(color: 0xffffff, fog: false))
            unfoggedScene.add(Mesh(PlaneGeometry(4, 4), material))
            unfoggedScene.add(AmbientLight(0xffffff, .pi))
            unfoggedScene.fog = Fog(0xff0000, 2, 8)
            renderer.render(unfoggedScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 255, 255, 255])
        }

        @Test("Double-sided lit plane flips its normal on back faces")
        func doubleSidedNormals() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshLambertMaterial(parameters: .init(side: .double, color: 0xffffff))
            let plane = Mesh(PlaneGeometry(4, 4), material)
            plane.rotation.y = CGFloat.pi
            scene.add(plane)
            let light = DirectionalLight(0xffffff, 1)
            light.position.set(0, 0, 5)
            scene.add(light)
            renderer.render(scene, camera)
            let center = pixel(try await renderer.readPixels(), 64, 64)
            let expected = srgb(1 / .pi)
            #expect(abs(Int(center[0]) - expected) <= 2)
        }

        @Test("MeshPhysicalMaterial renders through the Standard path")
        func physicalMaterial() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = Scene()
            scene.background = Color(0, 0, 1)
            let material = MeshPhysicalMaterial(parameters: .init(color: 0xff0000, roughness: 1, metalness: 0))
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            scene.add(AmbientLight(0xffffff, .pi))
            renderer.render(scene, camera)
            let center = pixel(try await renderer.readPixels(), 64, 64)
            #expect(abs(Int(center[0]) - 255) <= 2)
            #expect(center[1] == 0)
            #expect(center[2] == 0)
        }
    }
#endif
