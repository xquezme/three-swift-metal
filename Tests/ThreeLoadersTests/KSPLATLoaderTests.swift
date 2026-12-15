import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders

@MainActor
@Suite("KSPLATLoader")
struct KSPLATLoaderTests {
    private func makeKSplat() -> Data {
        var bytes = [UInt8](repeating: 0, count: 5164)
        bytes[0] = 0
        bytes[1] = 1
        func writeUInt16(_ value: Int, _ offset: Int) {
            bytes[offset] = UInt8(value & 0xff)
            bytes[offset + 1] = UInt8((value >> 8) & 0xff)
        }
        func writeUInt32(_ value: Int, _ offset: Int) {
            bytes[offset] = UInt8(value & 0xff)
            bytes[offset + 1] = UInt8((value >> 8) & 0xff)
            bytes[offset + 2] = UInt8((value >> 16) & 0xff)
            bytes[offset + 3] = UInt8((value >> 24) & 0xff)
        }
        func writeFloat(_ value: CGFloat, _ offset: Int) {
            writeUInt32(Int(value.floatBitPattern), offset)
        }
        writeUInt32(1, 4)
        writeUInt32(1, 8)
        writeUInt32(1, 12)
        writeUInt32(1, 16)
        writeUInt16(0, 20)
        let section = 4096
        writeUInt32(1, section)
        writeUInt32(1, section + 4)
        writeUInt32(0, section + 8)
        writeUInt32(0, section + 12)
        writeUInt32(0, section + 16)
        writeUInt16(0, section + 20)
        writeUInt32(0, section + 24)
        writeUInt32(0, section + 32)
        writeUInt32(0, section + 36)
        writeUInt16(0, section + 40)
        let data = 4096 + 1024
        writeFloat(1, data)
        writeFloat(2, data + 4)
        writeFloat(3, data + 8)
        writeFloat(0.1, data + 12)
        writeFloat(0.2, data + 16)
        writeFloat(0.3, data + 20)
        writeFloat(1, data + 24)
        writeFloat(0, data + 28)
        writeFloat(0, data + 32)
        writeFloat(0, data + 36)
        bytes[data + 40] = 255
        bytes[data + 41] = 128
        bytes[data + 42] = 64
        bytes[data + 43] = 255
        return Data(bytes)
    }

    @Test("Parses a single uncompressed splat")
    func parseSingleSplat() throws {
        let geometry = try KSPLATLoader().parse(makeKSplat())
        let position = geometry.attributes["position"] as? BufferAttribute
        #expect(position?.count == 1)
        #expect(position?.getX(0) == 1)
        #expect(position?.getY(0) == 2)
        #expect(position?.getZ(0) == 3)
        #expect(geometry.attributes["covariance"]?.count == 1)
        #expect(geometry.attributes["color"]?.count == 1)
        #expect(geometry.boundingBox != nil)
        #expect(geometry.boundingSphere != nil)
    }

    @Test("Rejects invalid headers and truncated payloads")
    func rejectsInvalidData() {
        let loader = KSPLATLoader()
        #expect(throws: Error.self) { _ = try loader.parse(Data([0, 0, 0])) }
        var short = makeKSplat()
        short.removeLast(100)
        #expect(throws: Error.self) { _ = try loader.parse(short) }
        var badVersion = makeKSplat()
        badVersion[0] = 1
        #expect(throws: Error.self) { _ = try loader.parse(badVersion) }
    }
}
