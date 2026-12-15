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
    import ThreeSnapshotTesting
    import ThreeTextures

    @MainActor
    private func snapshotGeometry(
        positions: [CGFloat],
        colors: [CGFloat]? = nil,
        colorItemSize: Int = 3,
    ) -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        if let colors {
            geometry.setAttribute("color", Float32BufferAttribute(colors, colorItemSize))
        }
        return geometry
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
        context.setFillColor(red: 1, green: 0.25, blue: 0.2, alpha: 1)
        context.fill(CGRect(x: 0, y: 1, width: 1, height: 1))
        context.setFillColor(red: 0.2, green: 0.9, blue: 0.55, alpha: 1)
        context.fill(CGRect(x: 1, y: 1, width: 1, height: 1))
        context.setFillColor(red: 0.25, green: 0.55, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
        context.setFillColor(red: 1, green: 0.85, blue: 0.2, alpha: 1)
        context.fill(CGRect(x: 1, y: 0, width: 1, height: 1))
        let texture = Texture(.cgImage(context.makeImage()!))
        texture.colorSpace = SRGBColorSpace
        texture.magFilter = .nearest
        texture.minFilter = .nearest
        texture.generateMipmaps = false
        return texture
    }

    @MainActor
    @Suite("SceneRenderObjectSnapshots")
    struct SceneRenderObjectSnapshotTests {
        private func verify(_ readback: MetalReadback, named name: String) throws {
            let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
            let store = SnapshotStore.standard(file: #filePath)
            try store.verify(
                bitmap,
                named: name,
                module: "ThreeRenderMetalTests",
                file: #filePath,
            )
        }

        @Test("Lines, points, and sprites scene snapshot")
        func linePointsSpriteScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0.03, 0.04, 0.08)

            let loopGeometry = snapshotGeometry(positions: [
                -0.75, 0.1, 0,
                0, 0.95, 0,
                0.75, 0.1, 0,
            ])
            let loop = LineLoop(
                loopGeometry,
                LineBasicMaterial(parameters: .init(color: 0x36d6ff)),
            )
            loop.position.set(-0.25, 0.05, 0)
            scene.add(loop)

            let segmentsGeometry = snapshotGeometry(
                positions: [
                    -1.25, -0.45, 0,
                    -0.35, -0.75, 0,
                    -0.35, -0.75, 0,
                    0.35, -0.35, 0,
                    0.35, -0.35, 0,
                    1.15, -0.65, 0,
                ],
                colors: [
                    1, 0.35, 0.1,
                    1, 0.55, 0.15,
                    1, 0.55, 0.15,
                    0.95, 0.75, 0.2,
                    0.95, 0.75, 0.2,
                    1, 0.35, 0.1,
                ],
            )
            let segments = LineSegments(
                segmentsGeometry,
                LineBasicMaterial(parameters: .init(vertexColors: true, color: 0xffffff)),
            )
            scene.add(segments)

            let pointGeometry = snapshotGeometry(positions: [
                -0.95, -0.95, 0,
                -0.45, -0.78, 0,
                0.05, -1.0, 0,
                0.55, -0.76, 0,
                1.0, -0.98, 0,
            ])
            let points = Points(
                pointGeometry,
                PointsMaterial(parameters: .init(color: 0xffd166, size: 0.5, sizeAttenuation: true)),
            )
            scene.add(points)

            let texturedMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.95,
                    transparent: true,
                    color: 0xffffff,
                    map: quadrantTexture(),
                )
            )
            let textured = Sprite(texturedMaterial)
            textured.position.set(0.95, 0.55, -0.2)
            textured.scale.set(1.1, 1.1, 1)
            textured.material.rotation = 0.25
            scene.add(textured)

            let badgeMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.85,
                    transparent: true,
                    color: 0xff4d6d,
                )
            )
            let badge = Sprite(badgeMaterial)
            badge.position.set(-1.0, 0.6, 0.3)
            badge.scale.set(0.55, 0.55, 1)
            badge.material.rotation = -0.4
            scene.add(badge)

            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0.35, 5)
            camera.lookAt(Vector3(0, 0, 0))
            renderer.render(scene, camera)
            try verify(try await renderer.readPixels(), named: "line-points-sprite-scene")
        }

        @Test("Sprite texture, rotation, scale, and opacity snapshot")
        func spriteBillboardScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0.02, 0.025, 0.05)

            let texturedMaterial = SpriteMaterial(
                parameters: .init(
                    transparent: true,
                    color: 0xffffff,
                    map: quadrantTexture(),
                )
            )
            let textured = Sprite(texturedMaterial)
            textured.position.set(-0.35, 0.35, 0)
            textured.scale.set(1.65, 1.65, 1)
            textured.material.rotation = CGFloat.pi / 6
            scene.add(textured)

            let cyanMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.7,
                    transparent: true,
                    color: 0x5fe3ff,
                )
            )
            let cyan = Sprite(cyanMaterial)
            cyan.position.set(0.85, -0.55, 0.2)
            cyan.scale.set(1.15, 0.75, 1)
            cyan.material.rotation = -0.5
            scene.add(cyan)

            let redMaterial = SpriteMaterial(
                parameters: .init(
                    opacity: 0.65,
                    transparent: true,
                    color: 0xff5964,
                )
            )
            let red = Sprite(redMaterial)
            red.position.set(0.75, 0.65, -0.4)
            red.scale.set(0.8, 0.8, 1)
            red.material.rotation = 0.7
            scene.add(red)

            let camera = OrthographicCamera(-2, 2, 2, -2, 0.1, 100)
            camera.position.set(0, 0, 5)
            renderer.render(scene, camera)
            try verify(try await renderer.readPixels(), named: "sprite-billboard-scene")
        }
    }
#endif
