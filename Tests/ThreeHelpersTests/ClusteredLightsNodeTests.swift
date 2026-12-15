import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("ClusteredLightsNode")
struct ClusteredLightsNodeTests {
    @Test("Classifies lights, builds clusters, and emits clustered shading")
    func clustersAndBuilds() throws {
        let point = PointLight(0xff0000, 2, 5)
        point.position.set(0, 0, 0)
        point.updateMatrixWorld()
        let spot = SpotLight(0x00ff00, 2, 10)
        spot.position.set(0, 1, 0)
        spot.target.position.set(0, 0, 0)
        spot.updateMatrixWorld()
        spot.target.updateMatrixWorld()
        let directional = DirectionalLight()
        let shadowCaster = PointLight()
        shadowCaster.castShadow = true
        let projected = SpotLight()
        projected.map = Texture()

        let node = clusteredLights(maxLights: 8, tileSize: 16, zSlices: 4, maxLightsPerCluster: 4)
        #expect(node.isClusteredLightsNode)
        #expect(node.type == "ClusteredLightsNode")
        node.setLights([point, spot, directional, shadowCaster, projected])
        #expect(node.clusteredLights.count == 2)
        #expect(node.getBuiltinLights().count == 3)

        node.setSize(width: 64, height: 64)
        #expect(node.gridDimensions == Vector2(4, 4))
        #expect(node.bufferSize == Vector2(64, 64))
        #expect(node.clusterCount == 64)
        node.updateSize()
        #expect(node.clusterCount == 64)

        let camera = PerspectiveCamera(60, 1, 0.1, 50)
        camera.position.set(0, 0, 5)
        camera.lookAt(Vector3(0, 0, 0))
        camera.updateMatrixWorld()
        node.updateLightsData(camera: camera)
        #expect(node.lightCount == 2)
        #expect(node.cameraNear == 0.1)
        #expect(node.cameraFar == 50)

        let firstPosition = node.getLightData(index: 0, row: 0)
        #expect(firstPosition.w == 5 || firstPosition.w == 10)
        let firstColor = node.getLightData(index: 0, row: 1)
        #expect(firstColor.x >= 0)
        let range = node.getZSliceRange(slice: 0)
        #expect(range.start <= range.end)

        var totalAssigned = 0
        for cluster in 0..<node.clusterCount {
            totalAssigned += node.getClusterLightCount(clusterIndex: cluster)
        }
        #expect(totalAssigned > 0)
        #expect(node.getClusterLightCount(clusterIndex: -1) == 0)
        #expect(node.getClusterLightIndex(clusterIndex: 0, slot: 0) >= 0)

        let countNode = node.getClusterLightCount()
        let sliceCountNode = node.getClusterLightCount(zSlice: 1)
        let fragmentCount = node.getClusterLightCount(zSlice: int(-1))
        let material = NodeMaterial()
        material.colorNode = vec3(float(countNode))
            .add(vec3(float(sliceCountNode)).mul(0.25))
            .add(vec3(float(fragmentCount)).mul(0.5))
            .add(node.makeShadingNode())
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("clusteredLighting"))
        #expect(program.source.contains("clusteredLightIndex"))
        #expect(program.source.contains("clusteredClusterIndex"))
        #expect(program.source.contains("clusteredCameraViewMatrix"))
        #expect(program.source.contains("clusteredGridDimensions"))
        #expect(program.source.contains("getDistanceAttenuation"))
        #expect(program.textures.count >= 2)

        node.updateBefore(NodeFrame())
        node.disposeResources()
    }
}
