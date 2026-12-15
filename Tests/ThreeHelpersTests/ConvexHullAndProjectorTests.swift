import CoreGraphics
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Convex hull types and projector")
struct ConvexHullAndProjectorTests {
    @Test("Builds vertex lists and linked half-edge faces")
    func convexTypes() {
        let a = VertexNode(point: Vector3(0, 0, 0))
        let b = VertexNode(point: Vector3(1, 0, 0))
        let c = VertexNode(point: Vector3(0, 1, 0))
        let d = VertexNode(point: Vector3(-1, 0, 0))
        let list = VertexList()
        #expect(list.isEmpty())
        list.append(a)
        list.append(b)
        list.append(c)
        #expect(!list.isEmpty() && list.first() === a && list.last() === c)
        list.insertBefore(b, d)
        #expect(a.next === d && d.next === b && d.prev === a)
        list.remove(d)
        #expect(a.next === b && b.prev === a)
        list.insertAfter(b, d)
        #expect(b.next === d && d.prev === b)
        list.removeSubList(d, d)
        #expect(b.next === c)
        list.clear()
        #expect(list.isEmpty())

        let face = Face.create(a, b, c)
        #expect(face.area > 0)
        #expect(abs(face.normal.z - 1) < 0.001)
        #expect(face.distanceToPoint(Vector3(0.2, 0.2, 2)) == 2)
        #expect(face.getEdge(0)?.head() === a)
        #expect(face.getEdge(1)?.head() === b)
        #expect(face.getEdge(2)?.head() === c)
        #expect(face.getEdge(0)?.length() == 1)
        #expect(face.getEdge(0)?.lengthSquared() == 1)
        let twin = HalfEdge(vertex: c, face: face)
        face.getEdge(0)?.setTwin(twin)
        #expect(face.getEdge(0)?.twin === twin && twin.twin === face.getEdge(0))

        let chain1 = VertexNode(point: Vector3(3, 0, 0))
        let chain2 = VertexNode(point: Vector3(4, 0, 0))
        chain1.next = chain2
        list.appendChain(chain1)
        #expect(list.first() === chain1 && list.last() === chain2)
    }

    @Test("Projects meshes, lines, sprites, and lights")
    func projector() {
        let scene = Scene()
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        camera.lookAt(Vector3(0, 0, 0))
        let material = MeshBasicMaterial()
        material.color.setHex(0xff0000)
        let cube = Mesh(BoxGeometry(1, 1, 1), material)
        scene.add(cube)
        let lineGeometry = BufferGeometry()
        lineGeometry.setFromPoints([Vector3(0, 0, 0), Vector3(1, 0, 0)])
        let line = Line(lineGeometry, LineBasicMaterial())
        scene.add(line)
        let sprite = Sprite(SpriteMaterial())
        scene.add(sprite)
        let light = AmbientLight(0xffffff, 1)
        scene.add(light)
        let hidden = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        hidden.visible = false
        scene.add(hidden)

        let projector = Projector()
        let data = projector.projectScene(scene, camera, true, true)
        #expect(data.lights.count == 1)
        #expect(data.objects.count == 1)
        #expect(data.objects.first?.projection == "perspective")
        #expect(data.objects.first?.object === cube)
        let faces = data.elements.compactMap { $0 as? RenderableFace }
        #expect(faces.count == 12)
        #expect(faces.first?.color.r == 1)
        #expect(faces.first?.material === material)
        let lineElements = data.elements.compactMap { $0 as? RenderableLine }
        #expect(lineElements.count >= 1)
        let sprites = data.elements.compactMap { $0 as? RenderableSprite }
        #expect(sprites.count == 1)
        #expect(sprites.first?.material is SpriteMaterial)
        for i in 1..<data.elements.count {
            #expect(
                projector.elementZForTest(data.elements[i - 1]) <= projector.elementZForTest(data.elements[i]) + 0.0001
            )
        }
    }
}

extension Projector {
    @MainActor
    func elementZForTest(_ element: Any) -> CGFloat {
        if let face = element as? RenderableFace { return face.z }
        if let line = element as? RenderableLine { return line.z }
        if let sprite = element as? RenderableSprite { return sprite.z }
        return 0
    }
}
