import CoreGraphics
import Foundation
import Testing
import ThreeNodes

/// Tests TSL depth conversion calculations.
@MainActor
@Suite("TSLDepthConversion")
struct TSLDepthConversionTests {
    @Test("orthographic viewZ <-> depth conversion matches its formula and round trips")
    func orthographicDepth() throws {
        let near: CGFloat = 1
        let far: CGFloat = 100
        let viewZ: CGFloat = -25

        let expectedDepth = (viewZ + near) / (near - far)
        let depth = viewZToOrthographicDepth(float(viewZ), float(near), float(far))
        expectClose(try TSLTestGPU.float(depth), expectedDepth, 1e-5)

        let expectedViewZ = (near - far) * expectedDepth - near
        expectClose(
            try TSLTestGPU.float(orthographicDepthToViewZ(float(expectedDepth), float(near), float(far))),
            expectedViewZ,
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(orthographicDepthToViewZ(depth, float(near), float(far))),
            viewZ,
            1e-3,
        )
    }

    @Test("reversed-orthographic viewZ to depth matches its formula")
    func reversedOrthographicDepth() throws {
        let near: CGFloat = 1
        let far: CGFloat = 100
        let viewZ: CGFloat = -25
        let expected = (viewZ + far) / (far - near)
        expectClose(
            try TSLTestGPU.float(viewZToReversedOrthographicDepth(float(viewZ), float(near), float(far))),
            expected,
            1e-5,
        )
        expectClose(
            try TSLTestGPU.float(viewZToReversedOrthographicDepth(float(-near), float(near), float(far))),
            1,
            1e-5,
        )
        expectClose(
            try TSLTestGPU.float(viewZToReversedOrthographicDepth(float(-far), float(near), float(far))),
            0,
            1e-5,
        )
    }

    @Test("perspective viewZ <-> depth conversion matches its formula and round trips")
    func perspectiveDepth() throws {
        let near: CGFloat = 1
        let far: CGFloat = 100
        let viewZ: CGFloat = -25

        let expectedDepth = ((near + viewZ) * far) / ((far - near) * viewZ)
        let depth = viewZToPerspectiveDepth(float(viewZ), float(near), float(far))
        expectClose(try TSLTestGPU.float(depth), expectedDepth, 1e-5)

        let expectedViewZ = (near * far) / ((far - near) * expectedDepth - far)
        expectClose(
            try TSLTestGPU.float(perspectiveDepthToViewZ(float(expectedDepth), float(near), float(far))),
            expectedViewZ,
            1e-3,
        )
        expectClose(
            try TSLTestGPU.float(perspectiveDepthToViewZ(depth, float(near), float(far))),
            viewZ,
            1e-3,
        )
    }

    @Test("reversed-perspective viewZ to depth matches its formula")
    func reversedPerspectiveDepth() throws {
        let near: CGFloat = 1
        let far: CGFloat = 100
        let viewZ: CGFloat = -25
        let expected = (near * (viewZ + far)) / (viewZ * (near - far))
        expectClose(
            try TSLTestGPU.float(viewZToReversedPerspectiveDepth(float(viewZ), float(near), float(far))),
            expected,
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(viewZToReversedPerspectiveDepth(float(-near), float(near), float(far))),
            1,
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(viewZToReversedPerspectiveDepth(float(-far), float(near), float(far))),
            0,
            1e-4,
        )
    }

    @Test("logarithmic viewZ <-> depth conversion matches its formula and round trips")
    func logarithmicDepth() throws {
        let near: CGFloat = 0.1
        let far: CGFloat = 1000
        let viewZ: CGFloat = -25

        let expectedDepth = Foundation.log2(-viewZ / near) / Foundation.log2(far / near)
        let depth = viewZToLogarithmicDepth(float(viewZ), float(near), float(far))
        expectClose(try TSLTestGPU.float(depth), expectedDepth, 1e-4)

        let expectedViewZ = -(near * Foundation.exp(expectedDepth * Foundation.log(far / near)))
        expectClose(
            try TSLTestGPU.float(logarithmicDepthToViewZ(float(expectedDepth), float(near), float(far))),
            expectedViewZ,
            1e-2,
        )
        expectClose(
            try TSLTestGPU.float(logarithmicDepthToViewZ(depth, float(near), float(far))),
            viewZ,
            1e-2,
        )
        expectClose(
            try TSLTestGPU.float(viewZToLogarithmicDepth(float(-near), float(near), float(far))),
            0,
            1e-4,
        )
        expectClose(
            try TSLTestGPU.float(viewZToLogarithmicDepth(float(-far), float(near), float(far))),
            1,
            1e-4,
        )
    }
}
