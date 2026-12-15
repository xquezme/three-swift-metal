import Foundation
import Testing

@testable import ThreeMath

private struct MockCamera: CameraMatrixSource {
    var matrixWorldInverse = Matrix4()
    var projectionMatrix = Matrix4()
    var projectionMatrixInverse = Matrix4()
    var matrixWorld = Matrix4()
    var coordinateSystem: CoordinateSystem = WebGLCoordinateSystem
    var reversedDepth = false
}

private struct MockArrayCamera: ArrayCameraSource {
    var cameraSources: [any CameraMatrixSource]
}

private struct MockFrustumArrayObject: Object3DBoundsSource {
    var matrixWorld = Matrix4()
    var boundsBoundingSphere: Sphere?
}

private struct MockFrustumArraySprite: SpriteFrustumSource {
    var center = Vector2(0.5, 0.5)
    var matrixWorld = Matrix4()
}

@Suite("FrustumArray")
struct FrustumArrayTests {
    @Test("Instancing")
    func instancing() {
        let frustumArray = FrustumArray()
        #expect(frustumArray.coordinateSystem == WebGLCoordinateSystem)
        #expect(frustumArray.getFrustum(0) == nil)
    }

    @Test("setFromArrayCamera")
    func setFromArrayCamera() {
        var leftProjection = Matrix4()
        leftProjection.makeOrthographic(-1, 1, 1, -1, 1, 100)
        var rightProjection = Matrix4()
        rightProjection.makeOrthographic(9, 11, 1, -1, 1, 100)

        let cameraArray = MockArrayCamera(cameraSources: [
            MockCamera(
                projectionMatrix: leftProjection,
                projectionMatrixInverse: withValue(leftProjection) { $0.invert() },
            ),
            MockCamera(
                projectionMatrix: rightProjection,
                projectionMatrixInverse: withValue(rightProjection) { $0.invert() },
            ),
        ])

        var frustumArray = FrustumArray()
        frustumArray.setFromArrayCamera(cameraArray)

        #expect(frustumArray.getFrustum(0) != nil)
        #expect(frustumArray.getFrustum(1) != nil)
        #expect(frustumArray.getFrustum(2) == nil)

        #expect(frustumArray.containsPoint(Vector3(0, 0, -50)))
        #expect(frustumArray.containsPoint(Vector3(10, 0, -50)))
        #expect(!frustumArray.containsPoint(Vector3(5, 0, -50)))

        #expect(frustumArray.intersectsSphere(Sphere(Vector3(10, 0, -50), 0.5)))
        #expect(!frustumArray.intersectsSphere(Sphere(Vector3(5, 0, -50), 0.5)))

        #expect(frustumArray.intersectsBox(Box3(Vector3(9, -1, -51), Vector3(11, 1, -49))))
        #expect(!frustumArray.intersectsBox(Box3(Vector3(4, -1, -51), Vector3(6, 1, -49))))

        let object = MockFrustumArrayObject(boundsBoundingSphere: Sphere(Vector3(10, 0, -50), 0.5))
        #expect(frustumArray.intersectsObject(object))
        let hiddenObject = MockFrustumArrayObject(boundsBoundingSphere: Sphere(Vector3(5, 0, -50), 0.5))
        #expect(!frustumArray.intersectsObject(hiddenObject))

        var sprite = MockFrustumArraySprite()
        sprite.matrixWorld.makeTranslation(10, 0, -50)
        #expect(frustumArray.intersectsSprite(sprite))
        var hiddenSprite = MockFrustumArraySprite()
        hiddenSprite.matrixWorld.makeTranslation(5, 0, -50)
        #expect(!frustumArray.intersectsSprite(hiddenSprite))
    }

    @Test("copy/clone")
    func copyClone() {
        var projection = Matrix4()
        projection.makeOrthographic(-1, 1, 1, -1, 1, 100)
        let camera = MockCamera(
            projectionMatrix: projection,
            projectionMatrixInverse: withValue(projection) { $0.invert() },
        )
        let cameraArray = MockArrayCamera(cameraSources: [camera])

        var original = FrustumArray()
        original.coordinateSystem = WebGPUCoordinateSystem
        original.setFromArrayCamera(cameraArray)

        let clone = original.clone()
        #expect(clone == original)
        #expect(clone.coordinateSystem == WebGPUCoordinateSystem)

        var copied = FrustumArray()
        copied.copy(original)
        #expect(copied == original)
        #expect(copied.containsPoint(Vector3(0, 0, -50)))
    }

    @Test("reuses pooled frustums")
    func reusesPooledFrustums() {
        var projection = Matrix4()
        projection.makeOrthographic(-1, 1, 1, -1, 1, 100)
        let camera = MockCamera(
            projectionMatrix: projection,
            projectionMatrixInverse: withValue(projection) { $0.invert() },
        )
        let twoCameras = MockArrayCamera(cameraSources: [camera, camera])
        let oneCamera = MockArrayCamera(cameraSources: [camera])

        var frustumArray = FrustumArray()
        frustumArray.setFromArrayCamera(twoCameras)
        #expect(frustumArray.getFrustum(1) != nil)

        frustumArray.setFromArrayCamera(oneCamera)
        #expect(!frustumArray.intersectsSphere(Sphere(Vector3(5, 5, -50), 0.1)))
        #expect(frustumArray.getFrustum(1) != nil)
        #expect(frustumArray.containsPoint(Vector3(0, 0, -50)))
    }
}
