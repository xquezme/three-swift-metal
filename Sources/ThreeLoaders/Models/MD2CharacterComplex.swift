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

/// A controllable MD2 character with speed, orientation, and animation blending state.
///
/// ```js
/// const character = new MD2CharacterComplex();
/// character.loadParts( config );
/// ```
///
/// ```swift
/// let character = MD2CharacterComplex()
/// try await character.loadParts(config)
/// ```
@MainActor
public final class MD2CharacterComplex {
    /// Input controls for movement and actions.
    public struct Controls: Sendable {
        public var moveForward = false
        public var moveBackward = false
        public var moveLeft = false
        public var moveRight = false
        public var crouch = false
        public var jump = false
        public init() {}
    }

    public struct WeaponConfig: Sendable {
        public var file: String
        public var skin: String
        public init(file: String, skin: String) {
            self.file = file
            self.skin = skin
        }
    }

    @ThreeMemberwiseInit
    public struct Config: Sendable {
        public var baseUrl: String
        public var body: String
        public var skins: [String]
        @ThreeInit(default: [])
        public var weapons: [WeaponConfig]
        @ThreeInit(default: [:])
        public var animations: [String: String]
        @ThreeInit(default: 275)
        public var walkSpeed: CGFloat
        @ThreeInit(default: 137.5)
        public var crouchSpeed: CGFloat
    }

    public var scale: CGFloat = 1
    public var animationFPS: CGFloat = 6
    public var transitionFrames: Int = 15
    public var maxSpeed: CGFloat = 275
    public var maxReverseSpeed: CGFloat = -275
    public var frontAcceleration: CGFloat = 600
    public var backAcceleration: CGFloat = 600
    public var frontDeceleration: CGFloat = 600
    public var angularSpeed: CGFloat = 2.5
    public var root = Object3D()
    public var meshBody: Mesh?
    public var meshWeapon: Mesh?
    public var controls: Controls? = Controls()
    public var skinsBody: [Texture] = []
    public var skinsWeapon: [Texture] = []
    public var weapons: [Mesh] = []
    public var currentSkin: Int?
    public var onLoadComplete: (() -> Void)?
    public var meshes: [Mesh] = []
    public var animations: [String: String] = [:]
    public var loadCounter = 0
    public var speed: CGFloat = 0
    public var bodyOrientation: CGFloat = 0
    public var walkSpeed: CGFloat = 275
    public var crouchSpeed: CGFloat = 137.5
    public var activeAnimation: String?
    public var oldAnimation: String?
    public var blendCounter: Int = 0
    private var textureMaterials: [ObjectIdentifier: MeshLambertMaterial] = [:]
    private var wireframeMaterials: [ObjectIdentifier: MeshLambertMaterial] = [:]
    private var animationStartTime: CGFloat = 0

    public init() {}

    public func enableShadows(_ enable: Bool) {
        for mesh in meshes {
            mesh.castShadow = enable
            mesh.receiveShadow = enable
        }
    }

    public func setVisible(_ enable: Bool) {
        root.visible = enable
    }

    public func shareParts(_ original: MD2CharacterComplex) {
        animations = original.animations
        walkSpeed = original.walkSpeed
        crouchSpeed = original.crouchSpeed
        skinsBody = original.skinsBody
        skinsWeapon = original.skinsWeapon
        meshBody = original.meshBody
        meshWeapon = original.meshWeapon
    }

