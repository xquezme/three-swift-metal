import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("DynamicLightsNode")
struct DynamicLightsNodeTests {
    @Test("Batches analytic lights and emits batched light shader")
    func batchesAndBuilds() throws {
        let ambient = AmbientLight()
        ambient.color = Color(0x404040)
        ambient.intensity = 0.5
        let directional = DirectionalLight(0xffffff, 2)
        directional.position.set(0, 4, 0)
        directional.updateMatrixWorld()
        let point = PointLight(0xff0000, 3, 10, 2)
        point.position.set(1, 2, 3)
        point.updateMatrixWorld()
        let spot = SpotLight(0x00ff00, 4, 20, 0.5, 0.2, 2)
        spot.position.set(0, 5, 0)
        spot.target.position.set(0, 0, 0)
        spot.updateMatrixWorld()
        spot.target.updateMatrixWorld()
        let hemisphere = HemisphereLight(0xffffbb, 0x080820, 1)
        let shadowCaster = PointLight(0xffffff, 1)
        shadowCaster.castShadow = true
        let projected = SpotLight(0xffffff, 1)
        projected.map = Texture()

        let node = dynamicLights(
            options: .init(
                maxDirectionalLights: 1,
                maxPointLights: 2,
                maxSpotLights: 1,
                maxHemisphereLights: 1,
            )
        )
        #expect(node.type == "DynamicLightsNode")
        node.setLights([ambient, directional, point, spot, hemisphere, shadowCaster, projected])
        #expect(node.hasLights)
        #expect(node.builtinLights.count == 2)
        #expect(node.getBuiltinLights().count == 2)
        node.update()

        let material = NodeMaterial()
        material.colorNode = node
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("dynamicLighting"))
        #expect(program.source.contains("dynamicAmbientColor"))
        #expect(program.source.contains("dynamicDirectionalColor0"))
        #expect(program.source.contains("dynamicPointColorDecay0"))
        #expect(program.source.contains("dynamicPointPositionCutoff0"))
        #expect(program.source.contains("dynamicSpotCone0"))
        #expect(program.source.contains("dynamicHemisphereCount"))
        #expect(program.source.contains("getDistanceAttenuation"))

        let pointCount = program.uniforms.first { $0.name == "dynamicPointCount" }?.node?.value as? Int
        #expect(pointCount == 1)
        let ambientColor = program.uniforms.first { $0.name == "dynamicAmbientColor" }?.node?.value as? Vector4
        #expect(ambientColor != nil)
        if let ambientColor {
            #expect(ambientColor.x > 0)
            #expect(ambientColor.y > 0)
            #expect(ambientColor.z > 0)
        }
    }

    @Test("Updates view-space light positions with a camera")
    func viewSpace() throws {
        let point = PointLight(0xffffff, 1, 12, 2)
        point.position.set(0, 0, 0)
        point.updateMatrixWorld()
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        camera.lookAt(Vector3(0, 0, 0))
        camera.updateMatrixWorld()
        let node = DynamicLightsNode(
            options: .init(maxDirectionalLights: 0, maxPointLights: 1, maxSpotLights: 0, maxHemisphereLights: 0),
            space: .view,
        )
        node.setLights([point])
        node.update(camera: camera)
        let material = NodeMaterial()
        material.colorNode = node
        let program = try material.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(program.errors.isEmpty)
        let position = program.uniforms.first { $0.name == "dynamicPointPositionCutoff0" }?.node?.value as? Vector4
        #expect(position != nil)
        if let position {
            #expect(abs(position.z + 5) < 0.001, "view z was \(position.z)")
            #expect(position.w == 12)
        }
    }
}
