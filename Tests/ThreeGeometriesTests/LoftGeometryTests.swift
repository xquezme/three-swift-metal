import CoreGraphics
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("LoftGeometry")
struct LoftGeometryTests {
    private func squareSections() -> [[Vector3]] {
        [
            [Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)],
            [Vector3(-1, -1, 2), Vector3(1, -1, 2), Vector3(1, 1, 2), Vector3(-1, 1, 2)],
        ]
    }

    @Test("Lofts a closed ring with averaged seam normals")
    func closedLoft() {
        let sections = squareSections()
        let geometry = LoftGeometry(sections)
        #expect(geometry.isLoftGeometry)
        #expect(geometry.type == "LoftGeometry")
        #expect(geometry.parameters.closed)
        #expect(!geometry.parameters.capStart)
        #expect(!geometry.parameters.capEnd)
        let position = geometry.getAttribute("position")
        let uv = geometry.getAttribute("uv")
        let normal = geometry.getAttribute("normal")
        #expect(position?.count == 10)
        #expect(uv?.count == 10)
        #expect(normal?.count == 10)
        #expect(geometry.getIndex()?.count == 24)
        let uvAttribute = uv as? BufferAttribute
        for (index, expected) in [CGFloat(0), 0.25, 0.5, 0.75, 1].enumerated() {
            #expect(abs((uvAttribute?.getY(index) ?? -1) - expected) < 1e-5)
            #expect(abs((uvAttribute?.getX(index) ?? -1)) < 1e-5)
        }
        let normalAttribute = normal as? BufferAttribute
        #expect(abs((normalAttribute?.getX(0) ?? 0) + 0.70710677) < 1e-4)
        #expect(abs((normalAttribute?.getY(0) ?? 0) + 0.70710677) < 1e-4)
        #expect(abs((normalAttribute?.getX(4) ?? 0) + 0.70710677) < 1e-4)
        #expect(abs((normalAttribute?.getY(4) ?? 0) + 0.70710677) < 1e-4)
    }

    @Test("Generates planar caps with projected UVs")
    func cappedLoft() {
        let geometry = LoftGeometry(squareSections(), LoftGeometry.Options(capStart: true, capEnd: true))
        #expect(geometry.parameters.capStart)
        #expect(geometry.parameters.capEnd)
        #expect(geometry.getAttribute("position")?.count == 18)
        #expect(geometry.getAttribute("uv")?.count == 18)
        #expect(geometry.getAttribute("normal")?.count == 18)
        let index = geometry.getIndex()
        #expect(index?.count == 36)
        let indexAttribute = index as? BufferAttribute
        let expectedCapIndices = [12, 13, 10, 10, 11, 12, 16, 17, 14, 14, 15, 16]
        for (offset, expected) in expectedCapIndices.enumerated() {
            #expect(Int(indexAttribute?.getX(24 + offset) ?? -1) == expected)
        }
        let uv = geometry.getAttribute("uv") as? BufferAttribute
        let expectedCapUVs: [CGFloat] = [0, 0, 1, 0, 1, 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 1]
        for (offset, expected) in expectedCapUVs.enumerated() {
            let component = offset % 2 == 0 ? uv?.getX(10 + offset / 2) : uv?.getY(10 + offset / 2)
            #expect(abs((component ?? -1) - expected) < 1e-5)
        }
    }

    @Test("Lofts an open strip")
    func openLoft() {
        let geometry = LoftGeometry(squareSections(), LoftGeometry.Options(closed: false))
        #expect(!geometry.parameters.closed)
        #expect(geometry.getAttribute("position")?.count == 8)
        #expect(geometry.getAttribute("uv")?.count == 8)
        #expect(geometry.getIndex()?.count == 18)
    }

    @Test("Copies and clones parameters")
    func copyAndClone() {
        let sections = squareSections()
        let geometry = LoftGeometry(sections, LoftGeometry.Options(closed: false, capStart: true))
        let clone = geometry.clone()
        #expect(clone !== geometry)
        #expect(clone.parameters == geometry.parameters)
        #expect(clone.getAttribute("position")?.count == geometry.getAttribute("position")?.count)
        let copy = LoftGeometry()
        copy.copy(geometry)
        #expect(copy.parameters == geometry.parameters)
        #expect(copy.isLoftGeometry)
    }

    @Test("Rejects invalid section input")
    func invalidSections() {
        let single = LoftGeometry([[Vector3(0, 0, 0)]])
        #expect(single.parameters.sections.count == 1)
        #expect(single.getAttribute("position") == nil)
        let mismatched = LoftGeometry([
            [Vector3(0, 0, 0), Vector3(1, 0, 0)],
            [Vector3(0, 1, 0)],
        ])
        #expect(mismatched.getAttribute("position") == nil)
    }
}
