import Testing

@testable import ThreeSnapshotTesting

@Suite("SnapshotComparator")
struct SnapshotComparatorTests {
    private func bitmap(_ pixels: [(r: UInt8, g: UInt8, b: UInt8, a: UInt8)]) -> SnapshotBitmap {
        var target = SnapshotComparator.makeSolid(width: 2, height: 2, r: 0, g: 0, b: 0, a: 255)
        for (index, pixel) in pixels.enumerated() where index < 4 {
            target.setPixel(
                x: index % 2,
                y: index / 2,
                SnapshotPixel(r: pixel.r, g: pixel.g, b: pixel.b, a: pixel.a),
            )
        }
        return target
    }

    @Test("identical bitmaps pass")
    func identicalPass() {
        let a = SnapshotComparator.makeSolid(width: 2, height: 2, r: 10, g: 20, b: 30)
        let b = a
        let result = SnapshotComparator.compare(a, b)
        #expect(result.passes)
        #expect(result.imageSizeMatches)
        #expect(result.mismatchedPixels == 0)
        #expect(result.maxObservedChannelDelta == 0)
        #expect(result.meanAbsoluteError == 0)
    }

    @Test("single channel delta above tolerance fails")
    func deltaAboveToleranceFails() {
        var actual = SnapshotComparator.makeSolid(width: 2, height: 2, r: 100, g: 100, b: 100)
        let expected = actual
        actual.setPixel(x: 0, y: 0, SnapshotPixel(r: 103, g: 100, b: 100, a: 255))
        let result = SnapshotComparator.compare(actual, expected, tolerance: SnapshotTolerance(maxChannelDelta: 2))
        #expect(!result.passes)
        #expect(result.mismatchedPixels == 1)
        #expect(result.totalPixels == 4)
        #expect(result.maxObservedChannelDelta == 3)
    }

    @Test("delta within tolerance passes")
    func deltaWithinTolerancePasses() {
        var actual = SnapshotComparator.makeSolid(width: 2, height: 2, r: 100, g: 100, b: 100)
        let expected = actual
        actual.setPixel(x: 0, y: 0, SnapshotPixel(r: 101, g: 100, b: 100, a: 255))
        let result = SnapshotComparator.compare(actual, expected, tolerance: SnapshotTolerance(maxChannelDelta: 2))
        #expect(result.passes)
        #expect(result.mismatchedPixels == 0)
        #expect(result.maxObservedChannelDelta == 1)
        #expect(abs(result.meanAbsoluteError - 1.0 / (255.0 * 16.0)) < 1e-12)
    }

    @Test("mean absolute error limit fails even when pixel deltas are within channel limit")
    func meanAbsoluteErrorFails() {
        var actual = SnapshotComparator.makeSolid(width: 2, height: 2, r: 100, g: 100, b: 100)
        let expected = actual
        for index in 0..<4 {
            actual.setPixel(x: index % 2, y: index / 2, SnapshotPixel(r: 102, g: 102, b: 102, a: 255))
        }
        let result = SnapshotComparator.compare(
            actual,
            expected,
            tolerance: SnapshotTolerance(
                maxChannelDelta: 2,
                maxMismatchedPixelFraction: 1,
                maxMeanAbsoluteError: 0.001,
            ),
        )
        #expect(!result.passes)
        #expect(result.mismatchedPixels == 0)
    }

    @Test("different dimensions fail")
    func dimensionMismatchFails() {
        let a = SnapshotComparator.makeSolid(width: 2, height: 2, r: 0, g: 0, b: 0)
        let b = SnapshotComparator.makeSolid(width: 3, height: 2, r: 0, g: 0, b: 0)
        let result = SnapshotComparator.compare(a, b)
        #expect(!result.passes)
        #expect(!result.imageSizeMatches)
    }

    @Test("difference image marks changed pixels red")
    func differenceImage() {
        var actual = SnapshotComparator.makeSolid(width: 2, height: 1, r: 10, g: 10, b: 10)
        let expected = SnapshotComparator.makeSolid(width: 2, height: 1, r: 10, g: 10, b: 10)
        actual.setPixel(x: 1, y: 0, SnapshotPixel(r: 20, g: 10, b: 10, a: 255))
        let diff = SnapshotComparator.differenceImage(actual, expected)
        #expect(diff.pixel(x: 0, y: 0) == SnapshotPixel(r: 32, g: 32, b: 32, a: 255))
        #expect(diff.pixel(x: 1, y: 0) == SnapshotPixel(r: 10, g: 0, b: 0, a: 255))
    }
}
