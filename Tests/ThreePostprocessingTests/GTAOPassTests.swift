import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreePostprocessing
import ThreeRenderMetal
import ThreeTextures

#if canImport(Metal)
    import Metal
#endif

@MainActor
private func expectGBuffer(
    _ pass: GTAOPass,
    depth: Texture?,
    normal: Texture?,
) {
    #expect((pass.gtaoMaterial.uniforms["tDepth"]?.value as? Texture) === depth)
    #expect((pass.pdMaterial.uniforms["tDepth"]?.value as? Texture) === depth)
    #expect((pass.depthRenderMaterial.uniforms["tDepth"]?.value as? Texture) === depth)
    #expect((pass.gtaoMaterial.uniforms["tNormal"]?.value as? Texture) === normal)
    #expect((pass.pdMaterial.uniforms["tNormal"]?.value as? Texture) === normal)
}

/// Tests GTAO pass inputs, rendering, denoising, and preview output.
@MainActor
@Suite("GTAOPass")
struct GTAOPassTests {
    @Test("external construction, resize, and disposal preserve caller ownership")
    func externalConstructionResizeDisposal() throws {
        let depth = DepthTexture(32, 32)
        let normal = Texture()
        var disposed = 0
        depth.addEventListener("dispose") { _ in disposed += 1 }
        normal.addEventListener("dispose") { _ in disposed += 1 }

        let pass = GTAOPass(
            scene: Scene(),
            camera: PerspectiveCamera(),
            width: 32,
            height: 32,
            parameters: .init(depthTexture: depth, normalTexture: normal),
        )

        expectGBuffer(pass, depth: depth, normal: normal)
        #expect(!pass._renderGBuffer)
        #expect(pass.normalRenderTarget == nil)
        pass.setSize(width: 64, height: 48)
        #expect(depth.width == 32 && depth.height == 32)
        let resolution = try #require(pass.gtaoMaterial.uniforms["resolution"]?.value as? Vector2)
        #expect(resolution.x == 64 && resolution.y == 48)
        #expect(pass.pdRenderTarget?.width == 64)
        pass.dispose()
        #expect(disposed == 0)
        depth.dispose()
        normal.dispose()
    }

    @Test("internal to external to internal restores inputs and reuses the owned target")
    func modeSwitchingReusesInternalTarget() throws {
        let pass = GTAOPass(
            scene: Scene(),
            camera: PerspectiveCamera(),
            width: 32,
            height: 32,
        )
        let target = try #require(pass.normalRenderTarget)
        var disposed = 0
        target.texture.addEventListener("dispose") { _ in disposed += 1 }
        expectGBuffer(pass, depth: target.depthTextureView, normal: target.texture)
        #expect(pass._renderGBuffer)

        let depth = DepthTexture(32, 32)
        let normal = Texture()
        let versions = [pass.gtaoMaterial.version, pass.pdMaterial.version]
        pass.setGBuffer(depth)
        expectGBuffer(pass, depth: depth, normal: nil)
        #expect(pass.gtaoMaterial.defines["NORMAL_VECTOR_TYPE"] == "0")
        #expect(pass.pdMaterial.defines["NORMAL_VECTOR_TYPE"] == "0")
        #expect(pass.gtaoMaterial.version > versions[0])
        #expect(pass.pdMaterial.version > versions[1])

        pass.setGBuffer(depth, normalTexture: normal)
        expectGBuffer(pass, depth: depth, normal: normal)

        pass.setGBuffer()
        pass.setGBuffer()
        #expect(pass.normalRenderTarget === target)
        #expect(disposed == 0)
        #expect(pass._renderGBuffer)
        expectGBuffer(pass, depth: target.depthTextureView, normal: target.texture)
        #expect(pass.gtaoMaterial.defines["NORMAL_VECTOR_TYPE"] == "1")
        #expect(pass.pdMaterial.defines["NORMAL_VECTOR_TYPE"] == "1")

        pass.dispose()
        #expect(disposed == 1)
        depth.dispose()
        normal.dispose()
    }

    @Test("depth-only input and lazy internal allocation after resize")
    func depthOnlyInputAndLazyAllocation() throws {
        let depth = DepthTexture(32, 32)
        let pass = GTAOPass(
            scene: Scene(),
            camera: PerspectiveCamera(),
            width: 32,
            height: 32,
            parameters: .init(depthTexture: depth),
        )
        expectGBuffer(pass, depth: depth, normal: nil)
        #expect(pass.gtaoMaterial.defines["NORMAL_VECTOR_TYPE"] == "0")
        #expect(pass.pdMaterial.defines["NORMAL_VECTOR_TYPE"] == "0")
        #expect(pass.normalRenderTarget == nil)

        pass.setSize(width: 64, height: 48)
        #expect(pass.normalRenderTarget == nil)
        pass.setGBuffer()
        let target = try #require(pass.normalRenderTarget)
        #expect(target.width == 64 && target.height == 48)
        expectGBuffer(pass, depth: target.depthTextureView, normal: target.texture)
        #expect(pass.gtaoMaterial.defines["NORMAL_VECTOR_TYPE"] == "1")
        #expect(pass.gtaoMap === pass.pdRenderTarget?.texture)

        pass.dispose()
        depth.dispose()
    }

