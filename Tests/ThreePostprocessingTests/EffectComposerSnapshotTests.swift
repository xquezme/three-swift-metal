#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeMaterials
    import ThreeMath
    import ThreeObjects
    import ThreePostprocessing
    import ThreeRenderMetal
    import ThreeSnapshotTesting
    import ThreeTextures
    import CoreGraphics

    @MainActor
    @Suite("EffectComposerSnapshots")
    struct EffectComposerSnapshotTests {
        @Test("Composer grayscale scene snapshot")
        func grayscaleScene() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0, 0.25, 0.5)

            let red = MeshBasicMaterial(parameters: .init(color: 0xff0000))
            let box = Mesh(BoxGeometry(1, 1, 1), red)
            box.position.set(-0.9, 0, 0)
            box.rotation.y = 0.5
            box.rotation.x = 0.3

            let blue = MeshBasicMaterial(parameters: .init(color: 0x0000ff))
            let backBox = Mesh(BoxGeometry(1, 1, 1), blue)
            backBox.position.set(0.9, 0.2, -1.5)
            backBox.scale.set(1.2, 1.2, 1.2)
            scene.add(box, backBox)

            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0, 6)

            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(RenderPass(scene: scene, camera: camera))
            composer.addPass(
                ShaderPass(
                    shader: ShaderPass.Shader(
                        name: "GrayscaleShader",
                        uniforms: [
                            "tDiffuse": Uniform(Texture()),
                            "amount": Uniform(CGFloat(0.5)),
                        ],
                        fragmentShader: testGrayscaleFragmentShader,
                    )
                )
            )
            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
            let store = SnapshotStore.standard(file: #filePath)
            try store.verify(
                bitmap,
                named: "composer-grayscale-scene",
                module: "ThreePostprocessingTests",
                file: #filePath,
            )
        }

        @Test("Composer bloom pipeline snapshot")
        func bloomPipeline() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = Scene()
            scene.background = Color(0.01, 0.02, 0.05)

            let white = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let centerBox = Mesh(BoxGeometry(0.5, 0.5, 0.5), white)
            centerBox.rotation.set(0.4, 0.6, 0.2)
            scene.add(centerBox)

            let warm = MeshBasicMaterial(parameters: .init(color: 0xff5533))
            let sideBox = Mesh(BoxGeometry(0.4, 0.4, 0.4), warm)
            sideBox.position.set(-1.1, -0.5, -0.5)
            sideBox.rotation.y = 0.8
            scene.add(sideBox)

            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0, 5)

            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(RenderPass(scene: scene, camera: camera))
            composer.addPass(
                UnrealBloomPass(
                    resolution: Vector2(1024, 1024),
                    strength: 0.2,
                    radius: 0.2,
                    threshold: 0.5,
                )
            )
            composer.addPass(OutputPass())
            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
            let store = SnapshotStore.standard(file: #filePath)
            try store.verify(
                bitmap,
                named: "composer-bloom-pipeline",
                module: "ThreePostprocessingTests",
                file: #filePath,
            )
        }

        @Test("Composer halftone pipeline snapshot")
        func halftonePipeline() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(
                offscreenWidth: 1024,
                offscreenHeight: 1024,
                parameters: .init(antialias: true),
            )
            let scene = makeTestToneScene(top: Color(0.9, 0.2, 0.1), bottom: Color(0.1, 0.3, 0.9))
            let camera = PerspectiveCamera(45, 1, 0.1, 100)
            camera.position.set(0, 0, 5)

            let composer = try EffectComposer(renderer: renderer)
            composer.addPass(RenderPass(scene: scene, camera: camera))
            composer.addPass(HalftonePass(params: .init(radius: 5, greyscale: false)))
            composer.addPass(VignettePass())
            composer.addPass(OutputPass())
            composer.render(deltaTime: 0)

            let readback = try await renderer.readPixels()
            let bitmap = SnapshotBitmap(width: readback.width, height: readback.height, pixels: readback.pixels)
            let store = SnapshotStore.standard(file: #filePath)
            try store.verify(
                bitmap,
                named: "composer-halftone-pipeline",
                module: "ThreePostprocessingTests",
                file: #filePath,
            )
        }
    }
#endif
