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
@Suite("OutlinePass")
struct OutlinePassTests {
    @Test("Creates buffers, resizes, and disposes")
    func configuration() {
        let scene = Scene()
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(mesh)
        let pass = OutlinePass(resolution: Vector2(64, 48), scene: scene, camera: camera, selectedObjects: [mesh])
        #expect(pass.resolution.x == 64)
        #expect(pass.resolution.y == 48)
        #expect(pass.renderTargetMaskBuffer.width == 64)
        #expect(pass.renderTargetMaskBuffer.height == 48)
        #expect(pass.renderTargetDepthBuffer.width == 64)
        #expect(pass.renderTargetMaskDownSampleBuffer.width == 32)
        #expect(pass.renderTargetMaskDownSampleBuffer.height == 24)
        #expect(pass.renderTargetBlurBuffer2.width == 16)
        #expect(pass.renderTargetEdgeBuffer2.height == 12)
        #expect(pass.visibleEdgeColor.r == 1)
        #expect(pass.hiddenEdgeColor.r == 0.1)
        #expect(pass.prepareMaskMaterial.uniforms["depthTexture"] != nil)
        #expect(pass.edgeDetectionMaterial.uniforms["visibleEdgeColor"] != nil)
        #expect(pass.separableBlurMaterial1.uniforms["direction"] != nil)
        #expect(pass.separableBlurMaterial2.uniforms["kernelRadius"]?.value as? CGFloat == 4)
        #expect(pass.overlayMaterial.transparent)
        #expect(pass.materialCopy.depthTest == false)
        #expect(!pass.needsSwap)
        pass.setSize(width: 100, height: 80)
        #expect(pass.renderTargetMaskBuffer.width == 100)
        #expect(pass.renderTargetMaskBuffer.height == 80)
        #expect(pass.renderTargetMaskDownSampleBuffer.width == 50)
        #expect(pass.renderTargetMaskDownSampleBuffer.height == 40)
        #expect(pass.renderTargetBlurBuffer2.width == 25)
        #expect(pass.renderTargetBlurBuffer2.height == 20)
        pass.dispose()
    }

    @Test("Runs in a composer and restores scene visibility and materials")
    func render() throws {
        let renderer = try MetalRenderer(offscreenWidth: 64, offscreenHeight: 64)
        let scene = Scene()
        scene.background = Color(0, 0, 0)
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 1, 3)
        try camera.lookAt(Vector3())
        let material = MeshBasicMaterial()
        material.color = Color(1, 0.2, 0.2)
        let selected = Mesh(BoxGeometry(1, 1, 1), material)
        scene.add(selected)
        let hiddenMaterial = MeshBasicMaterial()
        hiddenMaterial.color = Color(0.2, 0.4, 1)
        let other = Mesh(BoxGeometry(1, 1, 1), hiddenMaterial)
        other.position.set(3, 0, 0)
        scene.add(other)
        let composer = try EffectComposer(renderer: renderer)
        composer.addPass(RenderPass(scene: scene, camera: camera))
        let outline = OutlinePass(
            resolution: Vector2(64, 64),
            scene: scene,
            camera: camera,
            selectedObjects: [selected],
        )
        composer.addPass(outline)
        composer.setSize(width: 64, height: 64)
        composer.render(deltaTime: 1.0 / 60.0)
        #expect(selected.visible)
        #expect(other.visible)
        #expect(selected.material === material)
        #expect(other.material === hiddenMaterial)
        outline.patternTexture = Texture()
        outline.usePatternTexture = true
        outline.pulsePeriod = 2
        outline.edgeGlow = 1
        outline.edgeThickness = 2
        outline.edgeStrength = 5
        outline.selectedObjects = []
        composer.render(deltaTime: 1.0 / 60.0)
    }
}
