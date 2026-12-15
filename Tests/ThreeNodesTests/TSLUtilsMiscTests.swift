import CoreGraphics
import Foundation
import Testing
import ThreeNodes

/// Tests TSL utility functions.
@MainActor
@Suite("TSLUtilsMisc")
struct TSLUtilsMiscTests {
    private func equirectUVFloat(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> SIMD2<Double> {
        let u = Foundation.atan2(z, x) / (CGFloat.pi * 2) + 0.5
        let v = Foundation.asin(Swift.min(Swift.max(y, -1), 1)) / CGFloat.pi + 0.5
        return SIMD2(u, v)
    }

    private func equirectDirectionFloat(_ u: CGFloat, _ v: CGFloat) -> SIMD3<Double> {
        let theta = (u - 0.5) * CGFloat.pi * 2
        let phi = (v - 0.5) * CGFloat.pi
        let cosPhi = Foundation.cos(phi)
        return SIMD3(cosPhi * Foundation.cos(theta), Foundation.sin(phi), cosPhi * Foundation.sin(theta))
    }

    @Test("equirectUV matches its spherical-coordinate formula")
    func equirectUVValues() throws {
        expectClose(
            try TSLTestGPU.vector2(equirectUV(vec3(1, 0, 0))),
            equirectUVFloat(1, 0, 0),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector2(equirectUV(vec3(0, 0, 1))),
            equirectUVFloat(0, 0, 1),
            1e-5,
        )
        let a = CGFloat(1) / CGFloat(3).squareRoot()
        expectClose(
            try TSLTestGPU.vector2(equirectUV(vec3(a, a, a))),
            equirectUVFloat(a, a, a),
            1e-5,
        )
    }

    @Test("equirectDirection matches its spherical-coordinate formula")
    func equirectDirectionValues() throws {
        expectClose(
            try TSLTestGPU.vector3(equirectDirection(vec2(0.3, 0.4))),
            equirectDirectionFloat(0.3, 0.4),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(equirectDirection(vec2(0.75, 0.5))),
            equirectDirectionFloat(0.75, 0.5),
            1e-5,
        )
    }

    @Test("equirectUV and equirectDirection round-trip each other")
    func equirectRoundTrip() throws {
        let a = CGFloat(1) / CGFloat(3).squareRoot()
        let dir = vec3(a, a, a)
        expectClose(
            try TSLTestGPU.vector3(equirectDirection(equirectUV(dir))),
            SIMD3<Double>(a, a, a),
            1e-4,
        )
        let uvCoord = vec2(0.3, 0.4)
        expectClose(
            try TSLTestGPU.vector2(equirectUV(equirectDirection(uvCoord))),
            SIMD2<Double>(0.3, 0.4),
            1e-4,
        )
    }

    @Test("equirectUV and equirectDirection handle the poles")
    func equirectPoles() throws {
        let pole = vec3(0, 1, 0).toVar()
        let southPole = vec3(0, -1, 0).toVar()

        expectClose(try TSLTestGPU.float(equirectUV(pole).y), 1, 1e-5)
        expectClose(try TSLTestGPU.float(equirectUV(pole).x), 0.5, 1e-5)
        expectClose(try TSLTestGPU.float(equirectUV(southPole).y), 0, 1e-5)
        expectClose(
            try TSLTestGPU.vector3(equirectDirection(equirectUV(pole))),
            SIMD3<Double>(0, 1, 0),
            1e-4,
        )
    }

    @Test("spritesheetUV maps a frame index to its sub-rectangle")
    func spritesheetUVValues() throws {
        func expected(width: CGFloat, height: CGFloat, u: CGFloat, v: CGFloat, frame: CGFloat) -> SIMD2<Double> {
            let area = width * height
            let wrapped = frame.truncatingRemainder(dividingBy: area)
            let positive = wrapped < 0 ? wrapped + area : wrapped
            let frameNum = positive.rounded(.down)
            let column = frameNum.truncatingRemainder(dividingBy: width)
            let row = height - Foundation.ceil((frameNum + 1) / width)
            return SIMD2((u + column) / width, (v + row) / height)
        }

        let cases: [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (6, 6, 0, 0, 0),
            (6, 6, 0, 0, 5),
            (6, 6, 0, 0, 6),
            (2, 2, 0.5, 0.5, 0),
            (6, 6, 0, 0, 36),
        ]
        for (width, height, u, v, frame) in cases {
            expectClose(
                try TSLTestGPU.vector2(
                    spritesheetUV(vec2(width, height), vec2(u, v), float(frame))
                ),
                expected(width: width, height: height, u: u, v: v, frame: frame),
                1e-5,
            )
        }
    }

    @Test("interleavedGradientNoise matches the Jimenez 2014 formula")
    func interleavedGradientNoiseValues() throws {
        func expected(_ x: CGFloat, _ y: CGFloat) -> CGFloat {
            let inner = (x * 0.06711056 + y * 0.00583715)
            let dotFloor = inner - Foundation.floor(inner)
            let scaled = 52.9829189 * dotFloor
            return scaled - Foundation.floor(scaled)
        }

        expectClose(
            try TSLTestGPU.float(interleavedGradientNoise(vec2(0, 0))),
            expected(0, 0),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(interleavedGradientNoise(vec2(1, 1))),
            expected(1, 1),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(interleavedGradientNoise(vec2(12.9, 47.3))),
            expected(12.9, 47.3),
            1e-3,
        )
        expectClose(
            try TSLTestGPU.float(interleavedGradientNoise(vec2(3.7, 8.2))),
            try TSLTestGPU.float(interleavedGradientNoise(vec2(3.7, 8.2))),
            1e-6,
        )
    }

    @Test("vogelDiskSample matches the golden-angle disk-sampling formula")
    func vogelDiskSampleValues() throws {
        func expected(index: CGFloat, count: CGFloat, phi: CGFloat) -> SIMD2<Double> {
            let goldenAngle: CGFloat = 2.399963229728653
            let r = ((index + 0.5) / count).squareRoot()
            let theta = index * goldenAngle + phi
            return SIMD2(Foundation.cos(theta) * r, Foundation.sin(theta) * r)
        }

        expectClose(
            try TSLTestGPU.vector2(vogelDiskSample(int(0), int(8), float(0))),
            expected(index: 0, count: 8, phi: 0),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector2(vogelDiskSample(int(3), int(8), float(0.5))),
            expected(index: 3, count: 8, phi: 0.5),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector2(vogelDiskSample(int(11), int(12), float(2.1))),
            expected(index: 11, count: 12, phi: 2.1),
            1e-4,
        )

        for index in [0, 4, 7] {
            let sample = vogelDiskSample(int(index), int(8), float(1.3))
            let lengthValue = try TSLTestGPU.float(dot(sample, sample).sqrt())
            #expect(lengthValue <= 1.0001)
        }
    }

    @Test("getScreenPosition matches the clip-space projection formula")
    func screenPositionValues() throws {
        let identity = mat4()
        func expected(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1) -> SIMD2<Double> {
            SIMD2((x / w) * 0.5 + 0.5, 1 - ((y / w) * 0.5 + 0.5))
        }

        expectClose(
            try TSLTestGPU.vector2(getScreenPosition(vec3(0, 0, -5), identity)),
            expected(0, 0),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector2(getScreenPosition(vec3(0.4, -0.6, -5), identity)),
            expected(0.4, -0.6),
            1e-5,
        )
    }

    @Test("getScreenPositionFromClip matches the clip-space projection formula")
    func screenPositionFromClipValues() throws {
        func expected(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat) -> SIMD2<Double> {
            SIMD2((x / w) * 0.5 + 0.5, 1 - ((y / w) * 0.5 + 0.5))
        }

        expectClose(
            try TSLTestGPU.vector2(getScreenPositionFromClip(vec4(0, 0, 1, 3))),
            expected(0, 0, 3),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector2(getScreenPositionFromClip(vec4(1, 2, 3, 4))),
            expected(1, 2, 4),
            1e-5,
        )
    }
}
