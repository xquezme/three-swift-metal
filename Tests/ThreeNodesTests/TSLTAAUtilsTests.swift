import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeNodes

@MainActor
@Suite("TSLTAAUtils")
struct TSLTAAUtilsTests {
    @Test("AABB clipping, flicker reduction, and Halton offsets")
    func taa() throws {
        let offsets = computeHaltonOffsets(4)
        #expect(offsets.count == 4)
        #expect(offsets[0][0] == 0.5)
        #expect(abs(offsets[0][1] - 1.0 / 3.0) < 1e-6)
        #expect(offsets[1][0] == 0.25)
        #expect(computeHaltonOffsets(0).isEmpty)

        let material = NodeMaterial()
        let current = vec4(vec3(positionLocal()).add(float(0.5)), float(1))
        let history = vec4(vec3(float(0.2)), float(1))
        let minC = vec4(float(0), float(0), float(0), float(1))
        let maxC = vec4(float(1), float(1), float(1), float(1))
        let clipped = clipAABB.call([current, history, minC, maxC])
        let bl = flickerReduction.call([current, history, float(0.5)])
        material.colorNode = clipped.xyz.add(bl.xyz)
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.source.contains("clipAABB"))
        #expect(program.source.contains("flickerReduction"))
    }
}
