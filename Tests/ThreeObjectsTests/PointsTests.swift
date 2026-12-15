import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Points")
struct PointsTests {
    @Test("Extending")
    func extending() {
        let points = Points()
        let base: Object3D = points
        #expect(base === points)
    }

    @Test("Instancing")
    func instancing() {
        let object = Points()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Points()
        #expect(object.type == "Points")
    }

    @Test("isPoints")
    func isPoints() {
        let object = Points()
        #expect(object.isPoints)
    }

    @Test("copy/material")
    func copyMaterial() {
        let points1 = Points()
        points1.materialArray = [Material()]
        let copy1 = points1.clone()
        #expect(copy1.materialArray != nil)
        #expect(copy1.materialArray?[0] === points1.materialArray?[0])

        let points2 = Points()
        points2.material = Material()
        let copy2 = points2.clone()
        #expect(points2.material === copy2.material)
    }

    @Test("copy/morphTargets")
    func copyMorphTargets() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 1, 1], 3))
        let morph = Float32BufferAttribute([1, 0, 0, 0, 1, 0], 3)
        morph.name = "target"
        geometry.morphAttributes["position"] = [morph]

        let points = Points(geometry)
        points.morphTargetInfluences?[0] = 0.5

        let copy = points.clone()
        #expect(copy.morphTargetInfluences == [0.5])
        copy.morphTargetInfluences?[0] = 0.25
        #expect(points.morphTargetInfluences == [0.5])
        #expect(copy.morphTargetDictionary == ["target": 0])
        copy.morphTargetDictionary?["other"] = 1
        #expect(points.morphTargetDictionary == ["target": 0])
    }

    @Test("defaults")
    func defaults() {
        let points = Points()
        #expect(points.material is PointsMaterial)
        #expect(points.geometry.attributes.isEmpty)
    }

    @Test("raycast")
    func raycast() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0], 3))
        let points = Points(geometry, PointsMaterial())
        let raycaster = Raycaster(Vector3(0, 0, 1), Vector3(0, 0, -1))
        raycaster.params.Points.threshold = 0.5

        var intersections: [Raycaster.Intersection] = []
        _ = points.raycast(raycaster, &intersections)
        #expect(intersections.count == 1)
        guard let hit = intersections.first else { return }
        #expect(hit.object === points)
        #expect(hit.index == 0)
        expectClose(hit.distance, 1)
        expectClose(hit.point, Vector3(0, 0, 0))
        #expect(hit.distanceToRay != nil)
    }
}
