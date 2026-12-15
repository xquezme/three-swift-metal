import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("PolarGridHelper")
struct PolarGridHelperTests {
    @Test("Extending")
    func extending() {
        let object = PolarGridHelper()
        let base: LineSegments = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = PolarGridHelper()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = PolarGridHelper()
        #expect(object.type == "PolarGridHelper")
    }

    @Test("isPolarGridHelper")
    func isPolarGridHelper() {
        let object = PolarGridHelper()
        #expect(object.isPolarGridHelper)
    }

    @Test("dispose")
    func dispose() {
        let object = PolarGridHelper()
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let helper = PolarGridHelper()
        let positions = geometryAttributeValues(helper.geometry, "position")
        let colors = geometryAttributeValues(helper.geometry, "color")
        let vertexCount = 16 * 2 + 8 * 64 * 2
        #expect(positions.count == vertexCount * 3)
        #expect(colors.count == vertexCount * 3)
        if let material = helper.material as? LineBasicMaterial {
            #expect(material.vertexColors)
            #expect(!material.toneMapped)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
    }

    @Test("custom counts and geometry")
    func customCounts() {
        let helper = PolarGridHelper(5, 4, 2, 8)
        let positions = geometryAttributeValues(helper.geometry, "position")
        #expect(positions.count == (4 * 2 + 2 * 8 * 2) * 3)
        expectAttributeClose(Array(positions.prefix(6)), [0, 0, 0, 0, 0, 5])
        let colors = geometryAttributeValues(helper.geometry, "color")
        let color2 = Color(0x888888)
        expectAttributeClose(Array(colors.prefix(3)), [color2.r, color2.g, color2.b])
    }

    @Test("single sector skips sector lines")
    func singleSector() {
        let helper = PolarGridHelper(5, 1, 1, 4)
        #expect(geometryAttributeValues(helper.geometry, "position").count == 8 * 3)
    }
}
