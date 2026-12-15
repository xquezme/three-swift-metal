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
        left: CGFloat = -2,
        right: CGFloat = 2,
        top: CGFloat = 2,
        bottom: CGFloat = -2,
        near: CGFloat = 0.1,
        far: CGFloat = 100,
        position: Vector3 = Vector3(0, 0, 5),
    ) -> OrthographicCamera {
        let camera = OrthographicCamera(left, right, top, bottom, near, far)
        camera.position.copy(position)
        return camera
    }

    @MainActor
    private func makePerspectiveCamera(
        fov: CGFloat = 45,
        aspect: CGFloat = 1,
        near: CGFloat = 0.1,
        far: CGFloat = 100,
        position: Vector3 = Vector3(0, 0, 5),
    ) -> PerspectiveCamera {
        let camera = PerspectiveCamera(fov, aspect, near, far)
        camera.position.copy(position)
        return camera
    }

    @MainActor
    private func makeMaterial(
        _ color: Color,
        configure: (MeshBasicMaterial) -> Void = { _ in },
    ) -> MeshBasicMaterial {
        let material = MeshBasicMaterial()
        material.color = color
        configure(material)
        return material
    }

    @MainActor
    private func makeScene(background: Color? = Color(0, 1, 0)) -> Scene {
        let scene = Scene()
        scene.background = background
        return scene
    }

    private func pixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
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

    private func quadrantImage() -> CGImage {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let context = CGContext(
            data: nil,
            width: 2,
            height: 2,
            bitsPerComponent: 8,
            bytesPerRow: 8,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
        )!
        context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        context.fill(CGRect(x: 0, y: 1, width: 1, height: 1))
        context.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
        context.fill(CGRect(x: 1, y: 1, width: 1, height: 1))
        context.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
        context.setFillColor(red: 1, green: 1, blue: 0, alpha: 1)
        context.fill(CGRect(x: 1, y: 0, width: 1, height: 1))
        return context.makeImage()!
    }

    @MainActor
    @Suite("SceneRenderer")
    struct SceneRenderTests {
        @Test("Red box renders on a green scene background")
        func solidBox() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            scene.add(Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0))))
            renderer.render(scene, makeOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 64, 64) == [255, 0, 0, 255])
            #expect(pixel(readback, 4, 4) == [0, 255, 0, 255])
            #expect(pixel(readback, 123, 123) == [0, 255, 0, 255])
        }

        @Test("Depth testing keeps the nearer box in front")
        func depthOcclusion() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let near = Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(0, 0, 1)))
            near.position.set(0, 0, 0.5)
            near.renderOrder = 0
            let far = Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0)))
            far.position.set(0, 0, -1)
            far.renderOrder = 1
            scene.add(near, far)
            renderer.render(scene, makeOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 64, 64) == [0, 0, 255, 255])
        }

        @Test("Translation moves a mesh by expected pixels")
        func translation() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let mesh = Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0)))
            mesh.position.set(1, 0, 0)
            scene.add(mesh)
            renderer.render(scene, makeOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 96, 64) == [255, 0, 0, 255])
            #expect(pixel(readback, 64, 64) == [0, 255, 0, 255])
            #expect(pixel(readback, 40, 64) == [0, 255, 0, 255])
        }

        @Test("Scaling enlarges a mesh by expected pixels")
        func scaling() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let mesh = Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0)))
            mesh.scale.set(2, 2, 1)
            scene.add(mesh)
            renderer.render(scene, makeOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 64, 64) == [255, 0, 0, 255])
            #expect(pixel(readback, 40, 64) == [255, 0, 0, 255])
            #expect(pixel(readback, 24, 64) == [0, 255, 0, 255])
        }

        @Test("Rotation turns a square into a diamond")
        func rotation() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()
            let scene = makeScene()
            let mesh = Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0)))
            scene.add(mesh)
            renderer.render(scene, camera)
            let unrotated = try await renderer.readPixels()
            #expect(pixel(unrotated, 79, 49) == [255, 0, 0, 255])

            mesh.rotation.z = CGFloat.pi / 4
            renderer.render(scene, camera)
            let rotated = try await renderer.readPixels()
            #expect(pixel(rotated, 64, 64) == [255, 0, 0, 255])
            #expect(pixel(rotated, 79, 49) == [0, 255, 0, 255])
        }

        @Test("Nested object transforms compose into the world matrix")
        func nestedTransform() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let group = Group()
            group.position.set(1, 0, 0)
            let child = Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0)))
            child.position.set(-0.5, 0, 0)
            group.add(child)
            scene.add(group)
            renderer.render(scene, makeOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 80, 64) == [255, 0, 0, 255])
            #expect(pixel(readback, 48, 64) == [0, 255, 0, 255])
            #expect(pixel(readback, 110, 64) == [0, 255, 0, 255])
        }

        @Test("Perspective and orthographic cameras project a box differently")
        func perspectiveVersusOrthographic() async throws {
            let renderer = try makeRenderer()
            let perspectiveScene = makeScene()
            perspectiveScene.add(Mesh(BoxGeometry(2, 2, 2), makeMaterial(Color(1, 0, 0))))
            renderer.render(perspectiveScene, makePerspectiveCamera(fov: 90, aspect: 1))
            let perspective = try await renderer.readPixels()
            #expect(pixel(perspective, 64, 64) == [255, 0, 0, 255])
            #expect(pixel(perspective, 4, 4) == [0, 255, 0, 255])

            let orthographicScene = makeScene()
            orthographicScene.add(Mesh(BoxGeometry(2, 2, 2), makeMaterial(Color(1, 0, 0))))
            let orthographicCamera = makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1)
            renderer.render(orthographicScene, orthographicCamera)
            let orthographic = try await renderer.readPixels()
            #expect(pixel(orthographic, 64, 64) == [255, 0, 0, 255])
            #expect(pixel(orthographic, 4, 4) == [255, 0, 0, 255])
        }

        @Test("Invisible objects and invisible parent subtrees are skipped")
        func visibility() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera()

            let hiddenScene = makeScene()
            let hidden = Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0)))
            hidden.visible = false
            hiddenScene.add(hidden)
            renderer.render(hiddenScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])

            let hiddenParentScene = makeScene()
            let group = Group()
            group.visible = false
            group.add(Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0))))
            hiddenParentScene.add(group)
            renderer.render(hiddenParentScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])

            let hiddenMaterialScene = makeScene()
            let hiddenMaterial = makeMaterial(Color(1, 0, 0)) { $0.visible = false }
            hiddenMaterialScene.add(Mesh(BoxGeometry(1, 1, 1), hiddenMaterial))
            renderer.render(hiddenMaterialScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])
        }

        @Test("Front, back, and double-sided culling")
        func sideCulling() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1)

            let frontSideScene = makeScene()
            frontSideScene.add(Mesh(PlaneGeometry(4, 4), makeMaterial(Color(1, 0, 0)) { $0.side = .front }))
            renderer.render(frontSideScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])

            let rotatedFrontScene = makeScene()
            let rotatedFront = Mesh(PlaneGeometry(4, 4), makeMaterial(Color(1, 0, 0)) { $0.side = .front })
            rotatedFront.rotation.y = CGFloat.pi
            rotatedFrontScene.add(rotatedFront)
            renderer.render(rotatedFrontScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])

            let backSideScene = makeScene()
            let backSide = Mesh(PlaneGeometry(4, 4), makeMaterial(Color(1, 0, 0)) { $0.side = .back })
            backSide.rotation.y = CGFloat.pi
            backSideScene.add(backSide)
            renderer.render(backSideScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])

            let doubleSideScene = makeScene()
            let doubleSide = Mesh(PlaneGeometry(4, 4), makeMaterial(Color(1, 0, 0)) { $0.side = .double })
            doubleSide.rotation.y = CGFloat.pi
            doubleSideScene.add(doubleSide)
            renderer.render(doubleSideScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
        }

        @Test("Transparent materials blend source alpha over the background")
        func transparentBlend() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene(background: Color(0, 0, 1))
            let material = makeMaterial(Color(1, 0, 0)) {
                $0.transparent = true
                $0.opacity = 0.5
            }
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            let readback = try await renderer.readPixels()
            let blended = pixel(readback, 64, 64)
            let expected = UInt8((LinearToSRGB(0.5) * 255).rounded())
            #expect(blended[0] == expected)
            #expect(blended[1] == 0)
            #expect(blended[2] == expected)
            #expect(blended[3] == 255)
        }

        @Test("Alpha test discards fragments below the threshold")
        func alphaTest() async throws {
            let renderer = try makeRenderer()
            let camera = makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1)

            let discardedScene = makeScene()
            let discarded = makeMaterial(Color(1, 0, 0)) {
                $0.opacity = 0.25
                $0.alphaTest = 0.5
            }
            discardedScene.add(Mesh(PlaneGeometry(4, 4), discarded))
            renderer.render(discardedScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])

            let keptScene = makeScene()
            let kept = makeMaterial(Color(1, 0, 0)) {
                $0.opacity = 1
                $0.alphaTest = 0.5
            }
            keptScene.add(Mesh(PlaneGeometry(4, 4), kept))
            renderer.render(keptScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
        }

        @Test("Vertex colors modulate the material color")
        func vertexColors() async throws {
            let renderer = try makeRenderer()
            let geometry = BoxGeometry(1, 1, 1)
            let position = try #require(geometry.attributes["position"])
            var colors: [CGFloat] = []
            colors.reserveCapacity(position.count * 3)
            for _ in 0..<position.count {
                colors.append(contentsOf: [0, 0, 1])
            }
            geometry.setAttribute("color", Float32BufferAttribute(colors, 3))

            let scene = makeScene()
            let material = makeMaterial(Color(1, 1, 1)) { $0.vertexColors = true }
            scene.add(Mesh(geometry, material))
            renderer.render(scene, makeOrthoCamera())
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 0, 255, 255])
        }

        @Test("Vertex color alpha feeds the alpha test")
        func vertexColorAlpha() async throws {
            let renderer = try makeRenderer()
            let geometry = BoxGeometry(1, 1, 1)
            let position = try #require(geometry.attributes["position"])
            var colors: [CGFloat] = []
            colors.reserveCapacity(position.count * 4)
            for _ in 0..<position.count {
                colors.append(contentsOf: [0, 1, 0, 0.5])
            }
            geometry.setAttribute("color", Float32BufferAttribute(colors, 4))

            let camera = makeOrthoCamera()
            let discardedScene = makeScene(background: Color(0, 0, 1))
            let discarded = makeMaterial(Color(1, 1, 1)) {
                $0.vertexColors = true
                $0.alphaTest = 0.75
            }
            discardedScene.add(Mesh(geometry, discarded))
            renderer.render(discardedScene, camera)
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 0, 255, 255])

            let keptScene = makeScene(background: Color(0, 0, 1))
            let kept = makeMaterial(Color(1, 1, 1)) {
                $0.vertexColors = true
                $0.alphaTest = 0.25
            }
            keptScene.add(Mesh(geometry, kept))
            renderer.render(keptScene, camera)
            let keptPixel = pixel(try await renderer.readPixels(), 64, 64)
            #expect(Array(keptPixel.prefix(3)) == [0, 255, 0])
            #expect((127...128).contains(Int(keptPixel[3])))
        }

        @Test("CGImage-backed map textures render on a quad")
        func texturedQuad() async throws {
            let renderer = try makeRenderer()
            let image = solidColorImage(width: 4, height: 4, red: 0, green: 1, blue: 1)
            let texture = Texture(.cgImage(image))
            texture.colorSpace = SRGBColorSpace
            let scene = makeScene()
            let material = makeMaterial(Color(1, 1, 1)) { $0.map = texture }
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 255, 255])
            #expect(renderer.sceneRenderer.textureCacheCount == 1)
        }

        @Test("Textures respect flipY orientation and nearest sampling")
        func textureOrientation() async throws {
            let renderer = try makeRenderer()
            let texture = Texture(.cgImage(quadrantImage()))
            texture.colorSpace = SRGBColorSpace
            texture.magFilter = .nearest
            texture.minFilter = .nearest
            texture.generateMipmaps = false
            let scene = makeScene()
            let material = makeMaterial(Color(1, 1, 1)) { $0.map = texture }
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 32, 32) == [255, 0, 0, 255])
            #expect(pixel(readback, 96, 32) == [0, 255, 0, 255])
            #expect(pixel(readback, 32, 96) == [0, 0, 255, 255])
            #expect(pixel(readback, 96, 96) == [255, 255, 0, 255])
        }

        @Test("Empty scene uses the renderer clear color or scene background")
        func emptyScene() async throws {
            let renderer = try makeRenderer()
            renderer.setClearColor(Color(0, 1, 0), alpha: 1)
            let scene = Scene()
            let camera = makeOrthoCamera()
            renderer.render(scene, camera)
            let cleared = try await renderer.readPixels()
            #expect(pixel(cleared, 0, 0) == [0, 255, 0, 255])
            #expect(pixel(cleared, 64, 64) == [0, 255, 0, 255])

            scene.background = Color(1, 0, 0)
            renderer.render(scene, camera)
            let background = try await renderer.readPixels()
            #expect(pixel(background, 0, 0) == [255, 0, 0, 255])
            #expect(pixel(background, 127, 127) == [255, 0, 0, 255])
        }

        @Test("SphereGeometry renders with depth and perspective")
        func sphere() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            scene.add(Mesh(SphereGeometry(1, 24, 12), makeMaterial(Color(1, 0, 0))))
            renderer.render(scene, makePerspectiveCamera(fov: 60, aspect: 1))
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 64, 64) == [255, 0, 0, 255])
            #expect(pixel(readback, 4, 4) == [0, 255, 0, 255])
        }

        @Test("Resizing the canvas resizes the rendered frame")
        func resize() async throws {
            let renderer = try makeRenderer(width: 32, height: 32)
            let scene = makeScene()
            scene.add(Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0))))
            let camera = makeOrthoCamera()
            renderer.render(scene, camera)
            let small = try await renderer.readPixels()
            #expect(small.width == 32)
            #expect(pixel(small, 16, 16) == [255, 0, 0, 255])

            renderer.setSize(width: 64, height: 64)
            renderer.render(scene, camera)
            let large = try await renderer.readPixels()
            #expect(large.width == 64)
            #expect(large.height == 64)
            #expect(pixel(large, 32, 32) == [255, 0, 0, 255])
            #expect(pixel(large, 2, 2) == [0, 255, 0, 255])
        }

        @Test("Non-indexed triangle geometry draws with vertex colors")
        func nonIndexedTriangle() async throws {
            let renderer = try makeRenderer()
            let geometry = BufferGeometry()
            geometry.setAttribute(
                "position",
                Float32BufferAttribute([-1, -1, 0, 1, -1, 0, 0, 1, 0], 3),
            )
            geometry.setAttribute(
                "color",
                Float32BufferAttribute([1, 1, 0, 1, 1, 0, 1, 1, 0], 3),
            )
            let scene = makeScene()
            let material = makeMaterial(Color(1, 1, 1)) { $0.vertexColors = true }
            scene.add(Mesh(geometry, material))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 255, 0, 255])
        }

        @Test("UInt32 index buffers draw indexed geometry")
        func uint32Index() async throws {
            let renderer = try makeRenderer()
            let geometry = BufferGeometry()
            geometry.setAttribute(
                "position",
                Float32BufferAttribute([-1, -1, 0, 1, -1, 0, 1, 1, 0, -1, 1, 0], 3),
            )
            geometry.setIndex(Uint32BufferAttribute([0, 1, 2, 0, 2, 3], 1))
            let scene = makeScene()
            scene.add(Mesh(geometry, makeMaterial(Color(1, 0, 0))))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [255, 0, 0, 255])
        }

        @Test("Raw data textures render on a quad")
        func dataTexture() async throws {
            let renderer = try makeRenderer()
            let texture = Texture(.data(Data([0, 255, 0, 255]), width: 1, height: 1))
            texture.colorSpace = SRGBColorSpace
            let scene = makeScene(background: Color(0, 0, 1))
            let material = makeMaterial(Color(1, 1, 1)) { $0.map = texture }
            scene.add(Mesh(PlaneGeometry(4, 4), material))
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            #expect(pixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])
        }

        @Test("Non-sRGB canvas formats use shader sRGB transfer")
        func nonSRGBCanvas() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 128,
                offscreenHeight: 128,
                pixelFormat: .rgba8Unorm,
            )
            let scene = makeScene()
            scene.add(Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0))))
            renderer.render(scene, makeOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 64, 64) == [255, 0, 0, 255])
            #expect(pixel(readback, 4, 4) == [0, 255, 0, 255])
        }

        @Test("Transparent meshes render back to front")
        func transparentSorting() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene(background: Color(0, 0, 0))
            let near = Mesh(
                PlaneGeometry(4, 4),
                makeMaterial(Color(1, 0, 0)) {
                    $0.transparent = true
                    $0.opacity = 0.5
                },
            )
            near.position.set(0, 0, 0.5)
            let far = Mesh(
                PlaneGeometry(4, 4),
                makeMaterial(Color(0, 1, 0)) {
                    $0.transparent = true
                    $0.opacity = 0.5
                },
            )
            far.position.set(0, 0, -1)
            scene.add(near, far)
            renderer.render(scene, makeOrthoCamera(left: -1, right: 1, top: 1, bottom: -1))
            let readback = try await renderer.readPixels()
            let blended = pixel(readback, 64, 64)
            let expectedRed = UInt8((LinearToSRGB(0.5) * 255).rounded())
            let expectedGreen = UInt8((LinearToSRGB(0.25) * 255).rounded())
            #expect(abs(Int(blended[0]) - Int(expectedRed)) <= 1)
            #expect(abs(Int(blended[1]) - Int(expectedGreen)) <= 1)
            #expect(blended[2] == 0)
            #expect(blended[3] == 255)
        }

        @Test("Unsupported objects and materials are skipped without crashing")
        func unsupportedObjects() async throws {
            let renderer = try makeRenderer()
            let scene = makeScene()
            let unsupported = Mesh(BoxGeometry(2, 2, 2), PointsMaterial())
            let multiMaterial = Mesh(BoxGeometry(2, 2, 2), [MeshBasicMaterial(), MeshBasicMaterial()])
            let supported = Mesh(BoxGeometry(1, 1, 1), makeMaterial(Color(1, 0, 0)))
            scene.add(unsupported, multiMaterial, supported)
            renderer.render(scene, makeOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(pixel(readback, 64, 64) == [255, 0, 0, 255])
        }
    }
#endif
