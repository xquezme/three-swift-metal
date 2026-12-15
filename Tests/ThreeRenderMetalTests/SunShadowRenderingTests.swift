#if canImport(Metal)
    import Metal
    import Testing
    import ThreeCore
    import ThreeGeometries
    import ThreeHelpers
    import ThreeMaterials
    import ThreeMath
    import ThreeNodes
    import ThreeObjects
    import CoreGraphics
    @testable import ThreeRenderMetal

    @MainActor
    @Suite("SunShadowRendering")
    struct SunShadowRenderingTests {
        @Test("Renders two-cascade sun shadow atlas and samples it in a node material")
        func sunShadow() async throws {
            _ = try #require(MTLCreateSystemDefaultDevice())
            let renderer = try MetalRenderer(offscreenWidth: 96, offscreenHeight: 96)
            renderer.shadowMap.enabled = true
            let scene = Scene()
            scene.background = Color(0)
            let sun = ThreeObjects.SunLight(0xffffff, 1)
            sun.position.set(0, 8, 0)
            sun.castShadow = true
            sun.updateMatrixWorld()
            scene.add(sun)
            let sunShadowNode = ThreeHelpers.sunShadow(light: sun)
            let graph = sunShadowNode.setupShadow(builder: NodeBuilder())
            let planeMaterial = MeshBasicNodeMaterial()
            planeMaterial.fragmentNode = vec4(graph, graph, graph, float(1))
            let plane = Mesh(PlaneGeometry(20, 20), planeMaterial)
            plane.rotation.x = -CGFloat.pi / 2
            plane.receiveShadow = true
            scene.add(plane)
            let cube = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial(parameters: .init(color: 0xffffff)))
            cube.position.set(0, 1, 0)
            cube.castShadow = true
            scene.add(cube)
            let camera = PerspectiveCamera(40, 1, 0.1, 100)
            camera.position.set(0, 8, 8)
            camera.lookAt(Vector3(0, 0, 0))
            camera.updateMatrixWorld()
            renderer.render(scene, camera)
            #expect(renderer.lastShaderMaterialError == nil)
            let resolution = renderer.sceneRenderer.shadowMapResolution(for: sun)
            #expect(resolution?.width == 2048)
            #expect(resolution?.height == 1024)
            let readback = try await renderer.readPixels()
            var dark = 0
            var bright = 0
            var offset = 0
            while offset + 3 < readback.pixels.count {
                let value = Int(readback.pixels[offset])
                if value < 40 { dark += 1 }
                if value > 200 { bright += 1 }
                offset += 4
            }
            #expect(dark > 0)
            #expect(bright > 0)
            #expect(sun.shadow.cascadeData[0].x == -1e10)
        }
    }
#endif
