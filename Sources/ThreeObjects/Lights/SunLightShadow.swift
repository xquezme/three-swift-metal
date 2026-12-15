import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath

/// Two-cascade shadow configuration with an atlas layout for `SunLight`.
///
/// ```js
/// const shadow = new SunLightShadow();
/// shadow.updateMatrices( light, viewCamera );
/// ```
///
/// ```swift
/// let shadow = SunLightShadow()
/// shadow.updateMatrices(light: sun, viewCamera: camera)
/// ```
@MainActor
public final class SunLightShadow: DirectionalLightShadow {
    public let isSunLightShadow = true
    public static let cascadeCount = 2
    public static let cascadeFade: CGFloat = 0.1

    public private(set) var cameras: [OrthographicCamera] = []
    public private(set) var matrices: [Matrix4] = []
    public private(set) var frustums: [Frustum] = []
    public private(set) var cascadeSplits: [CGFloat] = [0, 0, 0]
    public private(set) var cascadeData: [Vector4] = []
    public private(set) var viewports: [Vector4] = []
    private let frameExtents = Vector2(2, 1)

    private static var lightOrientationMatrix = Matrix4()
    private static var viewToLightMatrix = Matrix4()
    private static var lightDirection = Vector3()
    private static var up = Vector3()
    private static var center = Vector3()
    private static var nearCorners = [Vector3(), Vector3(), Vector3(), Vector3()]
    private static var farCorners = [Vector3(), Vector3(), Vector3(), Vector3()]
    private static var cascadeCorners = (0..<8).map { _ in Vector3() }

    public required init() {
        super.init()
        mapSize.set(1024, 1024)
        for _ in 0..<Self.cascadeCount {
            cameras.append(OrthographicCamera())
            matrices.append(Matrix4())
            frustums.append(Frustum())
            cascadeData.append(Vector4())
            viewports.append(Vector4())
        }
    }

    public override func getCamera(_ viewportIndex: Int = 0) -> Camera {
        let index = max(0, min(cameras.count - 1, viewportIndex))
        return cameras[index]
    }

    public func getMatrix(_ cascadeIndex: Int = 0) -> Matrix4 {
        let index = max(0, min(matrices.count - 1, cascadeIndex))
        return matrices[index]
    }

    public func getFrustum(_ cascadeIndex: Int = 0) -> Frustum {
        let index = max(0, min(frustums.count - 1, cascadeIndex))
        return frustums[index]
    }

    public override func getViewportCount() -> Int { Self.cascadeCount }

    public override func getFrameExtents() -> Vector2 { frameExtents }

    public override func getViewport(_ viewportIndex: Int) -> Vector4? {
        guard viewportIndex >= 0, viewportIndex < viewports.count else { return nil }
        return viewports[viewportIndex]
    }

    public override func updateMatrices(_ light: Light) {
        super.updateMatrices(light)
    }

