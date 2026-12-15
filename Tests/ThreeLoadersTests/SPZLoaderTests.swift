import Foundation
import Testing
import ThreeCore
import ThreeLoaders
import ThreeMath

@MainActor
@Suite("SPZLoader")
struct SPZLoaderTests {
    @Test("Parses raw SPZ v2 geometry")
    func spz() throws {
        var bytes: [UInt8] = []
        func u32(_ v: UInt32) { for i in 0..<4 { bytes.append(UInt8((v >> (i * 8)) & 0xff)) } }
        func i24(_ v: Int) {
            let u = UInt32(bitPattern: Int32(v))
            bytes.append(UInt8(u & 0xff))
            bytes.append(UInt8((u >> 8) & 0xff))
            bytes.append(UInt8((u >> 16) & 0xff))
        }
        u32(0x5053_474e)
        u32(2)
        u32(2)
        bytes.append(0)
        bytes.append(8)
        bytes.append(0)
        bytes.append(0)
        i24(256)
        i24(512)
        i24(-256)
        i24(768)
        i24(0)
        i24(256)
        bytes.append(contentsOf: [255, 128])
        bytes.append(contentsOf: [128, 64, 32, 200, 100, 50])
        bytes.append(contentsOf: [128, 128, 128, 128, 128, 128])
        bytes.append(contentsOf: [128, 128, 128, 128, 128, 128])
        #expect(bytes.count == 54)
        let geometry = try SPZLoader().parse(Data(bytes))
        #expect(geometry.attributes["position"]?.count == 2)
        #expect(geometry.attributes["covariance"]?.count == 2)
        #expect(geometry.attributes["color"]?.count == 2)
        let position = geometry.attributes["position"] as? BufferAttribute
        #expect(position?.getX(0) == 1)
        #expect(position?.getY(0) == 2)
        #expect(position?.getZ(0) == -1)
        #expect(position?.getX(1) == 3)
        #expect(geometry.boundingSphere != nil)

        var bad = Data()
        #expect(throws: SPZLoaderError.self) { try SPZLoader().parse(bad) }
        bad = Data([1, 0, 0, 0, 0, 0, 0, 0])
        #expect(throws: SPZLoaderError.self) { try SPZLoader().parse(bad) }
        var short = Data(bytes.prefix(20))
        #expect(throws: SPZLoaderError.self) { try SPZLoader().parse(short) }
    }
}
