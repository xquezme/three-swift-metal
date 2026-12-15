import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

private let gcodeFixture = """
    ; simple toolpath
    G90
    G0 X2 Y0 Z0
    G1 X10 Y0 Z0 E1 F1200
    G1 X10 Y10 Z0 E2
    G0 X0 Y10 Z0
    """

private let layeredGCodeFixture = """
    G90
    G0 X0 Y0 Z0
    G1 X1 Y0 Z0 E1
    G1 X2 Y0 Z1 E2
    """

@MainActor
@Suite("GCodeLoader")
struct GCodeLoaderTests {
    @Test("Extending")
    func extending() {
        let object = GCodeLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let loader = GCodeLoader()
        #expect(loader.priority == "auto")
        #expect(loader.path == "")
        #expect(loader.splitLayer == false)
    }

    @Test("parse toolpath")
    func parseToolpath() throws {
        let object = try GCodeLoader().parse(gcodeFixture)
        #expect(object.name == "gcode")
        #expect(abs(object.rotation.x - (-CGFloat.pi / 2)) < 0.0001)
        #expect(object.children.count == 2)

        let extruded = object.children[0] as? LineSegments
        let path = object.children[1] as? LineSegments
        #expect(extruded?.name == "layer1")
        #expect(path?.name == "layer1")
        #expect((extruded?.material as? LineBasicMaterial)?.name == "extruded")
        #expect((path?.material as? LineBasicMaterial)?.name == "path")
        #expect((extruded?.material as? LineBasicMaterial)?.color == Color(0x00FF00))
        #expect((path?.material as? LineBasicMaterial)?.color == Color(0xFF0000))

        let extrudedPositions = extruded?.geometry.getAttribute("position") as? BufferAttribute
        let pathPositions = path?.geometry.getAttribute("position") as? BufferAttribute
        #expect(extrudedPositions?.count == 4)
        #expect(pathPositions?.count == 4)
        #expect(
            pathPositions?.array.toArray() == [
                0, 0, 0, 2, 0, 0,
                10, 10, 0, 0, 10, 0,
            ]
        )
        #expect(
            extrudedPositions?.array.toArray() == [
                2, 0, 0, 10, 0, 0,
                10, 0, 0, 10, 10, 0,
            ]
        )
    }

    @Test("split layers")
    func splitLayers() throws {
        let loader = GCodeLoader()
        loader.splitLayer = true
        let object = try loader.parse(layeredGCodeFixture)
        #expect(object.children.count == 4)
        #expect(object.children.map(\.name) == ["layer0", "layer0", "layer1", "layer1"])
        let firstLayer = object.children[0] as? LineSegments
        let secondLayer = object.children[2] as? LineSegments
        let firstPositions = firstLayer?.geometry.getAttribute("position") as? BufferAttribute
        let secondLayerPositions = secondLayer?.geometry.getAttribute("position") as? BufferAttribute
        #expect(firstPositions?.array.toArray() == [0, 0, 0, 1, 0, 0])
        #expect(secondLayerPositions?.array.toArray() == [1, 0, 0, 2, 0, 1])
        let pathSegments = object.children[1] as? LineSegments
        let path = pathSegments?.geometry.getAttribute("position") as? BufferAttribute
        #expect(path?.count == 2)
        #expect(path?.array.toArray() == [0, 0, 0, 0, 0, 0])
    }

    @Test("relative positioning and extrusion override")
    func relativePositioning() throws {
        let fixture = """
            G91
            M83
            G0 X1 Y2 Z3
            G1 X2 Y3 Z4 E1
            G1 X1 Y1 Z1 E2
            """
        let object = try GCodeLoader().parse(fixture)
        let extruded = object.children[0] as? LineSegments
        let positions = extruded?.geometry.getAttribute("position") as? BufferAttribute
        #expect(positions?.count == 4)
        #expect(
            positions?.array.toArray() == [
                1, 2, 3, 3, 5, 7,
                3, 5, 7, 4, 6, 8,
            ]
        )
    }

    @Test("G92 set position and typed load")
    func setPosition() async throws {
        let fixture = """
            G90
            M82
            G92 X5 Y5 Z5 E0
            G1 X6 Y5 Z5 E1
            G1 X7 Y5 Z5 E2
            """
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = try writeTemporaryFile(name: "toolpath.gcode", data: Data(fixture.utf8), in: directory)

        let loader = GCodeLoader()
        let object = try await awaitLoaderCallback { onLoad, onError in
            loader.load(url.path, { (object: Group) in onLoad(object) }, nil, onError)
        }
        let positions = (object.children[0] as? LineSegments)?.geometry.getAttribute("position") as? BufferAttribute
        #expect(
            positions?.array.toArray() == [
                5, 5, 5, 6, 5, 5,
                6, 5, 5, 7, 5, 5,
            ]
        )
        let loaded = try await loader.loadAsync(url.path) as? Group
        #expect(loaded?.children.count == 2)
    }

    @Test("base entry point")
    func baseEntryPoint() throws {
        let result = GCodeLoader().parse(gcodeFixture as Any) as? Group
        #expect(result?.children.count == 2)
        let dataResult = GCodeLoader().parse(Data(gcodeFixture.utf8) as Any) as? Group
        #expect(dataResult?.children.count == 2)
        #expect(GCodeLoader().parse(42 as Any) == nil)
    }
}
