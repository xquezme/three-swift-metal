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
    import ThreeTextures

    @MainActor
    @Suite("MaskPass")
    struct MaskPassTests {
        private func camera() -> OrthographicCamera {
            let camera = OrthographicCamera(-1, 1, 1, -1, 0.1, 100)
            camera.position.set(0, 0, 5)
            return camera
        }

        private func readback(_ renderer: MetalRenderer, _ target: MetalRenderTarget) throws -> MetalReadback {
            try renderer.readRenderTargetPixels(target)
        }

        private func pixel(_ image: MetalReadback, _ x: Int, _ y: Int) -> [UInt8] {
            let offset = (y * image.width + x) * 4
            return Array(image.pixels[offset..<(offset + 4)])
        }

        @Test("Mask pass limits later draws and clear mask pass restores full writes")
        func mask() throws {
            let renderer = try makeTestRenderer(width: 32, height: 32)
            let readBuffer = try MetalRenderTarget(width: 32, height: 32, depthFormat: .depth32Float_stencil8)
            let writeBuffer = try MetalRenderTarget(width: 32, height: 32, depthFormat: .depth32Float_stencil8)
            renderer.setRenderTarget(writeBuffer)
            renderer.setClearColor(Color(0, 0, 0), alpha: 1)
            renderer.clear()

            let maskScene = Scene()
            let maskMaterial = MeshBasicMaterial()
            maskMaterial.color = Color(1, 0, 0)
            maskMaterial.depthTest = false
            let maskMesh = Mesh(PlaneGeometry(1, 1), maskMaterial)
            maskMesh.position.set(-0.5, 0, 0)
            maskMesh.scale.set(0.5, 0.5, 0.5)
            maskScene.add(maskMesh)

            let maskPass = MaskPass(scene: maskScene, camera: camera())
            #expect(maskPass.clear)
            #expect(!maskPass.needsSwap)
            maskPass.render(
                renderer: renderer,
                writeBuffer: writeBuffer,
                readBuffer: readBuffer,
                deltaTime: 0,
                maskActive: false,
            )

            renderer.autoClear = false
            renderer.setRenderTarget(writeBuffer)
            let drawScene = Scene()
            let drawMaterial = MeshBasicMaterial()
            drawMaterial.color = Color(0, 0, 1)
            drawMaterial.depthTest = false
            drawScene.add(Mesh(PlaneGeometry(2, 2), drawMaterial))
            renderer.render(drawScene, camera())
            let masked = try readback(renderer, writeBuffer)
            #expect(pixel(masked, 8, 16) == [0, 0, 255, 255])
            #expect(pixel(masked, 24, 16) == [0, 0, 0, 255])

            let clearPass = ClearMaskPass()
            #expect(!clearPass.needsSwap)
            clearPass.render(
                renderer: renderer,
                writeBuffer: writeBuffer,
                readBuffer: readBuffer,
                deltaTime: 0,
                maskActive: true,
            )
            let greenMaterial = MeshBasicMaterial()
            greenMaterial.color = Color(0, 1, 0)
            greenMaterial.depthTest = false
            let greenScene = Scene()
            greenScene.add(Mesh(PlaneGeometry(2, 2), greenMaterial))
            renderer.render(greenScene, camera())
            let unmasked = try readback(renderer, writeBuffer)
            #expect(pixel(unmasked, 8, 16) == [0, 255, 0, 255])
            #expect(pixel(unmasked, 24, 16) == [0, 255, 0, 255])
        }
        @Test("Composer preserves unmasked previous buffer across masked pass swap")
        func composerMask() throws {
            let renderer = try makeTestRenderer(width: 32, height: 32)
            let template = try MetalRenderTarget(width: 32, height: 32, depthFormat: .depth32Float_stencil8)
            let composer = try EffectComposer(renderer: renderer, renderTarget: template)
            composer.renderToScreen = false
            let cam = camera()

            let baseScene = Scene()
            let red = MeshBasicMaterial()
            red.color = Color(1, 0, 0)
            baseScene.add(Mesh(PlaneGeometry(2, 2), red))
            composer.addPass(RenderPass(scene: baseScene, camera: cam))

            let maskScene = Scene()
            let maskMaterial = MeshBasicMaterial()
            maskMaterial.depthTest = false
            let maskMesh = Mesh(PlaneGeometry(1, 1), maskMaterial)
            maskMesh.position.set(-0.5, 0, 0)
            maskMesh.scale.set(0.5, 0.5, 0.5)
            maskScene.add(maskMesh)
            composer.addPass(MaskPass(scene: maskScene, camera: cam))

            let greenShader = ShaderPass.Shader(
                name: "Green",
                uniforms: ["tDiffuse": Uniform(Texture())],
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: "void main() { gl_FragColor = vec4(0.0, 1.0, 0.0, 1.0); }",
            )
            composer.addPass(ShaderPass(shader: greenShader))
            composer.addPass(ClearMaskPass())
            composer.render(deltaTime: 0)
            let image = try readback(renderer, composer.readBuffer)
            #expect(pixel(image, 8, 16) == [0, 255, 0, 255])
            #expect(pixel(image, 24, 16) == [255, 0, 0, 255])
            composer.dispose()
        }
    }
#endif