    @Test("browser previews follow external, depth-only and internal inputs")
    func browserPreviews() throws {
        #if canImport(Metal)
            guard MTLCreateSystemDefaultDevice() != nil else { return }
            let renderer = try MetalRenderer(offscreenWidth: 4, offscreenHeight: 4)
            let camera = PerspectiveCamera(50, 1, 1, 11)
            let depth = DataTexture(data: Data([153, 0, 0, 255]), width: 1, height: 1)
            let normal = DataTexture(data: Data([64, 128, 192, 51]), width: 1, height: 1)
            depth.needsUpdate = true
            normal.needsUpdate = true
            let pass = GTAOPass(
                scene: Scene(),
                camera: camera,
                width: 4,
                height: 4,
                parameters: .init(depthTexture: depth, normalTexture: normal),
            )
            let target = try MetalRenderTarget(
                width: 4,
                height: 4,
                pixelFormat: .rgba8Unorm,
                depthFormat: .invalid,
            )
            func checkPreview(_ output: Int, _ expected: [UInt8], _ message: String) throws {
                pass.output = output
                pass.render(
                    renderer: renderer,
                    writeBuffer: target,
                    readBuffer: target,
                    deltaTime: 0,
                    maskActive: false,
                )
                let readback = try renderer.readRenderTargetPixels(target)
                let pixel = testPixel(readback, 2, 2)
                let matches = expected.enumerated().allSatisfy { index, value in
                    abs(Int(pixel[index]) - Int(value)) <= 1
                }
                #expect(matches, "\(message): \(pixel)")
            }
            try checkPreview(2, [224, 224, 224, 255], "External depth preview")
            try checkPreview(3, [64, 128, 192, 51], "External normal preview")
            pass.setGBuffer(depth)
            try checkPreview(3, [0, 0, 0, 0], "Depth-only normal preview is black")
            try checkPreview(2, [224, 224, 224, 255], "Depth preview restores red depth")
            pass.setGBuffer()
            try checkPreview(2, [0, 0, 0, 255], "Internal background depth preview")
            try checkPreview(3, [47, 47, 255, 255], "Internal background normal preview")
            pass.setGBuffer(depth, normalTexture: normal)
            try checkPreview(3, [64, 128, 192, 51], "External preview replaces the retained internal source")
            pass.dispose()
            target.dispose()
            depth.dispose()
            normal.dispose()
        #endif
    }

