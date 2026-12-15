import Testing
import ThreeCore
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Projector renderables")
struct ProjectorRenderablesTests {
    @Test("Stores projected object, vertex, face, line, and sprite state")
    func renderableDefaultsAndCopy() {
        let object = RenderableObject()
        object.id = 4
        object.projection = "perspective"
        object.z = 2
        object.renderOrder = 3
        #expect(object.id == 4 && object.projection == "perspective" && object.z == 2 && object.renderOrder == 3)
        object.object = Object3D()

        let vertex = RenderableVertex()
        vertex.position.set(1, 2, 3)
        vertex.positionWorld.set(4, 5, 6)
        vertex.positionScreen.set(0.5, 0.25, 0.75, 1)
        vertex.visible = false
        let copy = RenderableVertex()
        copy.copy(vertex)
        #expect(copy.positionWorld == vertex.positionWorld)
        #expect(copy.positionScreen == vertex.positionScreen)
        #expect(vertex.visible == false)

        let face = RenderableFace()
        face.v1 = vertex
        face.vertexNormalsLength = 3
        face.material = MeshBasicMaterial()
        face.z = 1
        #expect(face.vertexNormalsModel.count == 3)
        #expect(face.uvs.count == 3)
        #expect(face.v1 === vertex)

        let line = RenderableLine()
        line.v1 = vertex
        line.vertexColors[0] = Color(0xff0000)
        #expect(line.v1 === vertex)
        #expect(line.vertexColors.count == 2)

        let sprite = RenderableSprite()
        sprite.rotation = 0.5
        sprite.scale.set(2, 3)
        sprite.renderOrder = 7
        sprite.z = 9
        #expect(sprite.rotation == 0.5)
        #expect(sprite.scale.x == 2 && sprite.scale.y == 3)
        #expect(sprite.renderOrder == 7 && sprite.z == 9)
    }
}
