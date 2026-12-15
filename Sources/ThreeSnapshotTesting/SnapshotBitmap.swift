import Foundation
import ThreeMacros

@ThreeMemberwiseInit
public struct SnapshotPixel: Sendable, Equatable {
    public var r: UInt8
    public var g: UInt8
    public var b: UInt8
    @ThreeInit(default: 255)
    public var a: UInt8
}

public struct SnapshotBitmap: Sendable, Equatable {
    public let width: Int
    public let height: Int
    public var pixels: [UInt8]

    public init(width: Int, height: Int, pixels: [UInt8]) {
        precondition(width > 0 && height > 0, "SnapshotBitmap dimensions must be positive")
        precondition(pixels.count == width * height * 4, "SnapshotBitmap pixel buffer has wrong size")
        self.width = width
        self.height = height
        self.pixels = pixels
    }

    public func pixel(x: Int, y: Int) -> SnapshotPixel {
        precondition((0..<width).contains(x) && (0..<height).contains(y), "pixel out of bounds")
        let offset = (y * width + x) * 4
        return SnapshotPixel(
            r: pixels[offset],
            g: pixels[offset + 1],
            b: pixels[offset + 2],
            a: pixels[offset + 3],
        )
    }

    public mutating func setPixel(x: Int, y: Int, _ pixel: SnapshotPixel) {
        precondition((0..<width).contains(x) && (0..<height).contains(y), "pixel out of bounds")
        let offset = (y * width + x) * 4
        pixels[offset] = pixel.r
        pixels[offset + 1] = pixel.g
        pixels[offset + 2] = pixel.b
        pixels[offset + 3] = pixel.a
    }
}
