import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("LightProbeGridHelperWebGLAndRapierHelper")
struct ProbeAndRapierHelperTests {
    @Test("Probe helper builds instances, UVW attributes, and shader uniforms")
    func probeHelper() {
        let grid = LightProbeGrid(width: 2, height: 2, depth: 2, widthProbes: 2, heightProbes: 2, depthProbes: 2)
        let texture = Data3DTexture()
        grid.texture = texture
        let helper = LightProbeGridHelperWebGL(probes: grid, sphereSize: 0.2)
        #expect(helper.count == 8)
        #expect(helper.instanceMatrix.count == 8)
        #expect(helper.geometry.attributes["instanceUVW"]?.count == 8)
        let uvw = helper.geometry.attributes["instanceUVW"] as? BufferAttribute
        #expect(uvw?.getX(0) == 0.25)
        #expect(uvw?.getY(0) == 0.25)
        #expect(uvw?.getZ(7) == 0.75)
        let material = helper.material as? ShaderMaterial
        #expect(material?.uniforms["probesSH"]?.value as? Texture === texture)
        #expect((material?.uniforms["probesResolution"]?.value as? Vector3)?.x == 2)
        grid.resolution = Vector3(3, 1, 1)
        helper.update()
        #expect(helper.count == 3)
        #expect(helper.instanceMatrix.count == 3)
        #expect(helper.geometry.attributes["instanceUVW"]?.count == 3)
        helper.dispose()
    }

    @Test("Rapier helper updates line attributes from debug render output")
    func rapierHelper() {
        var vertices: [CGFloat] = [0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0]
        var colors: [CGFloat] = [1, 0, 0, 1, 1, 0, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1]
        let helper = RapierHelper { (vertices, colors) }
        #expect(helper.frustumCulled == false)
        #expect((helper.material as? LineBasicMaterial)?.vertexColors == true)
        helper.update()
        #expect(helper.geometry.attributes["position"]?.count == 4)
        #expect(helper.geometry.attributes["color"]?.count == 4)
        vertices = [2, 2, 2, 3, 3, 3]
        colors = [0, 0, 0, 1, 1, 1, 1, 1]
        helper.update()
        #expect(helper.geometry.attributes["position"]?.count == 2)
        #expect(helper.geometry.attributes["position"] is BufferAttribute)
        helper.dispose()
    }
}
