import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("ShadowMesh")
struct ShadowMeshTests {
    @Test("Creates projection material flags and state")
    func defaults() {
        let source = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        let shadow = ShadowMesh(mesh: source)
        #expect(shadow.isShadowMesh)
        #expect(shadow.geometry === source.geometry)
        #expect(!shadow.frustumCulled)
        #expect(!shadow.matrixAutoUpdate)
        let material = shadow.material as! MeshBasicMaterial
        #expect(material.transparent)
        #expect(material.opacity == 0.6)
        #expect(!material.depthWrite)
        #expect(material.stencilWrite)
        #expect(material.stencilFunc == EqualStencilFunc)
        #expect(material.stencilRef == 0)
        #expect(material.stencilZPass == IncrementStencilOp)
    }

    @Test("Projects mesh matrix onto the ground plane")
    func projection() {
        let source = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        source.position.set(0, 1, 0)
        source.updateMatrixWorld()
        let shadow = ShadowMesh(mesh: source)
        shadow.update(
            plane: Plane(Vector3(0, 1, 0), 0),
            lightPosition4D: Vector4(0, 1, 0, 1),
        )
        let elements = shadow.matrix.elements
        #expect(elements[0] == 1)
        #expect(elements[5] == 0)
        #expect(elements[10] == 1)
        #expect(elements[7] == -1)
        #expect(elements[15] == 0)
        #expect(elements[13] == 0)
    }
}