    @Test("GTAO shader parameters update defines and uniforms")
    func shaderParameters() {
        let pass = GTAOPass(
            scene: Scene(),
            camera: PerspectiveCamera(),
            width: 16,
            height: 16,
        )
        #expect(pass.gtaoNoiseTexture.width == 5 && pass.gtaoNoiseTexture.height == 5)
        #expect(pass.pdNoiseTexture.width == 64 && pass.pdNoiseTexture.height == 64)
        #expect((pass.gtaoMaterial.uniforms["tNoise"]?.value as? Texture) === pass.gtaoNoiseTexture)
        #expect((pass.pdMaterial.uniforms["tNoise"]?.value as? Texture) === pass.pdNoiseTexture)
        #expect(pass.pdMaterial.uniforms["lumaPhi"]?.value as? CGFloat == 10)
        #expect(pass.pdMaterial.uniforms["depthPhi"]?.value as? CGFloat == 2)
        #expect(pass.pdMaterial.uniforms["normalPhi"]?.value as? CGFloat == 3)
        #expect(pass.pdMaterial.uniforms["radius"]?.value as? CGFloat == 8)

        let gtaoVersion = pass.gtaoMaterial.version
        pass.updateGtaoMaterial(
            radius: 0.5,
            distanceExponent: 2,
            thickness: 0.5,
            distanceFallOff: 3,
            scale: 2,
            samples: 8,
            screenSpaceRadius: true,
        )
        #expect(pass.gtaoMaterial.uniforms["radius"]?.value as? CGFloat == 0.5)
        #expect(pass.gtaoMaterial.uniforms["distanceExponent"]?.value as? CGFloat == 2)
        #expect(pass.gtaoMaterial.uniforms["thickness"]?.value as? CGFloat == 0.5)
        #expect(pass.gtaoMaterial.uniforms["distanceFallOff"]?.value as? CGFloat == 3)
        #expect(pass.gtaoMaterial.uniforms["scale"]?.value as? CGFloat == 2)
        #expect(pass.gtaoMaterial.defines["SAMPLES"] == "8")
        #expect(pass.gtaoMaterial.defines["SCREEN_SPACE_RADIUS"] == "1")
        #expect(pass.gtaoMaterial.version > gtaoVersion)

        let pdVersion = pass.pdMaterial.version
        pass.updatePdMaterial(
            lumaPhi: 1,
            depthPhi: 2,
            normalPhi: 3,
            radius: 4,
            radiusExponent: 1,
            rings: 4,
            samples: 8,
        )
        #expect(pass.pdMaterial.uniforms["lumaPhi"]?.value as? CGFloat == 1)
        #expect(pass.pdRings == 4 && pass.pdRadiusExponent == 1 && pass.pdSamples == 8)
        #expect(pass.pdMaterial.defines["SAMPLES"] == "8")
        #expect(pass.pdMaterial.defines["SAMPLE_VECTORS"]?.hasPrefix("vec3[SAMPLES](") == true)
        #expect(pass.pdMaterial.version > pdVersion)

        let box = Box3(Vector3(-1, -1, -1), Vector3(1, 1, 1))
        pass.setSceneClipBox(box)
        #expect(pass.gtaoMaterial.defines["SCENE_CLIP_BOX"] == "1")
        #expect((pass.gtaoMaterial.uniforms["sceneBoxMin"]?.value as? Vector3) == Vector3(-1, -1, -1))
        #expect((pass.gtaoMaterial.uniforms["sceneBoxMax"]?.value as? Vector3) == Vector3(1, 1, 1))
        pass.setSceneClipBox(nil)
        #expect(pass.gtaoMaterial.defines["SCENE_CLIP_BOX"] == "0")
        pass.dispose()
    }

    @Test("GTAO, denoise, and blend outputs produce occlusion")
    func shaderChainOutputs() throws {
        #if canImport(Metal)
            guard MTLCreateSystemDefaultDevice() != nil else { return }
            let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
            let scene = Scene()
            scene.background = Color(0.25, 0.25, 0.25)
            let material = MeshBasicMaterial(parameters: .init(color: 0xffffff))
            let floor = Mesh(PlaneGeometry(2, 2), material)
            floor.rotation.x = -CGFloat.pi / 2
            floor.position.y = -0.5
            let leftBox = Mesh(BoxGeometry(0.5, 1, 0.5), material)
            leftBox.position.set(-0.3, 0, 0)
            let rightBox = Mesh(BoxGeometry(0.5, 1, 0.5), material)
            rightBox.position.set(0.3, 0, 0)
            scene.add(floor, leftBox, rightBox)

            let camera = PerspectiveCamera(50, 1, 0.1, 100)
            camera.position.set(0, 0.5, 3)
            camera.lookAt(Vector3(0, 0, 0))

            let pass = GTAOPass(scene: scene, camera: camera, width: 64, height: 64)
            let composer = try EffectComposer(renderer: renderer)
            composer.renderToScreen = false
            composer.addPass(RenderPass(scene: scene, camera: camera))
            composer.addPass(pass)

            func renderOutput(_ output: Int) throws -> MetalReadback {
                pass.output = output
                composer.render(deltaTime: 0)
                return try renderer.readRenderTargetPixels(composer.readBuffer)
            }

            let diffuse = try renderOutput(1)
            let ao = try renderOutput(4)
            let denoise = try renderOutput(5)
            let blended = try renderOutput(0)
            var occluded = 0
            var darkened = 0
            var denoiseChanged = 0
            for y in 0..<64 {
                for x in 0..<64 {
                    let aoPixel = testPixel(ao, x, y)
                    let denoisePixel = testPixel(denoise, x, y)
                    let diffusePixel = testPixel(diffuse, x, y)
                    let blendedPixel = testPixel(blended, x, y)
                    if aoPixel[0] < 250 || aoPixel[1] < 250 || aoPixel[2] < 250 {
                        occluded += 1
                    }
                    let maxDiffuse = diffusePixel[0...2].max() ?? 0
                    let maxBlended = blendedPixel[0...2].max() ?? 0
                    if Int(maxDiffuse) - Int(maxBlended) > 5 {
                        darkened += 1
                    }
                    if aoPixel != denoisePixel {
                        denoiseChanged += 1
                    }
                }
            }
            #expect(occluded > 0)
            #expect(darkened > 0)
            #expect(denoiseChanged > 0)
            #expect(pass.gtaoMap === pass.pdRenderTarget?.texture)
            pass.dispose()
        #endif
    }
}
