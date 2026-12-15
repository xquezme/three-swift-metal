import CoreGraphics
import Testing
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("LOD")
struct LODTests {
    @Test("Extending")
    func extending() {
        let lod = LOD()
        let base: Object3D = lod
        #expect(base === lod)
    }

    @Test("type")
    func type() {
        let object = LOD()
        #expect(object.type == "LOD")
    }

    @Test("levels")
    func levels() {
        let lod = LOD()
        #expect(lod.levels.isEmpty)
    }

    @Test("autoUpdate")
    func autoUpdate() {
        let lod = LOD()
        #expect(lod.autoUpdate)
    }

    @Test("isLOD")
    func isLOD() {
        let lod = LOD()
        #expect(lod.isLOD)
    }

    @Test("copy")
    func copy() {
        let lod1 = LOD()
        let lod2 = LOD()
        let high = Object3D()
        let mid = Object3D()
        let low = Object3D()

        lod1.addLevel(high, 5)
        lod1.addLevel(mid, 25)
        lod1.addLevel(low, 50)
        lod1.autoUpdate = false

        lod2.copy(lod1)
        #expect(lod2.autoUpdate == false)
        #expect(lod2.levels.count == 3)
        #expect(lod2.levels[0].object !== lod1.levels[0].object)
        #expect(lod2.levels[0].distance == 5)
        #expect(lod2.levels[1].distance == 25)
        #expect(lod2.levels[2].distance == 50)
    }

    @Test("addLevel")
    func addLevel() {
        let lod = LOD()
        let high = Object3D()
        let mid = Object3D()
        let low = Object3D()

        lod.addLevel(high, 5, 0.00)
        lod.addLevel(mid, 25, 0.05)
        lod.addLevel(low, 50, 0.10)

        #expect(lod.levels.count == 3)
        #expect(lod.levels[0].object === high)
        #expect(lod.levels[0].distance == 5)
        #expect(lod.levels[0].hysteresis == 0)
        #expect(lod.levels[1].object === mid)
        #expect(lod.levels[1].distance == 25)
        #expect(lod.levels[1].hysteresis == 0.05)
        #expect(lod.levels[2].object === low)
        #expect(lod.levels[2].distance == 50)
        #expect(lod.levels[2].hysteresis == 0.10)
    }

    @Test("removeLevel")
    func removeLevel() {
        let lod = LOD()
        let object = Object3D()
        lod.addLevel(object, -10)
        #expect(lod.levels.count == 1)
        #expect(lod.levels[0].distance == 10)
        #expect(lod.removeLevel(10))
        #expect(lod.levels.isEmpty)
        #expect(!lod.removeLevel(10))
        #expect(object.parent == nil)
    }

    @Test("getObjectForDistance")
    func getObjectForDistance() {
        let lod = LOD()
        let high = Object3D()
        let mid = Object3D()
        let low = Object3D()

        #expect(lod.getObjectForDistance(5) == nil)
        lod.addLevel(high, 5)
        #expect(lod.getObjectForDistance(0) === high)
        #expect(lod.getObjectForDistance(10) === high)

        lod.addLevel(mid, 25)
        lod.addLevel(low, 50)
        #expect(lod.getObjectForDistance(0) === high)
        #expect(lod.getObjectForDistance(10) === high)
        #expect(lod.getObjectForDistance(25) === mid)
        #expect(lod.getObjectForDistance(50) === low)
        #expect(lod.getObjectForDistance(60) === low)
    }

    @Test("raycast")
    func raycast() {
        let lod = LOD()
        let raycaster = Raycaster()
        var intersections: [Raycaster.Intersection] = []
        _ = lod.raycast(raycaster, &intersections)
        #expect(intersections.isEmpty)
    }

    @Test("update")
    func update() {
        let lod = LOD()
        let high = Object3D()
        let mid = Object3D()
        let low = Object3D()
        lod.addLevel(high, 5)
        lod.addLevel(mid, 25)
        lod.addLevel(low, 50)

        let camera = PerspectiveCamera()
        camera.position.set(0, 0, 10)
        camera.updateMatrixWorld()
        lod.updateMatrixWorld()

        lod.update(camera)
        #expect(lod.getCurrentLevel() == 0)
        #expect(high.visible)
        #expect(!mid.visible)
        #expect(!low.visible)

        camera.position.set(0, 0, 30)
        camera.updateMatrixWorld()
        lod.update(camera)
        #expect(lod.getCurrentLevel() == 1)
        #expect(!high.visible)
        #expect(mid.visible)
        #expect(!low.visible)

        camera.position.set(0, 0, 60)
        camera.updateMatrixWorld()
        lod.update(camera)
        #expect(lod.getCurrentLevel() == 2)
        #expect(!high.visible)
        #expect(!mid.visible)
        #expect(low.visible)
    }

    @Test("toJSON")
    func toJSON() {
        let lod = LOD()
        let object = Object3D()
        lod.addLevel(object, 10)
        let json = lod.toJSON()
        guard let data = json["object"] as? [String: Any] else {
            Issue.record("missing object")
            return
        }
        #expect(data["autoUpdate"] as? Bool == true)
        guard let levels = data["levels"] as? [[String: Any]] else {
            Issue.record("missing levels")
            return
        }
        #expect(levels.count == 1)
        #expect(levels[0]["object"] as? String == object.uuid)
        #expect(levels[0]["distance"] as? CGFloat == 10)
    }
}
