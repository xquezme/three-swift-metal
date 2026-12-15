import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ConvexObjectBreaker")
struct ConvexObjectBreakerTests {
    @Test("Prepares and subdivides breakable objects")
    func breaker() {
        let breaker = ConvexObjectBreaker(minSizeForBreak: 1, smallDelta: 0.0001)
        #expect(breaker.minSizeForBreak == 1)
        #expect(breaker.smallDelta == 0.0001)
        #expect(breaker.segments.count == 900)
        let geometry = BoxGeometry(2, 2, 2)
        geometry.computeBoundingBox()
        let object = Mesh(geometry, MeshBasicMaterial())
        object.name = "box"
        breaker.prepareBreakableObject(
            object,
            mass: 10,
            velocity: Vector3(1, 0, 0),
            angularVelocity: Vector3(0, 1, 0),
            breakable: true,
        )
        #expect(breaker.breakableData.count == 1)
        let debris = breaker.subdivideByImpact(
            object,
            pointOfImpact: Vector3(0, 0, 0),
            normal: Vector3(1, 0, 0),
            maxRadialIterations: 2,
            maxRandomIterations: 1,
        )
        #expect(!debris.isEmpty)
        #expect(debris.first?.geometry !== geometry)
        let small = Mesh(BoxGeometry(0.5, 0.5, 0.5), MeshBasicMaterial())
        small.geometry.computeBoundingBox()
        breaker.prepareBreakableObject(
            small,
            mass: 1,
            velocity: Vector3(),
            angularVelocity: Vector3(),
            breakable: true,
        )
        #expect(
            breaker.subdivideByImpact(
                small,
                pointOfImpact: Vector3(),
                normal: Vector3(0, 1, 0),
                maxRadialIterations: 1,
                maxRandomIterations: 1,
            ).isEmpty
        )
        let plane = Plane(Vector3(0, 1, 0), 0)
        var result = ConvexObjectBreaker.CutResult()
        #expect(breaker.cutByPlane(object, plane: plane, output: &result) == 1)
        #expect(result.object1 === object)
        #expect(breaker.cutByPlane(object, plane: plane) == 1)
    }
}
