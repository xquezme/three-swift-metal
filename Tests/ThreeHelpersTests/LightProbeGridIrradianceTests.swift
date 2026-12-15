import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath
import ThreeNodes
import ThreeTextures

@MainActor
@Suite("LightProbeGridIrradianceNode")
struct LightProbeGridIrradianceTests {
    @Test("Evaluates packed SH atlas irradiance node")
    func irradiance() throws {
        let grid = LightProbeGrid(width: 1, height: 1, depth: 1, widthProbes: 1, heightProbes: 1, depthProbes: 1)
        let data = Data3DTexture(TypedArray.uint8([UInt8](repeating: 0, count: 1 * 1 * 21 * 4)), 1, 1, 21)
        grid.texture = data
        grid.intensity = 2
        let node = lightProbeGridIrradiance(grid, position: positionWorld(), normal: normalWorld())
        let material = NodeMaterial()
        material.colorNode = node
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.textures.count >= 1)
        #expect(!program.source.isEmpty)
        #expect(ATLAS_PADDING == 1)
    }
}
