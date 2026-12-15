import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
import ThreeCore
import ThreeLoaders

@MainActor
@Suite("MDDLoader")
struct MDDLoaderTests {
    private func bigEndian(_ value: UInt32) -> [UInt8] {
        [
            UInt8((value >> 24) & 0xff),
            UInt8((value >> 16) & 0xff),
            UInt8((value >> 8) & 0xff),
            UInt8(value & 0xff),
        ]
    }

    private func bigEndian(_ value: CGFloat) -> [UInt8] {
        bigEndian(value.floatBitPattern)
    }

    @Test("Parses frames, morph targets, and influence clip")
    func parse() throws {
        var bytes: [UInt8] = []
        bytes += bigEndian(UInt32(2))
        bytes += bigEndian(UInt32(2))
        bytes += bigEndian(CGFloat(0))
        bytes += bigEndian(CGFloat(1))
        bytes += bigEndian(CGFloat(1)) + bigEndian(CGFloat(2)) + bigEndian(CGFloat(3))
        bytes += bigEndian(CGFloat(4)) + bigEndian(CGFloat(5)) + bigEndian(CGFloat(6))
        bytes += bigEndian(CGFloat(7)) + bigEndian(CGFloat(8)) + bigEndian(CGFloat(9))
        bytes += bigEndian(CGFloat(10)) + bigEndian(CGFloat(11)) + bigEndian(CGFloat(12))
        let result = try MDDLoader().parse(Data(bytes))
        #expect(result.morphTargets.count == 2)
        #expect(result.morphTargets[0].name == "morph_0")
        #expect(result.morphTargets[0].toArray() == [1, 2, 3, 4, 5, 6])
        #expect(result.morphTargets[1].toArray() == [7, 8, 9, 10, 11, 12])
        #expect(result.clip.name == "default")
        #expect(result.clip.duration == 1)
        #expect(result.clip.tracks.count == 1)
        #expect(result.clip.tracks[0].name == ".morphTargetInfluences")
        #expect((result.clip.tracks[0].toJSON()["values"] as? [CGFloat]) == [1, 0, 0, 1])
    }

    @Test("Rejects truncated data")
    func truncated() {
        #expect(throws: (any Error).self) {
            _ = try MDDLoader().parse(Data([0, 0]))
        }
    }
}
