import Foundation

/// A pool of frustums used to test visibility across an array camera's sub-cameras.
///
/// ```js
/// const frustumArray = new THREE.FrustumArray();
/// frustumArray.setFromArrayCamera( cameraArray );
/// const visible = frustumArray.intersectsSphere( sphere );
/// ```
///
/// ```swift
/// var frustumArray = FrustumArray()
/// frustumArray.setFromArrayCamera(cameraArray)
/// let visible = frustumArray.intersectsSphere(sphere)
/// ```
public struct FrustumArray: Sendable, Equatable, Hashable {
    /// The coordinate system used by the cached frustums.
    public var coordinateSystem: CoordinateSystem = WebGLCoordinateSystem

    private var frustums: [Frustum] = []
    private var count: Int = 0

    public init() {}

    @discardableResult
    public mutating func setFromArrayCamera(_ cameraArray: any ArrayCameraSource) -> Self {
        let cameras = cameraArray.cameraSources
        var projectionScreenMatrix = Matrix4()

        for i in 0..<cameras.count {
            let camera = cameras[i]
            projectionScreenMatrix.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse)

            while frustums.count <= i {
                frustums.append(Frustum())
            }

            frustums[i].setFromProjectionMatrix(
                projectionScreenMatrix,
                camera.coordinateSystem,
                camera.reversedDepth,
            )
        }

        count = cameras.count
        return self
    }

    public func getFrustum(_ index: Int) -> Frustum? {
        index >= 0 && index < frustums.count ? frustums[index] : nil
    }

    public func intersectsObject(_ object: any Object3DBoundsSource) -> Bool {
        for i in 0..<count where frustums[i].intersectsObject(object) {
            return true
        }
        return false
    }

    public func intersectsSprite(_ sprite: any SpriteFrustumSource) -> Bool {
        for i in 0..<count where frustums[i].intersectsSprite(sprite) {
            return true
        }
        return false
    }

    public func intersectsSphere(_ sphere: Sphere) -> Bool {
        for i in 0..<count where frustums[i].intersectsSphere(sphere) {
            return true
        }
        return false
    }

    public func intersectsBox(_ box: Box3) -> Bool {
        for i in 0..<count where frustums[i].intersectsBox(box) {
            return true
        }
        return false
    }

    public func containsPoint(_ point: Vector3) -> Bool {
        for i in 0..<count where frustums[i].containsPoint(point) {
            return true
        }
        return false
    }

    @discardableResult
    public mutating func copy(_ source: FrustumArray) -> Self {
        coordinateSystem = source.coordinateSystem

        for i in 0..<source.count {
            while frustums.count <= i {
                frustums.append(Frustum())
            }
            frustums[i].copy(source.frustums[i])
        }

        count = source.count
        return self
    }

    public func clone() -> FrustumArray {
        var result = FrustumArray()
        result.copy(self)
        return result
    }
}
