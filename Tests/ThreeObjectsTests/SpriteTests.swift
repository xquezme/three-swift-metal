import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Sprite")
struct SpriteTests {
    @Test("Extending")
    func extending() {
        let sprite = Sprite()
        let base: Object3D = sprite
        #expect(base === sprite)
    }

    @Test("Instancing")
    func instancing() {
        let object = Sprite()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("type")
    func type() {
        let object = Sprite()
        #expect(object.type == "Sprite")
    }

    @Test("isSprite")
    func isSprite() {
        let object = Sprite()
        #expect(object.isSprite)
    }

    @Test("defaults")
    func defaults() {
        let sprite = Sprite()
        #expect(sprite.material.rotation == 0)
        #expect(sprite.material.sizeAttenuation)
        #expect(sprite.center.equals(Vector2(0.5, 0.5)))
        #expect(sprite.count == 1)
        #expect(sprite.geometry.index != nil)
        #expect(sprite.geometry.attributes["position"] != nil)
        #expect(sprite.geometry.attributes["uv"] != nil)
        #expect(sprite.geometry.attributes["position"]?.count == 4)
        #expect(sprite.geometry.attributes["uv"]?.count == 4)
    }

    @Test("copy")
    func copy() {
        let sprite = Sprite(SpriteMaterial())
        sprite.center.set(0.25, 0.75)
        sprite.scale.set(2, 3, 1)
        let copy = sprite.clone()
        #expect(copy.material === sprite.material)
        #expect(copy.center.equals(Vector2(0.25, 0.75)))
        #expect(copy.scale.equals(Vector3(2, 3, 1)))
        #expect(copy.geometry === sprite.geometry)
    }

    @Test("raycast")
    func raycast() {
        let camera = PerspectiveCamera(50, 1, 0.1, 100)
        camera.position.set(0, 0, 5)
        camera.updateMatrixWorld()
        let sprite = Sprite(SpriteMaterial())
        sprite.updateMatrixWorld()

        let raycaster = Raycaster(Vector3(0, 0, 5), Vector3(0, 0, -1))
        raycaster.setFromCamera(Vector2(0, 0), camera)
        var intersections: [Raycaster.Intersection] = []
        _ = sprite.raycast(raycaster, &intersections)
        #expect(intersections.count == 1)
        if let hit = intersections.first {
            #expect(hit.object === sprite)
            expectClose(hit.distance, 5)
            if let uv = hit.uv {
                expectClose(uv, Vector2(0.5, 0.5), tolerance: 1e-3)
            }
        }
    }
}
