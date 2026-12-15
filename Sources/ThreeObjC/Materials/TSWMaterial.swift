import CoreGraphics
import Foundation
import ThreeSwift

extension TSWMaterial {
    @objc public var uuid: String { material.uuid }
    @objc public var name: String {
        get { material.name }
        set { material.name = newValue }
    }
    @objc public var type: String { material.type }
    @objc public var opacity: CGFloat {
        get { material.opacity }
        set { material.opacity = newValue }
    }
    @objc public var transparent: Bool {
        get { material.transparent }
        set { material.transparent = newValue }
    }
    @objc public var side: Int {
        get { material.side.rawValue }
        set { material.side = Side(rawValue: newValue) ?? FrontSide }
    }
    @objc public var depthTest: Bool {
        get { material.depthTest }
        set { material.depthTest = newValue }
    }
    @objc public var depthWrite: Bool {
        get { material.depthWrite }
        set { material.depthWrite = newValue }
    }
    @objc public var colorWrite: Bool {
        get { material.colorWrite }
        set { material.colorWrite = newValue }
    }
    @objc public var alphaTest: CGFloat {
        get { material.alphaTest }
        set { material.alphaTest = newValue }
    }
    @objc public var vertexColors: Bool {
        get { material.vertexColors }
        set { material.vertexColors = newValue }
    }
    @objc public var polygonOffset: Bool {
        get { material.polygonOffset }
        set { material.polygonOffset = newValue }
    }
    @objc public var polygonOffsetFactor: CGFloat {
        get { material.polygonOffsetFactor }
        set { material.polygonOffsetFactor = newValue }
    }
    @objc public var polygonOffsetUnits: CGFloat {
        get { material.polygonOffsetUnits }
        set { material.polygonOffsetUnits = newValue }
    }
    @objc public var toneMapped: Bool {
        get { material.toneMapped }
        set { material.toneMapped = newValue }
    }
    @objc public var visible: Bool {
        get { material.visible }
        set { material.visible = newValue }
    }
    @objc public func markNeedsUpdate() { material.version += 1 }
}

extension TSWMeshBasicMaterial {
    @objc public var colorHex: UInt32 {
        get { UInt32((material as! MeshBasicMaterial).color.getHex()) }
        set { (material as! MeshBasicMaterial).color.setHex(Int(newValue)) }
    }
    @objc public var wireframe: Bool {
        get { (material as! MeshBasicMaterial).wireframe }
        set { (material as! MeshBasicMaterial).wireframe = newValue }
    }
    @objc public var map: TSWTexture? {
        get { (material as! MeshBasicMaterial).map.map { TSWTexture(texture: $0) } }
        set { (material as! MeshBasicMaterial).map = newValue?.texture }
    }
}

extension TSWMeshStandardMaterial {
    @objc public var roughness: CGFloat {
        get { (material as! MeshStandardMaterial).roughness }
        set { (material as! MeshStandardMaterial).roughness = newValue }
    }
    @objc public var metalness: CGFloat {
        get { (material as! MeshStandardMaterial).metalness }
        set { (material as! MeshStandardMaterial).metalness = newValue }
    }
    @objc public var wireframe: Bool {
        get { (material as! MeshStandardMaterial).wireframe }
        set { (material as! MeshStandardMaterial).wireframe = newValue }
    }
    @objc public var map: TSWTexture? {
        get { (material as! MeshStandardMaterial).map.map { TSWTexture(texture: $0) } }
        set { (material as! MeshStandardMaterial).map = newValue?.texture }
    }
    @objc public var emissiveHex: UInt32 {
        get { UInt32((material as! MeshStandardMaterial).emissive.getHex()) }
        set { (material as! MeshStandardMaterial).emissive.setHex(Int(newValue)) }
    }
}

