import Foundation
import Testing

@testable import ThreeSnapshotTesting

@Suite("SnapshotPNG")
struct SnapshotPNGTests {
    @Test("round trips RGBA bitmap")
    func roundTrip() throws {
        var original = SnapshotComparator.makeSolid(width: 3, height: 2, r: 12, g: 34, b: 56, a: 255)
        original.setPixel(x: 1, y: 1, SnapshotPixel(r: 200, g: 100, b: 50, a: 255))
        let data = try SnapshotPNG.encode(original)
        #expect(data.count > 8)
        #expect(Array(data.prefix(8)) == [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
        let decoded = try SnapshotPNG.decode(data)
        #expect(decoded == original)
    }

    @Test("invalid data throws")
    func invalidData() {
        #expect(throws: SnapshotPNGError.self) {
            _ = try SnapshotPNG.decode(Data([1, 2, 3, 4]))
        }
    }
}
