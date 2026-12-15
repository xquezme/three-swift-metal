import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// Represents the frustum of a cascaded shadow map instance.
///
/// ```js
/// const frustum = new CSMFrustum( { projectionMatrix: projection, maxFar: 1000 } );
/// const cascades = [];
/// frustum.split( [ 0.1, 0.3, 0.6, 1.0 ], cascades );
/// ```
///
/// ```swift
/// let frustum = CSMFrustum(data: .init(projectionMatrix: projection, maxFar: 1000))
/// var cascades = [CSMFrustum]()
/// frustum.split([0.1, 0.3, 0.6, 1.0], target: &cascades)
/// ```
@MainActor
public final class CSMFrustum {
    @ThreeMemberwiseInit
    public struct Data {
        @ThreeInit(default: false)
        public var webGL: Bool
        @ThreeInit(default: false)
        public var reversedDepth: Bool
        @ThreeInit(default: nil)
        public var projectionMatrix: Matrix4?
        @ThreeInit(default: 10000)
        public var maxFar: CGFloat
    }

    public var zNear: CGFloat
    public var zFar: CGFloat
    public var vertices: (near: [Vector3], far: [Vector3])

    public init(data: Data = Data()) {
        zNear = data.webGL ? -1 : 0
        zFar = 1
        vertices = (
            near: [Vector3(), Vector3(), Vector3(), Vector3()],
            far: [Vector3(), Vector3(), Vector3(), Vector3()],
        )
        if let projectionMatrix = data.projectionMatrix {
            _ = setFromProjectionMatrix(projectionMatrix, maxFar: data.maxFar)
        }
        if data.reversedDepth {
            zNear = 1
            zFar = 0
        }
    }

    @discardableResult
    public func setFromProjectionMatrix(
        _ projectionMatrix: Matrix4,
        maxFar: CGFloat,
    ) -> (near: [Vector3], far: [Vector3]) {
        let nearZ = zNear
        let farZ = zFar
        let isOrthographic = projectionMatrix.elements[2 * 4 + 3] == 0
        var inverseProjectionMatrix = projectionMatrix
        inverseProjectionMatrix.invert()
        vertices.near[0].set(1, 1, nearZ)
        vertices.near[1].set(1, -1, nearZ)
        vertices.near[2].set(-1, -1, nearZ)
        vertices.near[3].set(-1, 1, nearZ)
        for index in 0..<4 {
            vertices.near[index].applyMatrix4(inverseProjectionMatrix)
        }
        vertices.far[0].set(1, 1, farZ)
        vertices.far[1].set(1, -1, farZ)
        vertices.far[2].set(-1, -1, farZ)
        vertices.far[3].set(-1, 1, farZ)
        for index in 0..<4 {
            vertices.far[index].applyMatrix4(inverseProjectionMatrix)
            let absZ = abs(vertices.far[index].z)
            let scale = min(maxFar / absZ, 1.0)
            if isOrthographic {
                vertices.far[index].z *= scale
            } else {
                vertices.far[index].multiplyScalar(scale)
            }
        }
        return vertices
    }

    public func split(_ breaks: [CGFloat], target: inout [CSMFrustum]) {
        while breaks.count > target.count {
            target.append(CSMFrustum())
        }
        if target.count > breaks.count {
            target.removeLast(target.count - breaks.count)
        }
        let near = vertices.near[0].z
        let far = vertices.far[0].z
        for index in 0..<breaks.count {
            let cascade = target[index]
            if index == 0 {
                for vertexIndex in 0..<4 {
                    cascade.vertices.near[vertexIndex].copy(vertices.near[vertexIndex])
                }
            } else {
                let alpha = (breaks[index - 1] * far - near) / (far - near)
                for vertexIndex in 0..<4 {
                    cascade.vertices.near[vertexIndex].lerpVectors(
                        vertices.near[vertexIndex],
                        vertices.far[vertexIndex],
                        alpha,
                    )
                }
            }
            if index == breaks.count - 1 {
                for vertexIndex in 0..<4 {
                    cascade.vertices.far[vertexIndex].copy(vertices.far[vertexIndex])
                }
            } else {
                let alpha = (breaks[index] * far - near) / (far - near)
                for vertexIndex in 0..<4 {
                    cascade.vertices.far[vertexIndex].lerpVectors(
                        vertices.near[vertexIndex],
                        vertices.far[vertexIndex],
                        alpha,
                    )
                }
            }
        }
    }

    public func toSpace(_ cameraMatrix: Matrix4, target: CSMFrustum) {
        for index in 0..<4 {
            target.vertices.near[index].copy(vertices.near[index])
            target.vertices.near[index].applyMatrix4(cameraMatrix)
            target.vertices.far[index].copy(vertices.far[index])
            target.vertices.far[index].applyMatrix4(cameraMatrix)
        }
    }
}
