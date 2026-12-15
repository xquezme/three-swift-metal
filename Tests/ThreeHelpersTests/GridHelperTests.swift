import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("GridHelper")
struct GridHelperTests {
    @Test("Extending")
    func extending() {
        let object = GridHelper()
        let base: LineSegments = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = GridHelper()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = GridHelper()
        #expect(object.type == "GridHelper")
    }

    @Test("isGridHelper")
    func isGridHelper() {
        let object = GridHelper()
        #expect(object.isGridHelper)
    }

    @Test("dispose")
    func dispose() {
        let object = GridHelper()
        object.dispose()
    }

    @Test("defaults")
    func defaults() {
        let helper = GridHelper()
        let positions = geometryAttributeValues(helper.geometry, "position")
        let colors = geometryAttributeValues(helper.geometry, "color")
        #expect(positions.count == 44 * 3)
        #expect(colors.count == 44 * 3)
        #expect(helper.geometry.getAttribute("position")?.itemSize == 3)
        #expect(helper.geometry.getAttribute("color")?.itemSize == 3)
        if let material = helper.material as? LineBasicMaterial {
            #expect(material.vertexColors)
            #expect(!material.toneMapped)
        } else {
            Issue.record("material should be LineBasicMaterial")
        }
    }

    @Test("line counts and positions")
    func lineCounts() {
        let helper = GridHelper(4, 4)
        let positions = geometryAttributeValues(helper.geometry, "position")
        #expect(positions.count == 20 * 3)
        expectAttributeClose(
            Array(positions.prefix(12)),
            [
                -2, 0, -2, 2, 0, -2,
                -2, 0, -2, -2, 0, 2,
            ],
        )
        expectAttributeClose(
            Array(positions.suffix(12)),
            [
                -2, 0, 2, 2, 0, 2,
                2, 0, -2, 2, 0, 2,
            ],
        )
    }

    @Test("colors")
    func colors() {
        let helper = GridHelper(4, 4, 0xff0000, 0x0000ff)
        let colors = geometryAttributeValues(helper.geometry, "color")
        #expect(colors.count == 20 * 3)
        let color1 = Color(0xff0000)
        let color2 = Color(0x0000ff)
        let expectedFirst = [color2, color2, color2, color2].flatMap { $0.toArray() }
        expectAttributeClose(Array(colors.prefix(12)), expectedFirst)
        let centerStart = 8 * 3
        let expectedCenter = [color1, color1, color1, color1].flatMap { $0.toArray() }
        expectAttributeClose(Array(colors[centerStart..<(centerStart + 12)]), expectedCenter)
    }
}
