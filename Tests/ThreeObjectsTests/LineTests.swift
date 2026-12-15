import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Line")
struct LineTests {
    @Test("Extending")
    func extending() {
        let line = Line()
        let base: Object3D = line
        #expect(base === line)
    }

    @Test("Instancing")
    func instancing() {
        let object = Line()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Line()
        #expect(object.type == "Line")
    }

    @Test("isLine")
    func isLine() {
        let object = Line()
        #expect(object.isLine)
    }

    @Test("copy/material")
    func copyMaterial() {
        let line1 = Line()
        line1.materialArray = [Material()]
        let copy1 = line1.clone()
        #expect(copy1.materialArray != nil)
        #expect(copy1.materialArray?[0] === line1.materialArray?[0])

        let line2 = Line()
        line2.material = Material()
        let copy2 = line2.clone()
        #expect(line2.material === copy2.material)
    }

    @Test("copy/morphTargets")
    func copyMorphTargets() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 1, 1], 3))
        let morph = Float32BufferAttribute([1, 0, 0, 0, 1, 0], 3)
        morph.name = "target"
        geometry.morphAttributes["position"] = [morph]

        let line = Line(geometry)
        line.morphTargetInfluences?[0] = 0.5

        let copy = line.clone()
        #expect(copy.morphTargetInfluences == [0.5])
        copy.morphTargetInfluences?[0] = 0.25
        #expect(line.morphTargetInfluences == [0.5])
        #expect(copy.morphTargetDictionary == ["target": 0])
        copy.morphTargetDictionary?["other"] = 1
        #expect(line.morphTargetDictionary == ["target": 0])
    }

    @Test("computeLineDistances")
    func computeLineDistances() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 0, 3, 4, 0, 3, 4, 12], 3))
        let line = Line(geometry)
        line.computeLineDistances()
        let attr = geometry.attributes["lineDistance"] as? BufferAttribute
        #expect(attr != nil)
        if let attr {
            expectClose(attr.getX(0), 0)
            expectClose(attr.getX(1), 5)
            expectClose(attr.getX(2), 17)
        }
    }

    @Test("raycast")
    func raycast() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([-1, 0, 0, 1, 0, 0], 3))
        let line = Line(geometry, LineBasicMaterial())
        let raycaster = Raycaster(Vector3(0, 0, 2), Vector3(0, 0, -1))
        raycaster.params.Line.threshold = 0.1

        var intersections: [Raycaster.Intersection] = []
        _ = line.raycast(raycaster, &intersections)
        #expect(intersections.count == 1)
        guard let hit = intersections.first else { return }
        expectClose(hit.point, Vector3(0, 0, 0))
        #expect(hit.index == 0)
    }
}
