import Testing
import ThreeCore
import ThreeHelpers
import ThreeObjects

@MainActor
@Suite("LightingStrategies")
struct LightingStrategiesTests {
    @Test("Creates dynamic and clustered lighting nodes")
    func strategies() {
        let dynamic = DynamicLighting()
        #expect(dynamic.options.maxDirectionalLights == 8)
        #expect(dynamic.options.maxPointLights == 16)
        #expect(dynamic.options.maxSpotLights == 16)
        #expect(dynamic.options.maxHemisphereLights == 4)
        let light = Object3D()
        let node = dynamic.createNode([light])
        #expect(node.kind == "DynamicLightsNode")
        #expect(node.lights.count == 1)
        let scene = Object3D()
        #expect(dynamic.getNode(scene) != nil)
        #expect(dynamic.getNode(scene) === dynamic.getNode(scene))

        let clustered = ClusteredLighting()
        #expect(clustered.maxLights == 1024)
        #expect(clustered.tileSize == 32 && clustered.zSlices == 24 && clustered.maxLightsPerCluster == 64)
        #expect(clustered.createNode().kind == "ClusteredLightsNode")
        #expect(clustered.getNode(scene) == nil)
        clustered.beginRender(scene)
        clustered.beginRender(scene)
        #expect(clustered.getNode(scene) != nil)
        clustered.finishRender(scene)
        clustered.finishRender(scene)
        clustered.dispose()
        #expect(clustered.getNode(scene) == nil)
        let custom = Lighting()
        #expect(custom.createNode().kind == "Lighting")
        custom.beginRender(scene)
        custom.finishRender(scene)
        custom.dispose()
    }
}
