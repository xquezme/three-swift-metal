import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// A playable MD2 character composed of a body mesh and optional weapon meshes.
///
/// ```js
/// const character = new MD2Character();
/// character.loadParts( config );
/// ```
///
/// ```swift
/// let character = MD2Character()
/// try await character.loadParts(config)
/// ```
@MainActor
public final class MD2Character {
    /// Weapon model and skin paths.
    public struct WeaponConfig: Sendable {
        public var file: String
        public var skin: String
        public init(file: String, skin: String) {
            self.file = file
            self.skin = skin
        }
    }

    /// Asset configuration for `loadParts`.
    @ThreeMemberwiseInit
    public struct Config: Sendable {
        public var baseUrl: String
        public var body: String
        public var skins: [String]
        @ThreeInit(default: [])
        public var weapons: [WeaponConfig]
    }

    public var scale: CGFloat = 1
    public var animationFPS: CGFloat = 6
    public var root = Object3D()
    public var meshBody: Mesh?
    public var meshWeapon: Mesh?
    public var skinsBody: [Texture] = []
    public var skinsWeapon: [Texture] = []
    public var weapons: [Mesh] = []
    public var activeAnimationClipName: String?
    public var activeClipName: String?
    public var mixer: AnimationMixer?
    public var onLoadComplete: (() -> Void)?
    public var loadCounter = 0
    private var textureMaterials: [ObjectIdentifier: MeshLambertMaterial] = [:]
    private var wireframeMaterials: [ObjectIdentifier: MeshLambertMaterial] = [:]

    public init() {}

    /// Loads the body, weapon models, and skin textures for a character.
    public func loadParts(_ config: Config) async throws {
        let textureLoader = TextureLoader()
        skinsBody = []
        for skin in config.skins {
            let loaded = try await textureLoader.loadAsync(config.baseUrl + skin)
            if let texture = loaded as? Texture {
                texture.name = skin
                texture.colorSpace = SRGBColorSpace
                skinsBody.append(texture)
            }
        }
        skinsWeapon = []
        for weapon in config.weapons {
            let loaded = try await textureLoader.loadAsync(config.baseUrl + weapon.skin)
            if let texture = loaded as? Texture {
                skinsWeapon.append(texture)
            }
        }
        let bodyLoader = MD2Loader()
        let geometry = try await bodyLoader.loadAsync(config.baseUrl + config.body) as! BufferGeometry
        geometry.computeBoundingBox()
        let bodyMesh = createPart(geometry: geometry, texture: skinsBody.first)
        bodyMesh.scale.set(scale, scale, scale)
        root.add(bodyMesh)
        meshBody = bodyMesh
        root.position.y = -scale * (geometry.boundingBox?.min.y ?? 0)
        activeAnimationClipName = bodyMesh.geometry.animations.first?.name
        mixer = AnimationMixer(bodyMesh)
        weapons = []
        for (index, weapon) in config.weapons.enumerated() {
            let weaponGeometry = try await MD2Loader().loadAsync(config.baseUrl + weapon.file) as! BufferGeometry
            let part = createPart(geometry: weaponGeometry, texture: skinsWeapon[safe: index])
            part.scale.set(scale, scale, scale)
            part.visible = false
            part.name = weapon.file
            root.add(part)
            weapons.append(part)
            meshWeapon = part
        }
        onLoadComplete?()
    }

    private func createPart(geometry: BufferGeometry, texture: Texture?) -> Mesh {
        let materialTexture = MeshLambertMaterial()
        materialTexture.color = Color(0xffffff)
        materialTexture.map = texture
        let materialWireframe = MeshLambertMaterial()
        materialWireframe.color = Color(0xffaa00)
        materialWireframe.wireframe = true
        let mesh = Mesh(geometry, materialTexture)
        mesh.rotation.y = -CGFloat.pi / 2
        mesh.castShadow = true
        mesh.receiveShadow = true
        textureMaterials[ObjectIdentifier(mesh)] = materialTexture
        wireframeMaterials[ObjectIdentifier(mesh)] = materialWireframe
        return mesh
    }

    public func setPlaybackRate(_ rate: CGFloat) {
        if let mixer {
            mixer.timeScale = rate != 0 ? 1 / rate : 0
        }
    }

    public func setWireframe(_ wireframeEnabled: Bool) {
        let map = wireframeEnabled ? wireframeMaterials : textureMaterials
        if let meshBody, let material = map[ObjectIdentifier(meshBody)] {
            meshBody.material = material
        }
        if let meshWeapon, let material = map[ObjectIdentifier(meshWeapon)] {
            meshWeapon.material = material
        }
    }

    public func setSkin(_ index: Int) {
        guard let meshBody, let material = meshBody.material as? MeshLambertMaterial, !material.wireframe else {
            return
        }
        guard index >= 0 && index < skinsBody.count else { return }
        material.map = skinsBody[index]
    }

    public func setWeapon(_ index: Int) {
        for weapon in weapons { weapon.visible = false }
        guard index >= 0 && index < weapons.count else { return }
        let active = weapons[index]
        active.visible = true
        meshWeapon = active
        syncWeaponAnimation()
    }

    public func setAnimation(_ clipName: String) {
        activeClipName = clipName
        activeAnimationClipName = clipName
        if let meshBody, let mixer {
            if let action = mixer.clipAction(clipName, meshBody) {
                action.play()
            }
        }
        syncWeaponAnimation()
    }

    public func syncWeaponAnimation() {
        guard let clipName = activeClipName, let meshWeapon, let mixer else { return }
        if let action = mixer.clipAction(clipName, meshWeapon) {
            action.play()
        }
    }

    public func update(_ delta: CGFloat) {
        mixer?.update(delta)
    }
}

extension MD2Character {
    public enum ConfigError: Error, Sendable {
        case missingBody
    }
}

extension Array {
    fileprivate subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