    /// Fits both cascade cameras to the view frustum and updates atlas viewports.
    public func updateMatrices(light: SunLight, viewCamera: Camera) {
        let insetX = min(0.25, (ceil(radius) + 1) / mapSize.x)
        let insetY = min(0.25, (ceil(radius) + 1) / mapSize.y)
        for index in 0..<Self.cascadeCount {
            viewports[index].set(CGFloat(index) + insetX, insetY, 1 - 2 * insetX, 1 - 2 * insetY)
        }
        let resolutionX = mapSize.x * (1 - 2 * insetX)
        let resolutionY = mapSize.y * (1 - 2 * insetY)
        let resolution = min(resolutionX, resolutionY)

        let shadowCamera = camera
        let cameraNear: CGFloat
        let viewFar: CGFloat
        if let perspective = viewCamera as? PerspectiveCamera {
            cameraNear = perspective.near
            viewFar = perspective.far
        } else if let orthographic = viewCamera as? OrthographicCamera {
            cameraNear = orthographic.near
            viewFar = orthographic.far
        } else {
            cameraNear = 0.1
            viewFar = 1000
        }
        let shadowNearBase: CGFloat
        if let orthographicShadow = shadowCamera as? OrthographicCamera {
            shadowNearBase = orthographicShadow.near
        } else if let perspectiveShadow = shadowCamera as? PerspectiveCamera {
            shadowNearBase = perspectiveShadow.near
            _ = perspectiveShadow
        } else {
            shadowNearBase = 0.5
        }
        let shadowFarBase: CGFloat =
            (shadowCamera as? OrthographicCamera)?.far ?? (shadowCamera as? PerspectiveCamera)?.far ?? 500
        let cameraFar = max(cameraNear + 1e-6, min(shadowFarBase, viewFar))

        cascadeSplits[0] = cameraNear
        for index in 1..<Self.cascadeCount {
            let amount = CGFloat(index) / CGFloat(Self.cascadeCount)
            let uniform = cameraNear + (cameraFar - cameraNear) * amount
            let logarithmic = cameraNear > 0 ? cameraNear * pow(cameraFar / cameraNear, amount) : uniform
            cascadeSplits[index] = (uniform + logarithmic) * 0.5
        }
        cascadeSplits[Self.cascadeCount] = cameraFar

        Self.lightDirection.setFromMatrixPosition(light.matrixWorld)
        _ = Self.lightDirection.negate()
        _ = Self.lightDirection.normalize()
        Self.up.set(0, 1, 0)
        if abs(Self.up.dot(Self.lightDirection)) > 0.99 {
            Self.up.set(0, 0, 1)
        }
        Self.center.set(0, 0, 0)
        _ = Self.lightOrientationMatrix.lookAt(Self.center, Self.lightDirection, Self.up)
        _ = Self.viewToLightMatrix.copy(Self.lightOrientationMatrix)
        _ = Self.viewToLightMatrix.transpose()
        _ = Self.viewToLightMatrix.multiply(viewCamera.matrixWorld)

        let zNear: CGFloat =
            viewCamera.reversedDepth ? 1 : (viewCamera.coordinateSystem == WebGPUCoordinateSystem ? 0 : -1)
        let inverseProjectionMatrix = viewCamera.projectionMatrixInverse
        var globalMaxZ: CGFloat = -.infinity
        for index in 0..<4 {
            let x: CGFloat = (index == 0 || index == 1) ? 1 : -1
            let y: CGFloat = (index == 0 || index == 3) ? 1 : -1
            _ = Self.nearCorners[index].set(x, y, zNear)
            _ = Self.nearCorners[index].applyMatrix4(inverseProjectionMatrix)
            _ = Self.farCorners[index].copy(Self.nearCorners[index])
            if viewCamera is PerspectiveCamera {
                _ = Self.farCorners[index].multiplyScalar(cameraFar / cameraNear)
            } else {
                Self.farCorners[index].set(Self.nearCorners[index].x, Self.nearCorners[index].y, -cameraFar)
            }
            _ = Self.nearCorners[index].applyMatrix4(Self.viewToLightMatrix)
            _ = Self.farCorners[index].applyMatrix4(Self.viewToLightMatrix)
            globalMaxZ = max(globalMaxZ, Self.nearCorners[index].z, Self.farCorners[index].z)
        }
        globalMaxZ += cameraFar
        let shadowNear = shadowNearBase

        for index in 0..<Self.cascadeCount {
            let cascadeNear = index == 0 ? cascadeSplits[0] : cascadeData[index - 1].z
            let cascadeFar = cascadeSplits[index + 1]
            let fadeStart = cascadeFar - Self.cascadeFade * (cascadeFar - cascadeSplits[index])
            cascadeData[index].set(index == 0 ? -1e10 : cascadeNear, cascadeFar, fadeStart, 0)

            let nearAlpha = (cascadeNear - cameraNear) / (cameraFar - cameraNear)
            let farAlpha = (cascadeFar - cameraNear) / (cameraFar - cameraNear)
            Self.center.set(0, 0, 0)
            for corner in 0..<4 {
                _ = Self.cascadeCorners[corner * 2].lerpVectors(
                    Self.nearCorners[corner],
                    Self.farCorners[corner],
                    nearAlpha,
                )
                _ = Self.cascadeCorners[corner * 2 + 1].lerpVectors(
                    Self.nearCorners[corner],
                    Self.farCorners[corner],
                    farAlpha,
                )
                _ = Self.center.add(Self.cascadeCorners[corner * 2])
                _ = Self.center.add(Self.cascadeCorners[corner * 2 + 1])
            }
            _ = Self.center.multiplyScalar(1 / 8)
            var radiusSq: CGFloat = 0
            var minZ: CGFloat = .infinity
            for corner in 0..<8 {
                radiusSq = max(radiusSq, Self.cascadeCorners[corner].distanceToSquared(Self.center))
                minZ = min(minZ, Self.cascadeCorners[corner].z)
            }
            var cascadeRadius = sqrt(radiusSq)
            if resolution > 1 {
                cascadeRadius /= 1 - 1 / resolution
                let texelSizeX = 2 * cascadeRadius / resolutionX
                let texelSizeY = 2 * cascadeRadius / resolutionY
                Self.center.x = (Self.center.x / texelSizeX).rounded() * texelSizeX
                Self.center.y = (Self.center.y / texelSizeY).rounded() * texelSizeY
            }
            Self.center.z = globalMaxZ + shadowNear
            _ = Self.center.applyMatrix4(Self.lightOrientationMatrix)
            let cascadeCamera = cameras[index]
            cascadeCamera.position.copy(Self.center)
            cascadeCamera.quaternion.setFromRotationMatrix(Self.lightOrientationMatrix)
            cascadeCamera.left = -cascadeRadius
            cascadeCamera.right = cascadeRadius
            cascadeCamera.top = cascadeRadius
            cascadeCamera.bottom = -cascadeRadius
            cascadeCamera.near = shadowNear
            cascadeCamera.far = globalMaxZ - minZ + 2 * shadowNear
            cascadeCamera.coordinateSystem = shadowCamera.coordinateSystem
            cascadeCamera.reversedDepth = shadowCamera.reversedDepth
            cascadeCamera.updateProjectionMatrix()
            cascadeCamera.updateMatrixWorld()
            updateCascadeMatrix(cascadeCamera, index)
        }
    }