@objc(TSWMeshPhysicalMaterial)
@MainActor
public final class TSWMeshPhysicalMaterial: TSWMaterial {
    private var physical: MeshPhysicalMaterial { material as! MeshPhysicalMaterial }
    public override init() {
        super.init(material: MeshPhysicalMaterial())
    }
    @objc(initWithColorHex:metalness:roughness:)
    public init(colorHex: UInt32, metalness: CGFloat, roughness: CGFloat) {
        let value = MeshPhysicalMaterial(
            parameters: .init(color: Int(colorHex), roughness: roughness, metalness: metalness)
        )
        super.init(material: value)
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(physical.color.getHex()) }
        set { physical.color.setHex(Int(newValue)) }
    }
    @objc public var roughness: CGFloat {
        get { physical.roughness }
        set { physical.roughness = newValue }
    }
    @objc public var metalness: CGFloat {
        get { physical.metalness }
        set { physical.metalness = newValue }
    }
    @objc public var wireframe: Bool {
        get { physical.wireframe }
        set { physical.wireframe = newValue }
    }
    @objc public var clearcoat: CGFloat {
        get { physical.clearcoat }
        set { physical.clearcoat = newValue }
    }
    @objc public var clearcoatRoughness: CGFloat {
        get { physical.clearcoatRoughness }
        set { physical.clearcoatRoughness = newValue }
    }
    @objc public var iridescence: CGFloat {
        get { physical.iridescence }
        set { physical.iridescence = newValue }
    }
    @objc public var ior: CGFloat {
        get { physical.ior }
        set { physical.ior = newValue }
    }
    @objc public var transmission: CGFloat {
        get { physical.transmission }
        set { physical.transmission = newValue }
    }
    @objc public var thickness: CGFloat {
        get { physical.thickness }
        set { physical.thickness = newValue }
    }
    @objc public var attenuationDistance: CGFloat {
        get { physical.attenuationDistance }
        set { physical.attenuationDistance = newValue }
    }
    @objc public var map: TSWTexture? {
        get { physical.map.map { TSWTexture(texture: $0) } }
        set { physical.map = newValue?.texture }
    }
}

@objc(TSWMeshPhongMaterial)
@MainActor
public final class TSWMeshPhongMaterial: TSWMaterial {
    private var phong: MeshPhongMaterial { material as! MeshPhongMaterial }
    @objc public override init() {
        super.init(material: MeshPhongMaterial())
    }
    @objc public init(colorHex: UInt32) {
        super.init(material: MeshPhongMaterial())
        phong.color.setHex(Int(colorHex))
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(phong.color.getHex()) }
        set { phong.color.setHex(Int(newValue)) }
    }
    @objc public var shininess: CGFloat {
        get { phong.shininess }
        set { phong.shininess = newValue }
    }
    @objc public var wireframe: Bool {
        get { phong.wireframe }
        set { phong.wireframe = newValue }
    }
    @objc public var map: TSWTexture? {
        get { phong.map.map { TSWTexture(texture: $0) } }
        set { phong.map = newValue?.texture }
    }
    @objc public var emissiveHex: UInt32 {
        get { UInt32(phong.emissive.getHex()) }
        set { phong.emissive.setHex(Int(newValue)) }
    }
}

@objc(TSWMeshLambertMaterial)
@MainActor
public final class TSWMeshLambertMaterial: TSWMaterial {
    private var lambert: MeshLambertMaterial { material as! MeshLambertMaterial }
    @objc public override init() {
        super.init(material: MeshLambertMaterial())
    }
    @objc public init(colorHex: UInt32) {
        super.init(material: MeshLambertMaterial())
        lambert.color.setHex(Int(colorHex))
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(lambert.color.getHex()) }
        set { lambert.color.setHex(Int(newValue)) }
    }
    @objc public var wireframe: Bool {
        get { lambert.wireframe }
        set { lambert.wireframe = newValue }
    }
    @objc public var map: TSWTexture? {
        get { lambert.map.map { TSWTexture(texture: $0) } }
        set { lambert.map = newValue?.texture }
    }
    @objc public var emissiveHex: UInt32 {
        get { UInt32(lambert.emissive.getHex()) }
        set { lambert.emissive.setHex(Int(newValue)) }
    }
}

