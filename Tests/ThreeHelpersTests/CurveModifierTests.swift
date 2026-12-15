import CoreGraphics
import Testing
import ThreeCore
import ThreeCurves
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CurveModifier")
struct CurveModifierTests {
    @Test("Flows meshes and instances along curves")
    func flow() {
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        let flow = Flow(mesh: mesh, numberOfCurves: 2)
        #expect(flow.curveArray.count == 2)
        #expect(flow.curveLengthArray == [0, 0])
        #expect(flow.object3D !== mesh)
        let curve = LineCurve3(Vector3(0, 0, 0), Vector3(10, 0, 0))
        flow.updateCurve(0, curve: curve)
        #expect(flow.curveArray[0] === curve)
        #expect(flow.curveLengthArray[0] == 10)
        flow.moveAlongCurve(0.25)
        #expect((flow.uniforms["pathOffset"]?.value as? CGFloat) == 0.25)

        let instanced = InstancedFlow(
            count: 3,
            curveCount: 2,
            geometry: BoxGeometry(1, 1, 1),
            material: MeshBasicMaterial(),
        )
        #expect(instanced.count == 3)
        #expect(instanced.offsets == [0, 0, 0])
        #expect(instanced.whichCurve == [0, 0, 0])
        instanced.updateCurve(1, curve: LineCurve3(Vector3(0, 0, 0), Vector3(5, 0, 0)))
        instanced.setCurve(0, curveNo: 1)
        #expect(instanced.whichCurve[0] == 1)
        instanced.moveIndividualAlongCurve(0, offset: 0.5)
        #expect(instanced.offsets[0] == 0.5)
        instanced.setCurve(2, curveNo: 5)
        #expect(instanced.whichCurve[2] == 5)
        instanced.setCurve(0, curveNo: -1)
        #expect(instanced.whichCurve[0] == -1)
    }
}
