import Foundation

public struct SnapshotComparison: Sendable, Equatable {
    public let passes: Bool
    public let imageSizeMatches: Bool
    public let mismatchedPixels: Int
    public let totalPixels: Int
    public let maxObservedChannelDelta: UInt8
    public let meanAbsoluteError: Double

    public var mismatchedPixelFraction: Double {
        totalPixels == 0 ? 0 : Double(mismatchedPixels) / Double(totalPixels)
    }
}

public enum SnapshotComparator: Sendable {
    public static func compare(
        _ actual: SnapshotBitmap,
        _ expected: SnapshotBitmap,
        tolerance: SnapshotTolerance = SnapshotTolerance(),
    ) -> SnapshotComparison {
        guard actual.width == expected.width, actual.height == expected.height else {
            return SnapshotComparison(
                passes: false,
                imageSizeMatches: false,
                mismatchedPixels: 0,
                totalPixels: 0,
                maxObservedChannelDelta: 0,
                meanAbsoluteError: 0,
            )
        }

        let width = actual.width
        let height = actual.height
        let totalPixels = width * height
        var mismatchedPixels = 0
        var maxChannelDelta: UInt8 = 0
        var absoluteErrorSum = 0

        actual.pixels.withUnsafeBufferPointer { actualBuffer in
            expected.pixels.withUnsafeBufferPointer { expectedBuffer in
                var offset = 0
                let end = actualBuffer.count
                while offset < end {
                    var pixelMismatched = false
                    for channel in 0..<4 {
                        let delta = abs(Int(actualBuffer[offset + channel]) - Int(expectedBuffer[offset + channel]))
                        absoluteErrorSum += delta
                        if delta > Int(maxChannelDelta) {
                            maxChannelDelta = UInt8(delta)
                        }
                        if delta > Int(tolerance.maxChannelDelta) {
                            pixelMismatched = true
                        }
                    }
                    if pixelMismatched { mismatchedPixels += 1 }
                    offset += 4
                }
            }
        }

        let meanAbsoluteError = Double(absoluteErrorSum) / (255.0 * Double(totalPixels * 4))
        let mismatchFraction = Double(mismatchedPixels) / Double(totalPixels)
        let passes =
            mismatchFraction <= tolerance.maxMismatchedPixelFraction
            && meanAbsoluteError <= tolerance.maxMeanAbsoluteError

        return SnapshotComparison(
            passes: passes,
            imageSizeMatches: true,
            mismatchedPixels: mismatchedPixels,
            totalPixels: totalPixels,
            maxObservedChannelDelta: maxChannelDelta,
            meanAbsoluteError: meanAbsoluteError,
        )
    }

    public static func differenceImage(_ actual: SnapshotBitmap, _ expected: SnapshotBitmap) -> SnapshotBitmap {
        let width = min(actual.width, expected.width)
        let height = min(actual.height, expected.height)
        var output = makeSolid(width: max(width, 1), height: max(height, 1), r: 32, g: 32, b: 32)

        for y in 0..<height {
            for x in 0..<width {
                let a = actual.pixel(x: x, y: y)
                let e = expected.pixel(x: x, y: y)
                let deltas = [
                    abs(Int(a.r) - Int(e.r)),
                    abs(Int(a.g) - Int(e.g)),
                    abs(Int(a.b) - Int(e.b)),
                    abs(Int(a.a) - Int(e.a)),
                ]
                let maxDelta = deltas.max() ?? 0
                if maxDelta > 0 {
                    output.setPixel(x: x, y: y, SnapshotPixel(r: UInt8(maxDelta), g: 0, b: 0, a: 255))
                }
            }
        }
        return output
    }

    public static func makeSolid(
        width: Int,
        height: Int,
        r: UInt8,
        g: UInt8,
        b: UInt8,
        a: UInt8 = 255,
    ) -> SnapshotBitmap {
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        for offset in stride(from: 0, to: pixels.count, by: 4) {
            pixels[offset] = r
            pixels[offset + 1] = g
            pixels[offset + 2] = b
            pixels[offset + 3] = a
        }
        return SnapshotBitmap(width: width, height: height, pixels: pixels)
    }
}
