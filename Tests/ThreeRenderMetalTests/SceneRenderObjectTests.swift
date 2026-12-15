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
    private func makeObjectRenderer(width: Int = 128, height: Int = 128) throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
    }

    @MainActor
    private func makeObjectOrthoCamera(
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
    private func makeObjectPerspectiveCamera(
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
    private func makeObjectScene(background: Color = Color(0, 1, 0)) -> Scene {
        let scene = Scene()
        scene.background = background
        return scene
    }

    private func objectPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    private func readbackMatches(
        _ readback: MetalReadback,
        x: Int,
        y: Int,
        color: [UInt8],
        tolerance: Int = 0,
    ) -> Bool {
        let pixel = objectPixel(readback, x, y)
        for channel in 0..<3 where abs(Int(pixel[channel]) - Int(color[channel])) > tolerance {
            return false
        }
        return true
    }

    private func countPixels(
        _ readback: MetalReadback,
        xRange: ClosedRange<Int>? = nil,
        yRange: ClosedRange<Int>? = nil,
        where predicate: ([UInt8]) -> Bool,
    ) -> Int {
        let xs = xRange ?? 0...(readback.width - 1)
        let ys = yRange ?? 0...(readback.height - 1)
        var count = 0
        for y in ys {
            for x in xs where predicate(objectPixel(readback, x, y)) {
                count += 1
            }
        }
        return count
    }

    private func containsPixel(
        _ readback: MetalReadback,
        xRange: ClosedRange<Int>,
        yRange: ClosedRange<Int>,
        where predicate: ([UInt8]) -> Bool,
    ) -> Bool {
        countPixels(readback, xRange: xRange, yRange: yRange, where: predicate) > 0
    }

    private func isRed(_ pixel: [UInt8]) -> Bool {
        pixel == [255, 0, 0, 255]
    }

    private func isGreen(_ pixel: [UInt8]) -> Bool {
        pixel == [0, 255, 0, 255]
    }

    @MainActor
    private func makeLineGeometry(
        positions: [CGFloat],
        colors: [CGFloat]? = nil,
        colorItemSize: Int = 3,
        indices: [Int]? = nil,
    ) -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        if let colors {
            geometry.setAttribute("color", Float32BufferAttribute(colors, colorItemSize))
        }
        if let indices {
            geometry.setIndex(indices)
        }
        return geometry
    }

    @MainActor
    private func solidObjectImage(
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
    private func solidTexture(
        red: CGFloat,
        green: CGFloat,
        blue: CGFloat,
    ) -> Texture {
        let texture = Texture(
            .cgImage(
                solidObjectImage(
                    width: 4,
                    height: 4,
                    red: red,
                    green: green,
                    blue: blue,
                )
            )
        )
        texture.colorSpace = SRGBColorSpace
        texture.magFilter = .nearest
        texture.minFilter = .nearest
        texture.generateMipmaps = false
        return texture
    }

    @MainActor
    private func quadrantTexture() -> Texture {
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
        let texture = Texture(.cgImage(context.makeImage()!))
        texture.colorSpace = SRGBColorSpace
        texture.magFilter = .nearest
        texture.minFilter = .nearest
        texture.generateMipmaps = false
        return texture
    }

    @MainActor
    @Suite("SceneRenderer objects")
    struct SceneRenderObjectTests {
        @Test("Line renders a horizontal segment between two points")
        func horizontalLine() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let geometry = makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0])
            let material = LineBasicMaterial(parameters: .init(color: Color(1, 0, 0)))
            scene.add(Line(geometry, material))
            renderer.render(scene, makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()

            for x in [40, 64, 88] {
                #expect(
                    containsPixel(readback, xRange: x...x, yRange: 60...68, where: isRed),
                    "expected red line pixel at column \(x)",
                )
            }
            #expect(!containsPixel(readback, xRange: 0...24, yRange: 0...127, where: isRed))
            #expect(objectPixel(readback, 64, 40) == [0, 255, 0, 255])
            #expect(objectPixel(readback, 64, 96) == [0, 255, 0, 255])
        }

        @Test("LineSegments draws two segments with a background gap")
        func lineSegments() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let geometry = makeLineGeometry(positions: [
                -1.5, 0, 0,
                -0.5, 0, 0,
                0.5, 0, 0,
                1.5, 0, 0,
            ])
            let material = LineBasicMaterial(parameters: .init(color: Color(1, 0, 0)))
            scene.add(LineSegments(geometry, material))
            renderer.render(scene, makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()

            #expect(containsPixel(readback, xRange: 28...36, yRange: 60...68, where: isRed))
            #expect(containsPixel(readback, xRange: 92...100, yRange: 60...68, where: isRed))
            #expect(!containsPixel(readback, xRange: 56...72, yRange: 0...127, where: isRed))
            for y in 56...72 {
                #expect(objectPixel(readback, 64, y) == [0, 255, 0, 255])
            }
        }

        @Test("LineLoop closes back to its first vertex")
        func lineLoop() async throws {
            let renderer = try makeObjectRenderer()
            let camera = makeObjectOrthoCamera()
            let positions: [CGFloat] = [0, 1, 0, -1, -1, 0, 1, -1, 0]

            let openScene = makeObjectScene()
            let openGeometry = makeLineGeometry(positions: positions)
            openScene.add(Line(openGeometry, LineBasicMaterial(parameters: .init(color: Color(1, 0, 0)))))
            renderer.render(openScene, camera)
            let open = try await renderer.readPixels()
            #expect(!containsPixel(open, xRange: 72...88, yRange: 58...70, where: isRed))
            #expect(containsPixel(open, xRange: 40...56, yRange: 58...70, where: isRed))
            #expect(containsPixel(open, xRange: 58...70, yRange: 90...102, where: isRed))

            let loopScene = makeObjectScene()
            let loopGeometry = makeLineGeometry(positions: positions)
            loopScene.add(LineLoop(loopGeometry, LineBasicMaterial(parameters: .init(color: Color(1, 0, 0)))))
            renderer.render(loopScene, camera)
            let loop = try await renderer.readPixels()
            #expect(containsPixel(loop, xRange: 72...88, yRange: 58...70, where: isRed))
        }

        @Test("Indexed line geometry follows its index buffer")
        func indexedLine() async throws {
            let renderer = try makeObjectRenderer()
            let camera = makeObjectOrthoCamera()
            let positions: [CGFloat] = [-1, 0, 0, 0, 1, 0, 1, 0, 0]

            let indexedScene = makeObjectScene()
            let indexedGeometry = makeLineGeometry(positions: positions, indices: [2, 0, 1])
            indexedScene.add(
                Line(indexedGeometry, LineBasicMaterial(parameters: .init(color: Color(1, 0, 0))))
            )
            renderer.render(indexedScene, camera)
            let indexed = try await renderer.readPixels()
            #expect(containsPixel(indexed, xRange: 56...72, yRange: 58...70, where: isRed))

            let sequentialScene = makeObjectScene()
            let sequentialGeometry = makeLineGeometry(positions: positions)
            sequentialScene.add(
                Line(sequentialGeometry, LineBasicMaterial(parameters: .init(color: Color(1, 0, 0))))
            )
            renderer.render(sequentialScene, camera)
            let sequential = try await renderer.readPixels()
            #expect(!containsPixel(sequential, xRange: 58...70, yRange: 60...68, where: isRed))
        }

        @Test("Line vertex colors modulate the line color")
        func lineVertexColors() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let geometry = makeLineGeometry(
                positions: [-1, 0, 0, 1, 0, 0],
                colors: [0, 0, 1, 0, 0, 1],
            )
            let material = LineBasicMaterial(
                parameters: .init(
                    vertexColors: true,
                    color: Color(1, 1, 1),
                )
            )
            scene.add(Line(geometry, material))
            renderer.render(scene, makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(
                containsPixel(readback, xRange: 60...68, yRange: 60...68) { pixel in
                    pixel == [0, 0, 255, 255]
                }
            )
        }

        @Test("Points render a colored point and size increases coverage")
        func pointsAndSize() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let geometry = makeLineGeometry(positions: [0, 0, 0])
            let material = PointsMaterial(parameters: .init(color: Color(1, 0, 0), size: 4))
            let points = Points(geometry, material)
            scene.add(points)
            let camera = makeObjectOrthoCamera()

            renderer.render(scene, camera)
            let small = try await renderer.readPixels()
            #expect(objectPixel(small, 64, 64) == [255, 0, 0, 255])
            #expect(objectPixel(small, 69, 64) == [0, 255, 0, 255])
            let smallCount = countPixels(small) { $0 == [255, 0, 0, 255] }
            #expect(smallCount > 0)

            material.size = 12
            renderer.render(scene, camera)
            let large = try await renderer.readPixels()
            #expect(objectPixel(large, 64, 64) == [255, 0, 0, 255])
            #expect(objectPixel(large, 69, 64) == [255, 0, 0, 255])
            #expect(objectPixel(large, 64, 100) == [0, 255, 0, 255])
            let largeCount = countPixels(large) { $0 == [255, 0, 0, 255] }
            #expect(largeCount > smallCount * 3)
        }

        @Test("PointsMaterial map changes the point color")
        func pointsMap() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let geometry = makeLineGeometry(positions: [0, 0, 0])
            let material = PointsMaterial(parameters: .init(color: Color(1, 1, 1), size: 10))
            scene.add(Points(geometry, material))
            let camera = makeObjectOrthoCamera()

            material.map = solidTexture(red: 0, green: 0, blue: 1)
            renderer.render(scene, camera)
            let mapped = try await renderer.readPixels()
            #expect(objectPixel(mapped, 64, 64) == [0, 0, 255, 255])
            #expect(renderer.sceneRenderer.textureCacheCount == 1)

            material.map = nil
            renderer.render(scene, camera)
            let unmapped = try await renderer.readPixels()
            #expect(objectPixel(unmapped, 64, 64) == [255, 255, 255, 255])
        }

        @Test("Points map samples the point coordinate with upright texture orientation")
        func pointsMapOrientation() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let geometry = makeLineGeometry(positions: [0, 0, 0])
            let material = PointsMaterial(
                parameters: .init(
                    color: Color(1, 1, 1),
                    size: 64,
                )
            )
            material.map = quadrantTexture()
            scene.add(Points(geometry, material))
            renderer.render(scene, makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()
            #expect(objectPixel(readback, 40, 40) == [255, 0, 0, 255])
            #expect(objectPixel(readback, 88, 40) == [0, 255, 0, 255])
            #expect(objectPixel(readback, 40, 88) == [0, 0, 255, 255])
            #expect(objectPixel(readback, 88, 88) == [255, 255, 0, 255])
        }

        @Test("Points sizeAttenuation shrinks points with perspective distance")
        func pointsSizeAttenuation() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let geometry = makeLineGeometry(positions: [0, 0, 0])
            let material = PointsMaterial(
                parameters: .init(
                    color: Color(1, 0, 0),
                    size: 0.5,
                    sizeAttenuation: true,
                )
            )
            let points = Points(geometry, material)
            scene.add(points)
            let camera = makeObjectPerspectiveCamera()

            renderer.render(scene, camera)
            let near = try await renderer.readPixels()
            let nearCount = countPixels(near) { $0 == [255, 0, 0, 255] }
            #expect(nearCount > 0)

            points.position.z = -5
            renderer.render(scene, camera)
            let far = try await renderer.readPixels()
            let farCount = countPixels(far) { $0 == [255, 0, 0, 255] }
            #expect(farCount > 0)
            #expect(nearCount > farCount)
        }

        @Test("Points vertex colors modulate the point color")
        func pointsVertexColors() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let geometry = makeLineGeometry(
                positions: [0, 0, 0],
                colors: [0, 1, 1],
            )
            let material = PointsMaterial(
                parameters: .init(
                    vertexColors: true,
                    color: Color(1, 1, 1),
                    size: 8,
                )
            )
            scene.add(Points(geometry, material))
            renderer.render(scene, makeObjectOrthoCamera())
            #expect(objectPixel(try await renderer.readPixels(), 64, 64) == [0, 255, 255, 255])
        }

        @Test("Sprite renders a centered billboard with color, opacity, and map")
        func spriteColorOpacityAndMap() async throws {
            let renderer = try makeObjectRenderer()
            let camera = makeObjectOrthoCamera()

            let colorScene = makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            colorScene.add(Sprite(material))
            renderer.render(colorScene, camera)
            let colored = try await renderer.readPixels()
            #expect(objectPixel(colored, 64, 64) == [255, 0, 0, 255])
            #expect(objectPixel(colored, 56, 64) == [255, 0, 0, 255])
            #expect(objectPixel(colored, 52, 52) == [255, 0, 0, 255])
            #expect(objectPixel(colored, 44, 64) == [0, 255, 0, 255])
            #expect(objectPixel(colored, 64, 44) == [0, 255, 0, 255])

            let opacityScene = makeObjectScene(background: Color(0, 0, 1))
            let opacityMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.5,
                    transparent: true,
                    color: Color(1, 0, 0),
                )
            )
            opacityScene.add(Sprite(opacityMaterial))
            renderer.render(opacityScene, camera)
            let blended = objectPixel(try await renderer.readPixels(), 64, 64)
            let expected = UInt8((LinearToSRGB(0.5) * 255).rounded())
            #expect(abs(Int(blended[0]) - Int(expected)) <= 1)
            #expect(blended[1] == 0)
            #expect(abs(Int(blended[2]) - Int(expected)) <= 1)
            #expect(blended[3] == 255)

            let mapScene = makeObjectScene(background: Color(0, 0, 1))
            let mapMaterial = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 1, 1),
                    map: solidTexture(red: 1, green: 1, blue: 0),
                )
            )
            mapScene.add(Sprite(mapMaterial))
            renderer.render(mapScene, camera)
            let mapped = try await renderer.readPixels()
            #expect(objectPixel(mapped, 64, 64) == [255, 255, 0, 255])
            #expect(renderer.sceneRenderer.textureCacheCount >= 1)
        }

        @Test("Sprite rotation rotates the billboard quad")
        func spriteRotation() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            scene.add(Sprite(material))
            let camera = makeObjectOrthoCamera()

            renderer.render(scene, camera)
            let unrotated = try await renderer.readPixels()
            #expect(objectPixel(unrotated, 50, 50) == [255, 0, 0, 255])
            #expect(objectPixel(unrotated, 82, 64) == [0, 255, 0, 255])

            material.rotation = CGFloat.pi / 4
            renderer.render(scene, camera)
            let rotated = try await renderer.readPixels()
            #expect(objectPixel(rotated, 64, 64) == [255, 0, 0, 255])
            #expect(objectPixel(rotated, 50, 50) == [0, 255, 0, 255])
            #expect(objectPixel(rotated, 82, 64) == [255, 0, 0, 255])
        }

        @Test("Sprite center shifts the billboard anchor")
        func spriteCenter() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            let sprite = Sprite(material)
            scene.add(sprite)
            let camera = makeObjectOrthoCamera()

            renderer.render(scene, camera)
            let centered = try await renderer.readPixels()
            #expect(objectPixel(centered, 80, 48) == [0, 255, 0, 255])

            sprite.center.set(0, 0)
            renderer.render(scene, camera)
            let anchored = try await renderer.readPixels()
            #expect(objectPixel(anchored, 80, 48) == [255, 0, 0, 255])
            #expect(objectPixel(anchored, 48, 48) == [0, 255, 0, 255])
            #expect(objectPixel(anchored, 80, 80) == [0, 255, 0, 255])
        }

        @Test("Sprite scale enlarges the billboard region")
        func spriteScale() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            let sprite = Sprite(material)
            scene.add(sprite)
            let camera = makeObjectOrthoCamera()

            renderer.render(scene, camera)
            let small = try await renderer.readPixels()
            #expect(objectPixel(small, 56, 64) == [255, 0, 0, 255])
            #expect(objectPixel(small, 40, 64) == [0, 255, 0, 255])

            sprite.scale.set(2, 2, 1)
            renderer.render(scene, camera)
            let large = try await renderer.readPixels()
            #expect(objectPixel(large, 64, 64) == [255, 0, 0, 255])
            #expect(objectPixel(large, 40, 64) == [255, 0, 0, 255])
            #expect(objectPixel(large, 100, 64) == [0, 255, 0, 255])
        }

        @Test("Sprite sizeAttenuation controls perspective size scaling")
        func spriteSizeAttenuation() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene()
            let material = SpriteMaterial(
                parameters: .init(
                    transparent: false,
                    color: Color(1, 0, 0),
                )
            )
            let sprite = Sprite(material)
            sprite.scale.set(0.25, 0.25, 1)
            scene.add(sprite)
            let camera = makeObjectPerspectiveCamera()

            material.sizeAttenuation = false
            renderer.render(scene, camera)
            let nearConstant = countPixels(try await renderer.readPixels()) { $0 == [255, 0, 0, 255] }
            sprite.position.z = -3
            renderer.render(scene, camera)
            let farConstant = countPixels(try await renderer.readPixels()) { $0 == [255, 0, 0, 255] }
            #expect(nearConstant > 0)
            #expect(farConstant > 0)
            #expect(abs(nearConstant - farConstant) <= max(12, nearConstant / 8))

            material.sizeAttenuation = true
            sprite.position.z = 0
            renderer.render(scene, camera)
            let nearAttenuated = countPixels(try await renderer.readPixels()) { $0 == [255, 0, 0, 255] }
            sprite.position.z = -3
            renderer.render(scene, camera)
            let farAttenuated = countPixels(try await renderer.readPixels()) { $0 == [255, 0, 0, 255] }
            #expect(nearAttenuated > farAttenuated)
        }

        @Test("Transparent sprites render back to front")
        func transparentSprites() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene(background: Color(0, 0, 0))
            let nearMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.5,
                    transparent: true,
                    color: Color(1, 0, 0),
                )
            )
            let farMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.5,
                    transparent: true,
                    color: Color(0, 1, 0),
                )
            )
            let near = Sprite(nearMaterial)
            near.position.set(0, 0, 0.5)
            let far = Sprite(farMaterial)
            far.position.set(0, 0, -1)
            scene.add(near, far)
            renderer.render(scene, makeObjectOrthoCamera())
            let blended = objectPixel(try await renderer.readPixels(), 64, 64)
            let expectedRed = UInt8((LinearToSRGB(0.5) * 255).rounded())
            let expectedGreen = UInt8((LinearToSRGB(0.25) * 255).rounded())
            #expect(abs(Int(blended[0]) - Int(expectedRed)) <= 1)
            #expect(abs(Int(blended[1]) - Int(expectedGreen)) <= 1)
            #expect(blended[2] == 0)
            #expect(blended[3] == 255)
        }

        @Test("Alpha test discards line, points, and sprite fragments")
        func alphaTestObjects() async throws {
            let renderer = try makeObjectRenderer()
            let camera = makeObjectOrthoCamera()

            let lineScene = makeObjectScene()
            let lineGeometry = makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0])
            let lineMaterial = LineBasicMaterial(
                parameters: .init(
                    opacity: 0.25,
                    alphaTest: 0.5,
                    color: Color(1, 0, 0),
                )
            )
            lineScene.add(Line(lineGeometry, lineMaterial))
            renderer.render(lineScene, camera)
            let line = try await renderer.readPixels()
            #expect(!containsPixel(line, xRange: 30...98, yRange: 58...70, where: isRed))

            let pointsScene = makeObjectScene()
            let pointsGeometry = makeLineGeometry(positions: [0, 0, 0])
            let pointsMaterial = PointsMaterial(
                parameters: .init(
                    opacity: 0.25,
                    alphaTest: 0.5,
                    color: Color(1, 0, 0),
                    size: 10,
                )
            )
            pointsScene.add(Points(pointsGeometry, pointsMaterial))
            renderer.render(pointsScene, camera)
            let points = try await renderer.readPixels()
            #expect(!containsPixel(points, xRange: 50...78, yRange: 50...78, where: isRed))

            let spriteScene = makeObjectScene()
            let spriteMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.25,
                    transparent: false,
                    alphaTest: 0.5,
                    color: Color(1, 0, 0),
                )
            )
            spriteScene.add(Sprite(spriteMaterial))
            renderer.render(spriteScene, camera)
            let sprite = try await renderer.readPixels()
            #expect(!containsPixel(sprite, xRange: 0...127, yRange: 0...127, where: isRed))
        }

        @Test("Line applies scene fog")
        func lineFog() async throws {
            let renderer = try makeObjectRenderer()
            let scene = makeObjectScene(background: Color(0, 0, 1))
            let geometry = makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0])
            scene.add(Line(geometry, LineBasicMaterial(parameters: .init(color: Color(1, 1, 1)))))
            scene.fog = Fog(Color(1, 0, 0), 2, 8)
            renderer.render(scene, makeObjectOrthoCamera())
            let readback = try await renderer.readPixels()
            let expected = UInt8((LinearToSRGB(0.5) * 255).rounded())
            let fogged = containsPixel(readback, xRange: 60...68, yRange: 60...68) { pixel in
                pixel[0] == 255
                    && abs(Int(pixel[1]) - Int(expected)) <= 3
                    && abs(Int(pixel[2]) - Int(expected)) <= 3
            }
            #expect(fogged)
        }

        @Test("Hidden lines, points, sprites, and parent subtrees are skipped")
        func hiddenObjects() async throws {
            let renderer = try makeObjectRenderer()
            let camera = makeObjectOrthoCamera()

            let scene = makeObjectScene()
            let line = Line(
                makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0]),
                LineBasicMaterial(parameters: .init(color: Color(1, 0, 0))),
            )
            line.visible = false
            let points = Points(
                makeLineGeometry(positions: [0, 0, 0]),
                PointsMaterial(parameters: .init(color: Color(1, 0, 0), size: 12)),
            )
            points.visible = false
            let sprite = Sprite(SpriteMaterial(parameters: .init(color: Color(1, 0, 0))))
            sprite.visible = false
            scene.add(line, points, sprite)
            renderer.render(scene, camera)
            let hidden = try await renderer.readPixels()
            #expect(objectPixel(hidden, 64, 64) == [0, 255, 0, 255])
            #expect(countPixels(hidden) { $0 == [255, 0, 0, 255] } == 0)

            let groupScene = makeObjectScene()
            let group = Group()
            group.visible = false
            let groupedLine = Line(
                makeLineGeometry(positions: [-1, 0, 0, 1, 0, 0]),
                LineBasicMaterial(parameters: .init(color: Color(1, 0, 0))),
            )
            let groupedSprite = Sprite(SpriteMaterial(parameters: .init(color: Color(1, 0, 0))))
            group.add(groupedLine, groupedSprite)
            groupScene.add(group)
            renderer.render(groupScene, camera)
            let grouped = try await renderer.readPixels()
            #expect(objectPixel(grouped, 64, 64) == [0, 255, 0, 255])
            #expect(countPixels(grouped) { $0 == [255, 0, 0, 255] } == 0)

            let materialScene = makeObjectScene()
            let hiddenSpriteMaterial = SpriteMaterial(parameters: .init(color: Color(1, 0, 0)))
            hiddenSpriteMaterial.visible = false
            materialScene.add(Sprite(hiddenSpriteMaterial))
            renderer.render(materialScene, camera)
            #expect(objectPixel(try await renderer.readPixels(), 64, 64) == [0, 255, 0, 255])
        }
    }
#endif
