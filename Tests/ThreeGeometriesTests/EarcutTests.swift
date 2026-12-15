import CoreGraphics
import Foundation
import Testing

@testable import ThreeGeometries

@Suite("Earcut")
struct EarcutTests {
    @Test("triangulate simple polygon")
    func triangulateSimplePolygon() {
        let triangles = Earcut.triangulate([0, 0, 0, 1, 1, 1, 1, 0])
        #expect(triangles == [1, 0, 3, 3, 2, 1])
    }

    @Test("triangulate polygon with hole")
    func triangulatePolygonWithHole() {
        let data: [CGFloat] = [
            0, 0, 0, 1, 1, 1, 1, 0,
            0.25, 0.25, 0.75, 0.25, 0.75, 0.75, 0.25, 0.75,
        ]
        let triangles = Earcut.triangulate(data, [4])
        #expect(triangles.count == 24)
        #expect(
            triangles == [
                0, 4, 7,
                5, 4, 0,
                1, 0, 7,
                5, 0, 3,
                2, 1, 7,
                6, 5, 3,
                2, 7, 6,
                6, 3, 2,
            ]
        )
    }

    @Test("triangulate with dimension three")
    func triangulateDimensionThree() {
        let data: [CGFloat] = [
            0, 0, 0,
            1, 0, 0,
            1, 1, 0,
            0, 1, 0,
        ]
        let triangles = Earcut.triangulate(data, [], 3)
        #expect(triangles.count == 6)
        #expect(Set(triangles) == [0, 1, 2, 3])
    }

    @Test("triangulate concave polygon")
    func triangulateConcavePolygon() {
        let data: [CGFloat] = [
            0, 0, 0, 2, 1, 1, 2, 2, 2, 0,
        ]
        let triangles = Earcut.triangulate(data)
        #expect(triangles == [4, 3, 2, 2, 1, 0, 0, 4, 2])
    }

    @Test("triangulate degenerate input")
    func triangulateDegenerateInput() {
        #expect(Earcut.triangulate([]).isEmpty)
        #expect(Earcut.triangulate([0, 0, 1, 1]).isEmpty)
        #expect(Earcut.triangulate([0, 0, 1, 0, 2, 0]).isEmpty)
    }

    @Test("triangulate large polygon")
    func triangulateLargePolygon() {
        var data: [CGFloat] = []
        let count = 50
        for i in 0..<count {
            let angle = CGFloat(i) / CGFloat(count) * .pi * 2
            data.append(cos(angle))
            data.append(sin(angle))
        }
        let triangles = Earcut.triangulate(data)
        #expect(triangles.count == (count - 2) * 3)
        for index in triangles {
            #expect(index >= 0 && index < count)
        }
    }
}
