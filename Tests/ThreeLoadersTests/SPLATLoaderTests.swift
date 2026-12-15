import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMath

@MainActor
@Suite("SPLATLoader")
struct SPLATLoaderTests {
    private func makeSplatData() -> Data {
        var bytes = [UInt8](repeating: 0, count: 32)
        func writeFloat(_ value: CGFloat, at offset: Int) {
            let bits = value.floatBitPattern
            bytes[offset] = UInt8(bits & 0xff)
            bytes[offset + 1] = UInt8((bits >> 8) & 0xff)
            bytes[offset + 2] = UInt8((bits >> 16) & 0xff)
            bytes[offset + 3] = UInt8((bits >> 24) & 0xff)
        }
        writeFloat(1, at: 0)
        writeFloat(2, at: 4)
        writeFloat(3, at: 8)
        writeFloat(2, at: 12)
        writeFloat(3, at: 16)
        writeFloat(4, at: 20)
        bytes[24] = 10
        bytes[25] = 20
        bytes[26] = 30
        bytes[27] = 40
        bytes[28] = 128
        bytes[29] = 128
        bytes[30] = 128
        bytes[31] = 128
        return Data(bytes)
    }

    @Test("Extending and instancing")
    func extending() {
        let loader = SPLATLoader()
        let base: Loader = loader
        #expect(base === loader)
        #expect(loader.priority == "auto")
    }

    @Test("Parses fixed-width .splat data")
    func parseSplat() throws {
        let geometry = try SPLATLoader().parse(makeSplatData())
        #expect((geometry as Any) is BufferGeometry)
        let position = geometry.getAttribute("position") as? BufferAttribute
        #expect(position?.count == 1)
        #expect(position?.array.toArray() == [1, 2, 3])
        let covariance = geometry.getAttribute("covariance") as? BufferAttribute
        let covarianceValues = covariance?.array.toArray() ?? []
        #expect(covarianceValues.count == 6)
        #expect(abs(covarianceValues[0] - 4) < 1e-6)
        #expect(abs(covarianceValues[1]) < 1e-6)
        #expect(abs(covarianceValues[2]) < 1e-6)
        #expect(abs(covarianceValues[3] - 9) < 1e-6)
        #expect(abs(covarianceValues[4]) < 1e-6)
        #expect(abs(covarianceValues[5] - 16) < 1e-6)
        let color = geometry.getAttribute("color") as? BufferAttribute
        #expect(color?.array.toArray() == [10, 20, 30, 40])
        #expect(color?.normalized == true)
        #expect(geometry.boundingBox != nil)
        #expect(geometry.boundingSphere != nil)
    }

    @Test("Rejects invalid .splat byte length")
    func invalidLength() {
        #expect(throws: Error.self) {
            _ = try SPLATLoader().parse(Data([1, 2, 3]))
        }
    }

    @Test("Gaussian splat utilities")
    func utilities() throws {
        #expect(abs(GaussianSplatUtils.SH_C0 - 0.28209479) < 1e-6)
        #expect(GaussianSplatUtils.SH_BAND_COMPONENTS == [0, 9, 15, 21])
        #expect(GaussianSplatUtils.SH_BAND_WORDS == [0, 3, 4, 6])
        #expect(abs(GaussianSplatUtils.sigmoid(0) - 0.5) < 1e-6)
        #expect(abs(GaussianSplatUtils.sh0ToLinear(0) - 0.5) < 1e-6)
        #expect(abs(GaussianSplatUtils.linearToSH0(0.5)) < 1e-6)
        var colors = [CGFloat](repeating: 0, count: 4)
        GaussianSplatUtils.writeColorBytes(&colors, 0, 1, 2, 3, 4)
        #expect(colors == [1, 2, 3, 4])
        GaussianSplatUtils.writeColorBytesFromSH0(&colors, 0, 0, 0, 0, 1)
        #expect(abs(colors[0] - 127.5) < 0.01)
        #expect(abs(colors[3] - 255) < 0.01)
        let geometry = try GaussianSplatUtils.createGaussianSplatGeometry(
            [1, 2, 3],
            [1, 0, 0, 1, 0, 1],
            [1, 2, 3, 4],
        )
        #expect(geometry.getAttribute("position")?.count == 1)
        #expect(geometry.getAttribute("covariance")?.count == 1)
        #expect(geometry.getAttribute("color")?.count == 1)
    }
}