    public func loadParts(_ config: Config) async throws {
        animations = config.animations
        walkSpeed = config.walkSpeed
        crouchSpeed = config.crouchSpeed
        maxSpeed = walkSpeed
        maxReverseSpeed = -walkSpeed
        skinsBody = []
        for skin in config.skins {
            if let texture = try await TextureLoader().loadAsync(config.baseUrl + skin) as? Texture {
                texture.name = skin
                texture.colorSpace = SRGBColorSpace
                skinsBody.append(texture)
            }
        }
        skinsWeapon = []
        for weapon in config.weapons {
            if let texture = try await TextureLoader().loadAsync(config.baseUrl + weapon.skin) as? Texture {
                skinsWeapon.append(texture)
            }
        }
        let geometry = try await MD2Loader().loadAsync(config.baseUrl + config.body) as! BufferGeometry
        geometry.computeBoundingBox()
        let body = createPart(geometry: geometry, texture: skinsBody.first)
        body.scale.set(scale, scale, scale)
        root.add(body)
        meshBody = body
        meshes = [body]
        for (index, weapon) in config.weapons.enumerated() {
            let weaponGeometry = try await MD2Loader().loadAsync(config.baseUrl + weapon.file) as! BufferGeometry
            let part = createPart(geometry: weaponGeometry, texture: skinsWeapon[safe: index])
            part.scale.set(scale, scale, scale)
            part.visible = false
            part.name = weapon.file
            root.add(part)
            weapons.append(part)
            meshes.append(part)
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
        textureMaterials[ObjectIdentifier(mesh)] = materialTexture
        wireframeMaterials[ObjectIdentifier(mesh)] = materialWireframe
        return mesh
    }

    public func setPlaybackRate(_ rate: CGFloat) {
        animationFPS = rate == 0 ? 0 : animationFPS * rate
    }

    public func setWireframe(_ wireframeEnabled: Bool) {
        let map = wireframeEnabled ? wireframeMaterials : textureMaterials
        if let meshBody, let material = map[ObjectIdentifier(meshBody)] { meshBody.material = material }
        if let meshWeapon, let material = map[ObjectIdentifier(meshWeapon)] { meshWeapon.material = material }
    }

    public func setSkin(_ index: Int) {
        currentSkin = index
        guard let meshBody, let material = meshBody.material as? MeshLambertMaterial, !material.wireframe else {
            return
        }
        guard index >= 0 && index < skinsBody.count else { return }
        material.map = skinsBody[index]
    }

    public func setWeapon(_ index: Int) {
        for weapon in weapons { weapon.visible = false }
        guard index >= 0 && index < weapons.count else { return }
        weapons[index].visible = true
        meshWeapon = weapons[index]
    }

    public func setAnimation(_ animationName: String) {
        if activeAnimation == animationName { return }
        oldAnimation = activeAnimation
        activeAnimation = animationName
        blendCounter = transitionFrames
    }

    public func update(_ delta: CGFloat) {
        updateMovementModel(delta)
        updateBehaviors()
        updateAnimations(delta)
    }

    public func updateAnimations(_ delta: CGFloat) {
        animationStartTime += delta
        if blendCounter > 0 {
            blendCounter = max(0, blendCounter - Int(delta * animationFPS * 60))
        }
    }

    public func updateBehaviors() {
        guard let controls else { return }
        if controls.moveForward { speed = min(maxSpeed, speed + frontAcceleration * 0.016) }
        if controls.moveBackward { speed = max(maxReverseSpeed, speed - backAcceleration * 0.016) }
        if controls.moveLeft { bodyOrientation += angularSpeed * 0.016 }
        if controls.moveRight { bodyOrientation -= angularSpeed * 0.016 }
        root.rotation.y = bodyOrientation
    }

    public func updateMovementModel(_ delta: CGFloat) {
        guard let controls else { return }
        maxSpeed = controls.crouch ? crouchSpeed : walkSpeed
        maxReverseSpeed = -maxSpeed
        if controls.moveForward {
            speed = MathUtils.clamp(speed + delta * frontAcceleration, maxReverseSpeed, maxSpeed)
        }
        if controls.moveBackward {
            speed = MathUtils.clamp(speed - delta * backAcceleration, maxReverseSpeed, maxSpeed)
        }
        if !controls.moveForward && !controls.moveBackward {
            if speed > 0 {
                speed = MathUtils.clamp(speed - frontDeceleration * delta, 0, maxSpeed)
            } else if speed < 0 {
                speed = MathUtils.clamp(speed + backAcceleration * delta, maxReverseSpeed, 0)
            }
        }
    }
}

extension Array {
    fileprivate subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
