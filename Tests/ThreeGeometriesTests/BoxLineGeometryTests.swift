import CoreGraphics
import Testing
import ThreeCore

@testable import ThreeGeometries

@MainActor
@Suite("BoxLineGeometry")
struct BoxLineGeometryTests {
    @Test("Extending and defaults")
    func defaults() {
        let geometry = BoxLineGeometry()
        #expect((geometry as Any) is BufferGeometry)
        #expect(geometry.isBoxLineGeometry)
        #expect(geometry.getAttribute("position")?.count == 48)
        #expect(geometry.getIndex() == nil)
    }

    @Test("Segments produce line grids")
    func segments() {
        let geometry = BoxLineGeometry(2, 4, 6, 2, 3, 4)
        #expect(geometry.getAttribute("position")?.count == 96)
        #expect(geometry.getAttribute("position")?.itemSize == 3)
        if let attribute = geometry.getAttribute("position") as? BufferAttribute {
            var minimum: CGFloat = .greatestFiniteMagnitude
            var maximum: CGFloat = -.greatestFiniteMagnitude
            for index in 0..<attribute.count {
                let x = attribute.getX(index)
                let y = attribute.getY(index)
                let z = attribute.getZ(index)
                minimum = min(minimum, x, y, z)
                maximum = max(maximum, x, y, z)
            }
            #expect(minimum == -3)
            #expect(maximum == 3)
        } else {
            Issue.record("position attribute should be BufferAttribute")
        }
    }
}
