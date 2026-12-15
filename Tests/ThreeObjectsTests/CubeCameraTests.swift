import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CubeCamera")
struct CubeCameraTests {
    @Test("Extending")
    func extending() {
        let object = CubeCamera()
        let base: Object3D = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = CubeCamera()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = CubeCamera()
        #expect(object.type == "CubeCamera")
    }

    @Test("defaults")
    func defaults() {
        let object = CubeCamera()
        #expect(object.renderTarget == nil)
        #expect(object.coordinateSystem == nil)
        #expect(object.activeMipmapLevel == 0)
        #expect(object.children.count == 6)
        #expect(object.children.allSatisfy { $0 is PerspectiveCamera })
        for case let camera as PerspectiveCamera in object.children {
            #expect(camera.fov == -90)
            #expect(camera.aspect == 1)
        }
    }

    @Test("constructor")
    func constructor() {
        let target = RenderTarget(64, 64, .init(count: 6))
        let camera = CubeCamera(2, 200, target)
        #expect(camera.renderTarget === target)
        guard let face = camera.children.first as? PerspectiveCamera else {
            Issue.record("missing face camera")
            return
        }
        #expect(face.near == 2)
        #expect(face.far == 200)
    }

    @Test("updateCoordinateSystem")
    func updateCoordinateSystem() {
        let camera = CubeCamera()
        camera.coordinateSystem = WebGLCoordinateSystem
        camera.updateCoordinateSystem()
        guard let px = camera.children.first as? PerspectiveCamera else {
            Issue.record("missing face camera")
            return
        }
        var direction = Vector3()
        px.getWorldDirection(&direction)
        expectClose(direction, Vector3(1, 0, 0), tolerance: 1e-4)

        camera.coordinateSystem = WebGPUCoordinateSystem
        camera.updateCoordinateSystem()
        guard let gpuPX = camera.children.first as? PerspectiveCamera else {
            Issue.record("missing face camera")
            return
        }
        gpuPX.getWorldDirection(&direction)
        expectClose(direction, Vector3(-1, 0, 0), tolerance: 1e-4)
        #expect(camera.children.count == 6)
    }

    @Test("update")
    func update() {
        let camera = CubeCamera()
        let scene = Scene()
        var faces: [Int] = []
        camera.onRender = { _, renderedScene, _, face in
            #expect(renderedScene === scene)
            faces.append(face)
        }
        camera.update(scene)
        #expect(faces == [0, 1, 2, 3, 4, 5])

        var explicitFaces: [Int] = []
        camera.update(scene) { _, _, face in
            explicitFaces.append(face)
        }
        #expect(explicitFaces == [0, 1, 2, 3, 4, 5])
    }
}
