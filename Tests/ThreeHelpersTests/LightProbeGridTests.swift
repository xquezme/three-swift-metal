import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("LightProbeGrid")
struct LightProbeGridTests {
    @Test("Positions probe cells and visualizes them")
    func grid() {
        let grid = LightProbeGrid(width: 4, height: 4, depth: 4)
        #expect(grid.isLightProbeGrid)
        #expect(grid.type == "LightProbeGrid")
        #expect(grid.resolution == Vector3(4, 4, 4))
        #expect(grid.boundingBox.min == Vector3(-2, -2, -2))
        #expect(grid.boundingBox.max == Vector3(2, 2, 2))
        let center = grid.getProbePosition(0, 0, 0)
        #expect(center == Vector3(-1.5, -1.5, -1.5))
        var target = Vector3()
        grid.getProbePosition(3, 3, 3, target: &target)
        #expect(target == Vector3(1.5, 1.5, 1.5))
        let custom = LightProbeGrid(width: 2, height: 2, depth: 2, widthProbes: 3, heightProbes: 2, depthProbes: 1)
        #expect(custom.resolution == Vector3(3, 2, 1))
        let helper = LightProbeGridHelper(probes: grid, sphereSize: 0.2)
        #expect(helper.probes === grid)
        #expect(helper.count == 64)
        #expect(helper.geometry.attributes["instanceUVW"] != nil)
        helper.update()
        #expect(helper.count == 64)
        helper.dispose()
        grid.dispose()
    }
}
