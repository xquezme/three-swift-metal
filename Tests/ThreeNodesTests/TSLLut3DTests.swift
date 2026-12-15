import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeNodes
import ThreeTextures

@MainActor
@Suite("TSLLut3DNode")
struct TSLLut3DTests {
    @Test("Builds LUT 3D node with a 3D texture binding")
    func lut() throws {
        let lut = Data3DTexture(TypedArray.uint8([UInt8](repeating: 128, count: 8)), 2, 2, 2)
        let lutNode = texture3D(lut, vec3(positionLocal()))
        let color = vec4(vec3(float(0.5)), float(1))
        let material = NodeMaterial()
        material.colorNode = lut3D(color, lutNode, size: 2, intensity: float(0.5)).xyz
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.textures.count >= 1)
        #expect(!program.source.isEmpty)
    }
}
