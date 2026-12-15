import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMath
import ThreeObjects

@MainActor
@Suite("XRPlanesAndEstimatedLight")
struct XRPlanesAndEstimatedLightTests {
    @Test("Turns plane updates into meshes and dispatches changes")
    func planes() {
        let planes = XRPlanes()
        var changes = 0
        planes.addEventListener("planeschanged") { _ in changes += 1 }
        var matrix = Matrix4()
        matrix.setPosition(Vector3(1, 0.5, 2))
        planes.updatePlanes([
            .init(
                id: "a",
                polygon: [Vector3(-1, 0, -2), Vector3(1, 0, -2), Vector3(1, 0, 2), Vector3(-1, 0, 2)],
                matrix: matrix,
            )
        ])
        #expect(planes.currentPlanes.count == 1)
        #expect(changes == 1)
        let mesh = planes.currentPlanes["a"]
        let box = mesh?.geometry as? BoxGeometry
        #expect(abs((box?.parameters.width ?? 0) - 2) < 1e-5)
        #expect(abs((box?.parameters.depth ?? 0) - 4) < 1e-5)
        #expect(abs((mesh?.position.x ?? 0) - 1) < 1e-5)
        #expect(abs((mesh?.position.z ?? 0) - 2) < 1e-5)
        planes.updatePlanes([
            .init(
                id: "a",
                polygon: [Vector3(-1, 0, -2), Vector3(1, 0, -2), Vector3(1, 0, 2), Vector3(-1, 0, 2)],
                matrix: matrix,
            )
        ])
        #expect(changes == 1)
        planes.updatePlanes([.init(id: "b", polygon: [Vector3(0, 0, 0), Vector3(0.5, 0, 0.5)], matrix: Matrix4())])
        #expect(planes.currentPlanes.count == 1)
        #expect(planes.currentPlanes["a"] == nil)
        #expect(planes.currentPlanes["b"] != nil)
        #expect(changes == 2)
        planes.updatePlanes([])
        #expect(planes.currentPlanes.isEmpty)
        #expect(changes == 3)
    }

    @Test("Applies XR light estimates and dispatches lifecycle events")
    func estimatedLight() {
        let light = XREstimatedLight()
        var starts = 0
        var ends = 0
        light.addEventListener("estimationstart") { _ in starts += 1 }
        light.addEventListener("estimationend") { _ in ends += 1 }
        #expect(light.lightProbe?.intensity == 0)
        #expect(light.directionalLight?.intensity == 0)
        var coefficients = [CGFloat](repeating: 0, count: 27)
        coefficients[0] = 1
        coefficients[1] = 2
        coefficients[2] = 3
        let applied = light.updateEstimate(
            sphericalHarmonics: coefficients,
            primaryLightIntensity: Vector3(2, 1, 0.5),
            primaryLightDirection: Vector3(0.3, 0.8, 0.2),
        )
        #expect(applied)
        #expect(light.lightProbe?.sh.coefficients.first?.x == 1)
        #expect(light.lightProbe?.sh.coefficients.first?.y == 2)
        #expect(light.lightProbe?.intensity == 1)
        #expect(light.directionalLight?.intensity == 2)
        #expect(abs((light.directionalLight?.color.r ?? 0) - 1) < 1e-5)
        #expect(abs((light.directionalLight?.position.y ?? 0) - 0.8) < 1e-5)
        #expect(light.estimationStarted)
        #expect(starts == 1)
        _ = light.updateEstimate(
            sphericalHarmonics: coefficients,
            primaryLightIntensity: Vector3(1, 1, 1),
            primaryLightDirection: Vector3(),
        )
        #expect(starts == 1)
        #expect(
            !light.updateEstimate(
                sphericalHarmonics: [1, 2],
                primaryLightIntensity: Vector3(),
                primaryLightDirection: Vector3(),
            )
        )
        light.endEstimation()
        #expect(ends == 1)
        #expect(!light.estimationStarted)
        light.dispose()
        #expect(light.lightProbe == nil)
        #expect(light.directionalLight == nil)
    }
}
