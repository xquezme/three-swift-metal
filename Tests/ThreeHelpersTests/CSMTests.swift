import CoreGraphics
import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CSM")
struct CSMTests {
    @Test("Builds cascades, breaks, frustums, and shadow lights")
    func csm() {
        let camera = PerspectiveCamera(60, 1, 0.1, 500)
        let parent = Object3D()
        var options = CSM.Options(camera: camera, parent: parent)
        options.cascades = 3
        options.maxFar = 500
        let csm = CSM(parameters: options)
        #expect(csm.cascades == 3)
        #expect(csm.breaks.count == 4)
        #expect(csm.lights.count == 3)
        #expect(csm.frustums.count == 3)
        #expect(parent.children.count == 6)
        #expect(csm.lights.allSatisfy { $0.castShadow })
        #expect(csm.lights.first?.shadow.bias == options.shadowBias)
        #expect(csm.lights.first?.shadow.mapSize.x == CGFloat(options.shadowMapSize))
        let material = MeshStandardMaterial()
        csm.setupMaterial(material)
        #expect(csm.materials.count == 1)
        #expect(csm.shaders[ObjectIdentifier(material)] != nil)
        csm.update()
        csm.fade = true
        #expect(csm.fade)
        let custom = CSM(camera: camera, parent: parent, cascades: 2)
        custom.update()
        #expect(custom.breaks.count == 3)
        custom.remove()
        #expect(custom.lights.count == 2)
        custom.dispose()
        #expect(custom.lights.isEmpty)
        csm.dispose()
        #expect(csm.lights.isEmpty)
    }
}
