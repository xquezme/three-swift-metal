import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders

@MainActor
@Suite("GaussianSplatPLYLoader")
struct GaussianSplatPLYLoaderTests {
    private func makePLY(shRestCount: Int = 0) -> String {
        var properties = [
            "property float x",
            "property float y",
            "property float z",
            "property float scale_0",
            "property float scale_1",
            "property float scale_2",
            "property float rot_0",
            "property float rot_1",
            "property float rot_2",
            "property float rot_3",
            "property float f_dc_0",
            "property float f_dc_1",
            "property float f_dc_2",
            "property float opacity",
        ]
        for index in 0..<shRestCount {
            properties.append("property float f_rest_\(index)")
        }
        var values: [String] = [
            "1", "2", "3",
            String(log(CGFloat(2))), String(log(CGFloat(3))), String(log(CGFloat(4))),
            "1", "0", "0", "0",
            "0", "0", "0", "0",
        ]
        for index in 0..<shRestCount {
            values.append(String(CGFloat(index) / 128))
        }
        return
            (["ply", "format ascii 1.0", "element vertex 1"] + properties + [
                "end_header", values.joined(separator: " "),
            ]).joined(separator: "\n")
    }

    @Test("Parses a Gaussian splat PLY with no spherical harmonics")
    func noSH() throws {
        let geometry = try GaussianSplatPLYLoader().parse(makePLY())
        let position = geometry.getAttribute("position") as! BufferAttribute
        #expect(position.toArray() == [1, 2, 3])
        let covariance = (geometry.getAttribute("covariance") as! BufferAttribute).toArray()
        #expect(abs(covariance[0] - 4) < 1e-6)
        #expect(abs(covariance[3] - 9) < 1e-6)
        #expect(abs(covariance[5] - 16) < 1e-6)
        let color = (geometry.getAttribute("color") as! BufferAttribute).toArray()
        #expect(color == [128, 128, 128, 128])
    }

    @Test("Detects spherical harmonics degree and remaps f_rest")
    func sphericalHarmonics() throws {
        let geometry = try GaussianSplatPLYLoader().parse(makePLY(shRestCount: 9))
        let expectedBytes = [128, 131, 134, 129, 132, 135, 130, 133, 136, 128, 128, 128]
        var expectedWords: [CGFloat] = []
        for base in stride(from: 0, to: expectedBytes.count, by: 4) {
            let word =
                UInt32(expectedBytes[base])
                | (UInt32(expectedBytes[base + 1]) << 8)
                | (UInt32(expectedBytes[base + 2]) << 16)
                | (UInt32(expectedBytes[base + 3]) << 24)
            expectedWords.append(CGFloat(word))
        }
        let words = (geometry.getAttribute("sphericalHarmonics1") as! BufferAttribute).toArray()
        #expect(words == expectedWords)
    }

    @Test("Parses every supported spherical harmonics degree")
    func degrees() throws {
        for (_, count) in [(0, 0), (1, 9), (2, 24), (3, 45)] {
            let geometry = try GaussianSplatPLYLoader().parse(makePLY(shRestCount: count))
            #expect(geometry.getAttribute("position")?.count == 1)
        }
    }

    @Test("Rejects unsupported f_rest counts")
    func unsupportedRest() {
        #expect(throws: (any Error).self) {
            _ = try GaussianSplatPLYLoader().parse(makePLY(shRestCount: 5))
        }
    }

    @Test("Rejects PLY data missing required properties")
    func missingProperties() {
        let ply = [
            "ply", "format ascii 1.0", "element vertex 1",
            "property float x", "property float y", "property float z",
            "end_header", "1 2 3",
        ].joined(separator: "\n")
        #expect(throws: (any Error).self) {
            _ = try GaussianSplatPLYLoader().parse(ply)
        }
    }
}
