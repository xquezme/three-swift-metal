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

    @MainActor
    func makeTestRenderer(width: Int = 64, height: Int = 64) throws -> MetalRenderer {
        _ = try #require(MTLCreateSystemDefaultDevice())
        return try MetalRenderer(offscreenWidth: width, offscreenHeight: height)
    }

    @MainActor
    func makeTestOrthoCamera(
        left: CGFloat = -2,
        right: CGFloat = 2,
        top: CGFloat = 2,
        bottom: CGFloat = -2,
        position: Vector3 = Vector3(0, 0, 5),
    ) -> OrthographicCamera {
        let camera = OrthographicCamera(left, right, top, bottom, 0.1, 100)
        camera.position.copy(position)
        return camera
    }

    @MainActor
    func makeTestBoxScene(
        meshColor: Color = Color(1, 0, 0),
        background: Color = Color(0, 1, 0),
    ) -> Scene {
        let scene = Scene()
        scene.background = background
        let material = MeshBasicMaterial()
        material.color = meshColor
        scene.add(Mesh(BoxGeometry(1, 1, 1), material))
        return scene
    }

    @MainActor
    func makeTestToneScene(
        top: Color = Color(1, 0, 0),
        bottom: Color = Color(0, 0, 1),
    ) -> Scene {
        let scene = Scene()
        let topMaterial = MeshBasicMaterial()
        topMaterial.color = top
        let topMesh = Mesh(PlaneGeometry(4, 2), topMaterial)
        topMesh.position.set(0, 1, 0)
        let bottomMaterial = MeshBasicMaterial()
        bottomMaterial.color = bottom
        let bottomMesh = Mesh(PlaneGeometry(4, 2), bottomMaterial)
        bottomMesh.position.set(0, -1, 0)
        scene.add(topMesh, bottomMesh)
        return scene
    }

    @MainActor
    func makeTestSolidScene(_ color: Color = Color(1, 0, 0), size: CGFloat = 4) -> Scene {
        let scene = Scene()
        let material = MeshBasicMaterial()
        material.color = color
        scene.add(Mesh(PlaneGeometry(size, size), material))
        return scene
    }

    @MainActor
    func makeTestQuadrantTexture() -> Texture {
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

    func testPixel(_ readback: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
        let offset = (y * readback.width + x) * 4
        return Array(readback.pixels[offset..<(offset + 4)])
    }

    func testSRGBByte(_ linear: CGFloat) -> Int {
        Int((LinearToSRGB(max(0, min(1, linear))) * 255).rounded())
    }

    let testInvertFragmentShader = """
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 c = texture2D(tDiffuse, vUv);
            gl_FragColor = vec4(1.0 - c.r, 1.0 - c.g, 1.0 - c.b, c.a);
        }
        """

    let testSwapRedBlueFragmentShader = """
        uniform sampler2D tDiffuse;
        varying vec2 vUv;
        void main() {
            vec4 c = texture2D(tDiffuse, vUv);
            gl_FragColor = vec4(c.b, c.g, c.r, c.a);
        }
        """

    let testGrayscaleFragmentShader = """
        uniform sampler2D tDiffuse;
        uniform float amount;
        varying vec2 vUv;
        void main() {
            vec4 c = texture2D(tDiffuse, vUv);
            float gray = c.r * 0.299 + c.g * 0.587 + c.b * 0.114;
            gl_FragColor = vec4(
                c.r + (gray - c.r) * amount,
                c.g + (gray - c.g) * amount,
                c.b + (gray - c.b) * amount,
                c.a
            );
        }
        """
#endif