@objc(TSWMeshToonMaterial)
@MainActor
public final class TSWMeshToonMaterial: TSWMaterial {
    private var toon: MeshToonMaterial { material as! MeshToonMaterial }
    @objc public override init() {
        super.init(material: MeshToonMaterial())
    }
    @objc public init(colorHex: UInt32) {
        super.init(material: MeshToonMaterial())
        toon.color.setHex(Int(colorHex))
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(toon.color.getHex()) }
        set { toon.color.setHex(Int(newValue)) }
    }
    @objc public var wireframe: Bool {
        get { toon.wireframe }
        set { toon.wireframe = newValue }
    }
    @objc public var map: TSWTexture? {
        get { toon.map.map { TSWTexture(texture: $0) } }
        set { toon.map = newValue?.texture }
    }
}

@objc(TSWMeshNormalMaterial)
@MainActor
public final class TSWMeshNormalMaterial: TSWMaterial {
    private var normal: MeshNormalMaterial { material as! MeshNormalMaterial }
    @objc public override init() {
        super.init(material: MeshNormalMaterial())
    }
    @objc public var wireframe: Bool {
        get { normal.wireframe }
        set { normal.wireframe = newValue }
    }
}

@objc(TSWMeshDepthMaterial)
@MainActor
public final class TSWMeshDepthMaterial: TSWMaterial {
    @objc public override init() {
        super.init(material: MeshDepthMaterial())
    }
}

@objc(TSWMeshDistanceMaterial)
@MainActor
public final class TSWMeshDistanceMaterial: TSWMaterial {
    @objc public override init() {
        super.init(material: MeshDistanceMaterial())
    }
}

@objc(TSWMeshMatcapMaterial)
@MainActor
public final class TSWMeshMatcapMaterial: TSWMaterial {
    private var matcap: MeshMatcapMaterial { material as! MeshMatcapMaterial }
    @objc public override init() {
        super.init(material: MeshMatcapMaterial())
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(matcap.color.getHex()) }
        set { matcap.color.setHex(Int(newValue)) }
    }
    @objc public var matcapTexture: TSWTexture? {
        get { matcap.matcap.map { TSWTexture(texture: $0) } }
        set { matcap.matcap = newValue?.texture }
    }
}

@objc(TSWPointsMaterial)
@MainActor
public final class TSWPointsMaterial: TSWMaterial {
    private var pointsMaterial: PointsMaterial { material as! PointsMaterial }
    @objc public override init() {
        super.init(material: PointsMaterial())
    }
    @objc public init(colorHex: UInt32, size: CGFloat) {
        super.init(material: PointsMaterial())
        pointsMaterial.color.setHex(Int(colorHex))
        pointsMaterial.size = size
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(pointsMaterial.color.getHex()) }
        set { pointsMaterial.color.setHex(Int(newValue)) }
    }
    @objc public var size: CGFloat {
        get { pointsMaterial.size }
        set { pointsMaterial.size = newValue }
    }
    @objc public var sizeAttenuation: Bool {
        get { pointsMaterial.sizeAttenuation }
        set { pointsMaterial.sizeAttenuation = newValue }
    }
    @objc public var map: TSWTexture? {
        get { pointsMaterial.map.map { TSWTexture(texture: $0) } }
        set { pointsMaterial.map = newValue?.texture }
    }
}

@objc(TSWLineBasicMaterial)
@MainActor
public final class TSWLineBasicMaterial: TSWMaterial {
    private var lineMaterial: LineBasicMaterial { material as! LineBasicMaterial }
    @objc public override init() {
        super.init(material: LineBasicMaterial())
    }
    @objc public init(colorHex: UInt32) {
        super.init(material: LineBasicMaterial())
        lineMaterial.color.setHex(Int(colorHex))
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(lineMaterial.color.getHex()) }
        set { lineMaterial.color.setHex(Int(newValue)) }
    }
    @objc public var map: TSWTexture? {
        get { lineMaterial.map.map { TSWTexture(texture: $0) } }
        set { lineMaterial.map = newValue?.texture }
    }
}

