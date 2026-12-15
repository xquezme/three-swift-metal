import Testing
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("MD2Character")
struct MD2CharacterTests {
    @Test("Controls character meshes, skins, weapons, and animation")
    func character() {
        let character = MD2Character()
        #expect(character.scale == 1)
        #expect(character.animationFPS == 6)
        #expect(character.root.children.isEmpty)
        let body = Mesh(BoxGeometry(1, 1, 1), MeshLambertMaterial())
        character.root.add(body)
        character.meshBody = body
        character.skinsBody = [Texture(), Texture()]
        character.mixer = AnimationMixer(body)
        character.setPlaybackRate(2)
        #expect(character.mixer?.timeScale == 0.5)
        character.setPlaybackRate(0)
        #expect(character.mixer?.timeScale == 0)
        character.setSkin(1)
        #expect((body.material as? MeshLambertMaterial)?.map === character.skinsBody[1])
        let weapon = Mesh(BoxGeometry(1, 1, 1), MeshLambertMaterial())
        weapon.visible = false
        character.weapons = [weapon]
        character.setWeapon(0)
        #expect(weapon.visible)
        #expect(character.meshWeapon === weapon)
        character.setWeapon(4)
        character.setAnimation("run")
        #expect(character.activeAnimationClipName == "run")
        #expect(character.activeClipName == "run")
        character.syncWeaponAnimation()
        character.update(0.1)
        character.setWireframe(true)
        var completed = false
        character.onLoadComplete = { completed = true }
        character.onLoadComplete?()
        #expect(completed)
        let config = MD2Character.Config(
            baseUrl: "http://example.com/",
            body: "body.md2",
            skins: ["skin.jpg"],
            weapons: [.init(file: "gun.md2", skin: "gun.jpg")],
        )
        #expect(config.body == "body.md2")
    }
}
