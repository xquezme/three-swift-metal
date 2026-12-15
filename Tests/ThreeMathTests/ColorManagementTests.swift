import CoreGraphics
import Testing

@testable import ThreeMath

@Suite("ColorManagement")
struct ColorManagementTests {
    @Test("enabled")
    func enabled() {
        withColorManagementTestLock {
            #expect(ColorManagement.enabled)
        }
    }

    @Test("getters")
    func getters() {
        withColorManagementTestLock {
            #expect(ColorManagement.workingColorSpace == .srgbLinear)
            #expect(ColorManagement.getTransfer(.noColorSpace) == .linear)
            #expect(ColorManagement.getTransfer(.srgb) == .srgb)
            #expect(ColorManagement.getTransfer(.srgbLinear) == .linear)
            #expect(ColorManagement.getPrimaries(.srgb).count == 6)
            #expect(ColorManagement.getToneMappingMode(.srgb) == "standard")
            #expect(ColorManagement._getDrawingBufferColorSpace(.srgb) == .srgb)
            #expect(ColorManagement._getUnpackColorSpace(.srgbLinear) == .srgb)

            var luminance = Vector3()
            ColorManagement.getLuminanceCoefficients(&luminance)
            expectClose(luminance, Vector3(0.2126, 0.7152, 0.0722))
        }
    }

    @Test("_getMatrix")
    func getMatrix() {
        withColorManagementTestLock {
            let linearDisplayP3ColorSpace = ColorSpace(rawValue: "test-display-p3-linear")!

            defer {
                var spaces = ColorManagement.spaces
                spaces.removeValue(forKey: linearDisplayP3ColorSpace)
                ColorManagement.spaces = spaces
            }

            ColorManagement.define([
                linearDisplayP3ColorSpace: ColorSpaceDefinition(
                    primaries: [0.680, 0.320, 0.265, 0.690, 0.150, 0.060],
                    whitePoint: [0.3127, 0.3290],
                    transfer: LinearTransfer,
                    toXYZ: withValue(Matrix3()) {
                        $0.set(
                            0.4865709,
                            0.2656677,
                            0.1982173,
                            0.2289746,
                            0.6917385,
                            0.0792869,
                            0.0000000,
                            0.0451134,
                            1.0439444,
                        )
                    },
                    fromXYZ: withValue(Matrix3()) {
                        $0.set(
                            2.4934969,
                            -0.9313836,
                            -0.4027108,
                            -0.8294890,
                            1.7626641,
                            0.0236247,
                            0.0358458,
                            -0.0761724,
                            0.9568845,
                        )
                    },
                    luminanceCoefficients: [0.2289, 0.6917, 0.0793],
                )
            ])

            var matrix = Matrix3()
            var vector = Vector3()
            var color = Color()

            let conversions: [(ColorSpace, ColorSpace)] = [
                (LinearSRGBColorSpace, linearDisplayP3ColorSpace),
                (linearDisplayP3ColorSpace, LinearSRGBColorSpace),
            ]

            for (source, target) in conversions {
                ColorManagement._getMatrix(&matrix, source, target)

                for rgb: [CGFloat] in [[1, 1, 1], [1, 0, 0], [0.2, 0.5, 0.8]] {
                    vector.fromArray(rgb)
                    vector.applyMatrix3(matrix)
                    color.fromArray(rgb)
                    ColorManagement.convert(&color, source, target)

                    #expect(abs(vector.x - color.r) < eps)
                    #expect(abs(vector.y - color.g) < eps)
                    #expect(abs(vector.z - color.b) < eps)
                }
            }
        }
    }
}
