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

@MainActor
@Suite("SSRPass")
struct SSRPassTests {
    @Test("Configures targets, modes, scaling, and disposal")
    func configuration() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let scene = Scene()
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        let pass = SSRPass(renderer: renderer, scene: scene, camera: camera, width: 64, height: 48)
        #expect(pass.width == 64)
        #expect(pass.height == 48)
        #expect(pass.beautyRenderTarget.width == 64)
        #expect(pass.normalRenderTarget.height == 48)
        #expect(pass.beautyRenderTarget.depthTextureView != nil)
        #expect(pass.ssrMaterial.uniforms["tDepth"]?.value as? Texture === pass.beautyRenderTarget.depthTextureView)
        #expect(pass.ssrMaterial.uniforms["tDiffuse"]?.value as? Texture === pass.beautyRenderTarget.texture)
        #expect(pass.ssrMaterial.defines["SELECTIVE"] == "false")
        #expect(pass.blurMaterial.uniforms["tDiffuse"]?.value as? Texture === pass.ssrRenderTarget.texture)
        #expect(pass.depthRenderMaterial.uniforms["cameraNear"]?.value as? CGFloat == 0.1)
        #expect(pass.copyMaterial.transparent)
        #expect(pass.clear)
        pass.resolutionScale = 0.5
        #expect(pass.ssrRenderTarget.width == 32)
        #expect(pass.blurRenderTarget.height == 24)
        #expect(pass.blurRenderTarget2.width == 32)
        #expect(pass.beautyRenderTarget.width == 64)
        let object = Object3D()
        pass.selects = [object]
        #expect(pass.selective)
        #expect(pass.ssrMaterial.defines["SELECTIVE"] == "true")
        pass.selects = nil
        #expect(!pass.selective)
        pass.bouncing = true
        #expect(pass.ssrMaterial.uniforms["tDiffuse"]?.value as? Texture === pass.prevRenderTarget.texture)
        pass.bouncing = false
        #expect(pass.ssrMaterial.uniforms["tDiffuse"]?.value as? Texture === pass.beautyRenderTarget.texture)
        pass.distanceAttenuation = false
        #expect(pass.ssrMaterial.defines["DISTANCE_ATTENUATION"] == "false")
        pass.fresnel = false
        #expect(pass.ssrMaterial.defines["FRESNEL"] == "false")
        pass.infiniteThick = true
        #expect(pass.ssrMaterial.defines["INFINITE_THICK"] == "true")
        pass.setSize(width: 80, height: 60)
        #expect(pass.beautyRenderTarget.width == 80)
        #expect(pass.ssrRenderTarget.width == 40)
        #expect((pass.ssrMaterial.uniforms["resolution"]?.value as? Vector2)?.x == 40)
        pass.dispose()
    }

    @Test("Renders each output mode through a composer")
    func renders() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let scene = Scene()
        scene.background = Color(0.1, 0.1, 0.2)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 1, 3)
        try camera.lookAt(Vector3())
        let material = MeshStandardMaterial()
        material.color = Color(0.8, 0.2, 0.2)
        material.roughness = 0.1
        material.metalness = 1
        let mesh = Mesh(BoxGeometry(1, 1, 1), material)
        scene.add(mesh)
        let composer = try EffectComposer(renderer: renderer)
        composer.addPass(RenderPass(scene: scene, camera: camera))
        let ssr = SSRPass(renderer: renderer, scene: scene, camera: camera, width: 64, height: 64, selects: [mesh])
        composer.addPass(ssr)
        composer.setSize(width: 64, height: 64)
        for output in [SSRPassOutput.default, .ssr, .beauty, .depth, .normal, .metalness] {
            ssr.output = output
            composer.render(deltaTime: 1.0 / 60.0)
        }
        ssr.blur = false
        ssr.bouncing = true
        ssr.output = .default
        composer.render(deltaTime: 1.0 / 60.0)
        #expect(mesh.material === material)
        ssr.dispose()
    }
}