    private func updateCascadeMatrix(_ shadowCamera: Camera, _ index: Int) {
        var projectionScreen = Matrix4()
        _ = projectionScreen.multiplyMatrices(shadowCamera.projectionMatrix, shadowCamera.matrixWorldInverse)
        frustums[index].setFromProjectionMatrix(
            projectionScreen,
            shadowCamera.coordinateSystem,
            shadowCamera.reversedDepth,
        )
        let viewport = viewports[index]
        let scaleX = viewport.z / frameExtents.x
        let scaleY = viewport.w / frameExtents.y
        let offsetX = viewport.x / frameExtents.x
        let offsetY = viewport.y / frameExtents.y
        var matrix = Matrix4()
        if shadowCamera.coordinateSystem == WebGPUCoordinateSystem || shadowCamera.reversedDepth {
            matrix.set(
                0.5 * scaleX,
                0,
                0,
                0.5 * scaleX + offsetX,
                0,
                0.5 * scaleY,
                0,
                0.5 * scaleY + offsetY,
                0,
                0,
                1,
                0,
                0,
                0,
                0,
                1,
            )
        } else {
            matrix.set(
                0.5 * scaleX,
                0,
                0,
                0.5 * scaleX + offsetX,
                0,
                0.5 * scaleY,
                0,
                0.5 * scaleY + offsetY,
                0,
                0,
                0.5,
                0.5,
                0,
                0,
                0,
                1,
            )
        }
        _ = matrix.multiply(projectionScreen)
        _ = matrices[index].copy(matrix)
    }
}
