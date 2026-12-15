import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders

@MainActor
@Suite("GaussianSplatUtils")
struct GaussianSplatUtilsTests {
    private func pack(_ coefficients: [UInt8]) -> [UInt32] {
        var words: [UInt32] = []
        for index in stride(from: 0, to: coefficients.count, by: 4) {
            var word: UInt32 = 0
            for offset in 0..<4 {
                let value = index + offset < coefficients.count ? coefficients[index + offset] : 0
                word |= UInt32(value) << UInt32(offset * 8)
            }
            words.append(word)
        }
        return words
    }

    @Test("Band constants and color conversion")
    func constants() {
        #expect(GaussianSplatUtils.SH_BAND_WORDS == [0, 3, 4, 6])
        for degree in 1...3 {
            #expect(
                GaussianSplatUtils.SH_BAND_WORDS[degree]
                    == Int(ceil(Double(GaussianSplatUtils.SH_BAND_COMPONENTS[degree]) / 4.0))
            )
        }
        #expect(abs(GaussianSplatUtils.sh0ToLinear(0) - 0.5) < 1e-6)
        #expect(abs(GaussianSplatUtils.linearToSH0(0.5)) < 1e-6)
        #expect(abs(GaussianSplatUtils.sh0ToLinear(GaussianSplatUtils.linearToSH0(0.25)) - 0.25) < 1e-6)
        #expect(abs(GaussianSplatUtils.sigmoid(0) - 0.5) < 1e-6)
        #expect(abs(GaussianSplatUtils.sigmoid(log(3)) - 0.75) < 1e-6)
    }

    @Test("Creates geometry from packed arrays")
    func geometry() throws {
        let geometry = try GaussianSplatUtils.createGaussianSplatGeometry(
            [1, 2, 3],
            [4, 0, 0, 9, 0, 16],
            [128, 128, 128, 128],
        )
        #expect(geometry.getAttribute("position")?.count == 1)
        #expect(geometry.getAttribute("color")?.count == 1)
        #expect(geometry.boundingBox != nil)
        #expect(geometry.boundingSphere != nil)
    }

    @Test("Creates and validates packed spherical harmonics attributes")
    func sphericalHarmonics() throws {
        let coefficients: [UInt8] = [129, 130, 131, 132, 133, 134, 135, 136, 137]
        let packedWords = pack(coefficients)
        let geometry = try GaussianSplatUtils.createGaussianSplatGeometry(
            [1, 2, 3],
            [4, 0, 0, 9, 0, 16],
            [128, 128, 128, 128],
            ["sh1": packedWords],
        )
        let packed = geometry.getAttribute("sphericalHarmonics1") as? BufferAttribute
        #expect(try GaussianSplatUtils.getSphericalHarmonicsDegree(geometry) == 1)
        #expect(packed?.itemSize == GaussianSplatUtils.SH_BAND_WORDS[1])
        #expect(packed?.array.kind == .uint32)
        #expect(packed?.count == 1)

        let band = GaussianSplatUtils.createPackedSphericalHarmonicsBand(1, 1)
        #expect(band.packed == [0x8080_8080, 0x8080_8080, 0x8080_8080])
        #expect(band.bytes.count == 12)

        #expect(throws: Error.self) {
            _ = try GaussianSplatUtils.createSphericalHarmonicsAttribute([1, 2], 1, 1)
        }
        #expect(throws: Error.self) {
            _ = try GaussianSplatUtils.createSphericalHarmonicsAttribute([1, 2, 3], 1, 4)
        }
    }

    @Test("Rejects invalid spherical harmonics layouts")
    func invalidLayouts() throws {
        let geometry = try GaussianSplatUtils.createGaussianSplatGeometry(
            [1, 2, 3],
            [4, 0, 0, 9, 0, 16],
            [128, 128, 128, 128],
            ["sh1": pack([129, 130, 131, 132, 133, 134, 135, 136, 137])],
        )
        geometry.setAttribute(
            "sphericalHarmonics3",
            try GaussianSplatUtils.createSphericalHarmonicsAttribute(
                [1, 2, 3, 4, 5, 6],
                1,
                3,
            ),
        )
        #expect(throws: Error.self) {
            _ = try GaussianSplatUtils.getSphericalHarmonicsDegree(geometry)
        }
    }
}
