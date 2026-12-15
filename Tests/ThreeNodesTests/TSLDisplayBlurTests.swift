import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeNodes
import ThreeTextures

@MainActor
@Suite("TSLDisplayBlurNodes")
struct TSLDisplayBlurTests {
    @Test("Motion blur and lens dirt build texture sampling nodes")
    func blurNodes() throws {
        let scene = DataTexture(TypedArray.uint8([UInt8](repeating: 255, count: 4)), 1, 1)
        let dirt = DataTexture(TypedArray.uint8([UInt8](repeating: 128, count: 4)), 1, 1)
        let sceneNode = TextureNode(scene, uvNode: uv())
        let dirtNode = TextureNode(dirt, uvNode: uv())
        let m1 = NodeMaterial()
        m1.colorNode = motionBlur(sceneNode, vec2(float(0.01), float(0.0)), 4).xyz
        let p1 = try m1.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(p1.textures.count >= 1)

        let m2 = NodeMaterial()
        m2.colorNode = lensDirt(sceneNode, dirtNode, float(2), aspect: 1.5).xyz
        let p2 = try m2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(p2.textures.count >= 2)

        let m3 = NodeMaterial()
        m3.colorNode = hashBlur(sceneNode, float(0.2), repeats: 3).xyz
        let p3 = try m3.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(p3.textures.count >= 1)
        let m4 = NodeMaterial()
        m4.colorNode = hashBlur(sceneNode, float(0.2), repeats: 2, premultipliedAlpha: true).xyz
        let p4 = try m4.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(p4.textures.count >= 1)

        let m5 = NodeMaterial()
        m5.colorNode = vec3(depthAwareBlur(sceneNode, dirtNode, vec2(float(0.01), float(0)), near: 0.1, far: 100))
        let p5 = try m5.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(p5.textures.count >= 2)

        let m6 = NodeMaterial()
        m6.colorNode = depthAwareBlend(sceneNode, dirtNode, sceneNode, near: 0.1, far: 100).xyz
        let p6 = try m6.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(p6.textures.count >= 1)

        let m7 = NodeMaterial()
        m7.colorNode = boxBlur(sceneNode, size: 1, separation: 2).xyz
        #expect(try !m7.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)

        let m8 = NodeMaterial()
        m8.colorNode = radialBlur(sceneNode, weight: 0.8, decay: 0.9, count: 4, exposure: 2).xyz
        #expect(try !m8.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)

        let m9 = NodeMaterial()
        m9.colorNode = gaussianBlur(sceneNode, vec2(1, 0), sigma: 2).xyz
        #expect(try !m9.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)
        let m10 = NodeMaterial()
        m10.colorNode = premultipliedGaussianBlur(sceneNode, vec2(0, 1), sigma: 1).xyz
        #expect(try !m10.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)

        let m11 = NodeMaterial()
        m11.colorNode = bilateralBlur(sceneNode, direction: vec2(1, 0), sigma: 2, sigmaColor: 0.2).xyz
        #expect(try !m11.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)
    }
}
