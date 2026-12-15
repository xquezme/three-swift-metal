import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeNodes

@MainActor
@Suite("TSLUtilityNodes")
struct TSLUtilityTests {
    @Test("Ground projected normal and analytic noise nodes build")
    func utilityNodes() throws {
        let material = NodeMaterial()
        let r = uniform(Vector2(64, 64))
        let noiseFn = bindAnalyticNoise(r)
        let pitch = vec2(positionLocal().x, positionLocal().y)
        let noise = noiseFn.call([pitch, int(0)])
        let ground = getGroundProjectedNormal.call([float(10), float(2)])
        material.colorNode = noise.xyz.add(ground.mul(float(0.01)))
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.source.contains("getGroundProjectedNormal"))
        #expect(program.source.contains("fn"))
    }
}
