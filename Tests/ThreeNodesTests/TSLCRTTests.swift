import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeNodes

@MainActor
@Suite("TSLCRTNodes")
struct TSLCRTTests {
    @Test("Barrel UV distortion and UV mask nodes build")
    func crt() throws {
        let material = NodeMaterial()
        let distorted = barrelUV()
        let mask = barrelMask(distorted)
        material.colorNode = vec3(distorted, mask, float(0))
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(!program.source.isEmpty)
        #expect(program.source.contains("0.1"))
        let custom = barrelMask(vec2(float(0.5), float(0.5)))
        #expect(custom is ConditionalNode)
        let material2 = NodeMaterial()
        material2.colorNode = bayer16(uv()).xyz
        let program2 = try material2.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(!program2.textures.isEmpty)
    }
}
