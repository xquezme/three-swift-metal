import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("MD2CharacterComplex")
struct MD2CharacterComplexTests {
    @Test("Updates complex character movement and animation state")
    func character() {
        let character = MD2CharacterComplex()
        #expect(character.scale == 1)
        #expect(character.animationFPS == 6)
        #expect(character.transitionFrames == 15)
        #expect(character.maxSpeed == 275 && character.maxReverseSpeed == -275)
        #expect(character.controls?.moveForward == false)
        let body = Mesh(BoxGeometry(1, 1, 1), MeshLambertMaterial())
        character.root.add(body)
        character.meshBody = body
        character.meshes = [body]
        character.weapons = [Mesh(BoxGeometry(1, 1, 1), MeshLambertMaterial())]
        character.weapons[0].visible = false
        character.setWeapon(0)
        #expect(character.weapons[0].visible)
        character.setAnimation("walk")
        #expect(character.activeAnimation == "walk")
        #expect(character.blendCounter == 15)
        character.update(0.1)
        character.enableShadows(true)
        #expect(body.castShadow)
        character.setVisible(false)
        #expect(!character.root.visible)
        character.setPlaybackRate(2)
        #expect(character.animationFPS == 12)
        character.setSkin(0)
        #expect(character.currentSkin == 0)
        character.controls?.moveForward = true
        character.updateMovementModel(1)
        #expect(character.speed == 275)
        character.controls?.crouch = true
        character.controls?.moveForward = false
        character.controls?.moveBackward = true
        character.updateMovementModel(1)
        #expect(character.maxSpeed == character.crouchSpeed)
        character.updateBehaviors()
        let shared = MD2CharacterComplex()
        shared.shareParts(character)
        #expect(shared.meshBody === character.meshBody)
        #expect(shared.walkSpeed == character.walkSpeed)
        let config = MD2CharacterComplex.Config(baseUrl: "http://x/", body: "b.md2", skins: ["s.jpg"])
        #expect(config.body == "b.md2")
    }
}