@objc(TSWLineDashedMaterial)
@MainActor
public final class TSWLineDashedMaterial: TSWMaterial {
    private var dashed: LineDashedMaterial { material as! LineDashedMaterial }
    @objc public override init() {
        super.init(material: LineDashedMaterial())
    }
    @objc public init(colorHex: UInt32, dashSize: CGFloat, gapSize: CGFloat) {
        super.init(material: LineDashedMaterial())
        dashed.color.setHex(Int(colorHex))
        dashed.dashSize = dashSize
        dashed.gapSize = gapSize
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(dashed.color.getHex()) }
        set { dashed.color.setHex(Int(newValue)) }
    }
    @objc public var dashSize: CGFloat {
        get { dashed.dashSize }
        set { dashed.dashSize = newValue }
    }
    @objc public var gapSize: CGFloat {
        get { dashed.gapSize }
        set { dashed.gapSize = newValue }
    }
}

@objc(TSWSpriteMaterial)
@MainActor
public final class TSWSpriteMaterial: TSWMaterial {
    private var sprite: SpriteMaterial { material as! SpriteMaterial }
    @objc public override init() {
        super.init(material: SpriteMaterial())
    }
    @objc public init(colorHex: UInt32) {
        super.init(material: SpriteMaterial())
        sprite.color.setHex(Int(colorHex))
    }
    init(spriteMaterial: SpriteMaterial) {
        super.init(material: spriteMaterial)
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(sprite.color.getHex()) }
        set { sprite.color.setHex(Int(newValue)) }
    }
    @objc public var map: TSWTexture? {
        get { sprite.map.map { TSWTexture(texture: $0) } }
        set { sprite.map = newValue?.texture }
    }
    @objc public var sizeAttenuation: Bool {
        get { sprite.sizeAttenuation }
        set { sprite.sizeAttenuation = newValue }
    }
}

@objc(TSWShadowMaterial)
@MainActor
public final class TSWShadowMaterial: TSWMaterial {
    private var shadowMaterial: ShadowMaterial { material as! ShadowMaterial }
    @objc public override init() {
        super.init(material: ShadowMaterial())
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(shadowMaterial.color.getHex()) }
        set { shadowMaterial.color.setHex(Int(newValue)) }
    }
}

@objc(TSWShaderMaterial)
@MainActor
public final class TSWShaderMaterial: TSWMaterial {
    private var shaderMaterial: ShaderMaterial { material as! ShaderMaterial }
    @objc public override init() {
        super.init(material: ShaderMaterial())
    }
    @objc public init(vertexShader: String, fragmentShader: String) {
        super.init(material: ShaderMaterial())
        shaderMaterial.vertexShader = vertexShader
        shaderMaterial.fragmentShader = fragmentShader
    }
    @objc public var vertexShader: String {
        get { shaderMaterial.vertexShader }
        set { shaderMaterial.vertexShader = newValue }
    }
    @objc public var fragmentShader: String {
        get { shaderMaterial.fragmentShader }
        set { shaderMaterial.fragmentShader = newValue }
    }
    @objc public var wireframe: Bool {
        get { shaderMaterial.wireframe }
        set { shaderMaterial.wireframe = newValue }
    }
    @objc(setFloatUniform:value:) public func setFloatUniform(_ name: String, _ value: CGFloat) {
        shaderMaterial.uniforms[name]?.value = value
    }
    @objc(setTextureUniform:value:) public func setTextureUniform(_ name: String, _ texture: TSWTexture) {
        shaderMaterial.uniforms[name]?.value = texture.texture
    }
}
