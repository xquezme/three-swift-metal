import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath
import ThreeNodes
import ThreeTextures

@MainActor
@Suite("LightProbeGridNode")
struct LightProbeGridNodeTests {
    @Test("Wraps a light probe grid and exposes irradiance sampling")
    func node() throws {
        let grid = LightProbeGrid(width: 1, height: 1, depth: 1, widthProbes: 1, heightProbes: 1, depthProbes: 1)
        grid.texture = Data3DTexture(TypedArray.uint8([UInt8](repeating: 0, count: 84)), 1, 1, 21)
        grid.priority = 3
        let node = LightProbeGridNode(grid)
        #expect(node.isLightProbeGridNode)
        #expect(node.priority == 3)
        let material = NodeMaterial()
        material.colorNode = node.irradiance(position: positionWorld(), normal: normalWorld())
        #expect(try !material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1)).source.isEmpty)
    }
}
