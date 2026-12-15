import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeNodes
import ThreeTextures

@MainActor
@Suite("TSLSoftParticlesNode")
struct TSLSoftParticlesTests {
    @Test("Soft particles compute opacity with depth sample")
    func softParticlesNode() throws {
        let depth = DataTexture(TypedArray.uint8([UInt8](repeating: 255, count: 4)), 1, 1)
        let depthNode = TextureNode(depth, uvNode: uv())
        let node = softParticles(
            opacity: float(0.5),
            distance: float(2),
            contrast: float(3),
            viewportDepth: depthNode,
            cameraNear: 0.1,
            cameraFar: 100,
        )
        let material = NodeMaterial()
        material.colorNode = vec3(node)
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.textures.count >= 1)
        #expect(!program.source.isEmpty)
    }
}
