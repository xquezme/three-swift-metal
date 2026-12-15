import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMath

@MainActor
@Suite("XYZLoader")
struct XYZLoaderTests {
    @Test("Parses XYZ positions and skips comments")
    func parseXYZ() throws {
        let geometry = XYZLoader().parse(
            """
            # comment
            1 2 3
            4 5 6
            """
        )
        let position = geometry.attributes["position"] as! BufferAttribute
        #expect(position.count == 2)
        #expect(position.toArray() == [1, 2, 3, 4, 5, 6])
        #expect(geometry.attributes["color"] == nil)
    }

    @Test("Parses XYZRGB colors from sRGB")
    func parseXYZRGB() throws {
        let geometry = XYZLoader().parse("1 2 3 255 0 0\n4 5 6 0 255 0\n")
        let position = geometry.attributes["position"] as! BufferAttribute
        let color = geometry.attributes["color"] as! BufferAttribute
        #expect(position.toArray() == [1, 2, 3, 4, 5, 6])
        #expect(color.count == 2)
        #expect(abs(color.getX(0) - 1) < 1e-5)
        #expect(abs(color.getY(0)) < 1e-5)
        #expect(abs(color.getX(1)) < 1e-5)
        #expect(abs(color.getY(1) - 1) < 1e-5)
    }
}
