import CoreGraphics
import Testing
import ThreeNodes

/// Tests TSL rotation helpers.
@MainActor
@Suite("TSLRotate")
struct TSLRotateTests {
    @Test("rotate on a 2D position by known angles")
    func rotate2D() throws {
        expectClose(
            try TSLTestGPU.vector2(rotate(vec2(1, 0), float(CGFloat.pi / 2))),
            SIMD2<Double>(0, 1),
            1e-4,
        )
        expectClose(
            try TSLTestGPU.vector2(rotate(vec2(3, -2), float(CGFloat.pi * 2))),
            SIMD2<Double>(3, -2),
            1e-3,
        )
        expectClose(
            try TSLTestGPU.vector2(rotate(vec2(5, 7), float(0))),
            SIMD2<Double>(5, 7),
            1e-5,
        )
    }

    @Test("rotate on a 3D position about the Z axis matches the 2D case")
    func rotate3DZ() throws {
        expectClose(
            try TSLTestGPU.vector3(rotate(vec3(1, 0, 5), vec3(0, 0, CGFloat.pi / 2))),
            SIMD3<Double>(0, 1, 5),
            1e-4,
        )
    }

    @Test("rotate on a 3D position about the X axis only matches the 2D case")
    func rotate3DX() throws {
        expectClose(
            try TSLTestGPU.vector3(rotate(vec3(5, 1, 0), vec3(CGFloat.pi / 2, 0, 0))),
            SIMD3<Double>(5, 0, 1),
            1e-4,
        )
    }

    @Test("rotate on a 3D position about the Y axis only matches the 2D case")
    func rotate3DY() throws {
        expectClose(
            try TSLTestGPU.vector3(rotate(vec3(1, 5, 0), vec3(0, CGFloat.pi / 2, 0))),
            SIMD3<Double>(0, 5, -1),
            1e-4,
        )
    }

    @Test("rotate default order is XYZ")
    func rotateDefaultOrder() throws {
        let position = vec3(1, 0, 0)
        let rotation = vec3(CGFloat.pi / 2, CGFloat.pi / 4, 0)
        expectClose(
            try TSLTestGPU.vector3(rotate(position, rotation)),
            try TSLTestGPU.vector3(rotate(position, rotation, "XYZ")),
            1e-5,
        )
    }

    @Test("rotate with order XYZ applies Rx*Ry*Rz")
    func rotateOrderXYZ() throws {
        let halfSqrt = CGFloat(1) / CGFloat(2).squareRoot()
        expectClose(
            try TSLTestGPU.vector3(rotate(vec3(1, 0, 0), vec3(CGFloat.pi / 2, CGFloat.pi / 4, 0), "XYZ")),
            SIMD3<Double>(halfSqrt, halfSqrt, 0),
            1e-4,
        )
    }

    @Test("rotate with order YXZ applies Ry*Rx*Rz")
    func rotateOrderYXZ() throws {
        let halfSqrt = CGFloat(1) / CGFloat(2).squareRoot()
        expectClose(
            try TSLTestGPU.vector3(rotate(vec3(1, 0, 0), vec3(CGFloat.pi / 2, CGFloat.pi / 4, 0), "YXZ")),
            SIMD3<Double>(halfSqrt, 0, -halfSqrt),
            1e-4,
        )
    }

    @Test("rotate zero rotation is identity for non-default orders")
    func rotateZeroOrders() throws {
        let value = vec3(3, -2, 7)
        expectClose(
            try TSLTestGPU.vector3(rotate(value, vec3(0, 0, 0), "YXZ")),
            SIMD3<Double>(3, -2, 7),
            1e-5,
        )
        expectClose(
            try TSLTestGPU.vector3(rotate(value, vec3(0, 0, 0), "ZYX")),
            SIMD3<Double>(3, -2, 7),
            1e-5,
        )
    }
}
