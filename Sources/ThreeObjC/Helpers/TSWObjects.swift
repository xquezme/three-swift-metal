import CoreGraphics
import Foundation
import ThreeSwift

extension TSWObject3D {
    @objc public var uuid: String { object.uuid }
    @objc public var type: String { object.type }
    @objc public var castShadow: Bool {
        get { object.castShadow }
        set { object.castShadow = newValue }
    }
    @objc public var receiveShadow: Bool {
        get { object.receiveShadow }
        set { object.receiveShadow = newValue }
    }
    @objc public var frustumCulled: Bool {
        get { object.frustumCulled }
        set { object.frustumCulled = newValue }
    }
    @objc public var renderOrder: Int {
        get { object.renderOrder }
        set { object.renderOrder = newValue }
    }
    @objc public var matrixAutoUpdate: Bool {
        get { object.matrixAutoUpdate }
        set { object.matrixAutoUpdate = newValue }
    }
    @objc public var positionX: CGFloat {
        get { object.position.x }
        set { object.position.x = newValue }
    }
    @objc public var positionY: CGFloat {
        get { object.position.y }
        set { object.position.y = newValue }
    }
    @objc public var positionZ: CGFloat {
        get { object.position.z }
        set { object.position.z = newValue }
    }
    @objc public var rotationX: CGFloat {
        get { object.rotation.x * 180 / CGFloat.pi }
        set { object.rotation.x = newValue * CGFloat.pi / 180 }
    }
    @objc public var rotationY: CGFloat {
        get { object.rotation.y * 180 / CGFloat.pi }
        set { object.rotation.y = newValue * CGFloat.pi / 180 }
    }
    @objc public var rotationZ: CGFloat {
        get { object.rotation.z * 180 / CGFloat.pi }
        set { object.rotation.z = newValue * CGFloat.pi / 180 }
    }
    @objc public var scaleX: CGFloat {
        get { object.scale.x }
        set { object.scale.x = newValue }
    }
    @objc public var scaleY: CGFloat {
        get { object.scale.y }
        set { object.scale.y = newValue }
    }
    @objc public var scaleZ: CGFloat {
        get { object.scale.z }
        set { object.scale.z = newValue }
    }
    @objc public func getPosition() -> TSWVector3 { TSWVector3(value: object.position) }
    @objc public func getRotation() -> TSWEuler { TSWEuler(value: object.rotation) }
    @objc public func getScale() -> TSWVector3 { TSWVector3(value: object.scale) }
    @objc(setPositionVector:) public func setPosition(_ position: TSWVector3) {
        object.position.copy(position.value)
    }
    @objc(setRotationVector:) public func setRotation(_ rotation: TSWEuler) {
        object.rotation.copy(rotation.value)
    }
    @objc(setScaleVector:) public func setScale(_ scale: TSWVector3) {
        object.scale.copy(scale.value)
    }
    @objc public func getQuaternion() -> TSWQuaternion { TSWQuaternion(value: object.quaternion) }
    @objc(setQuaternion:) public func setQuaternion(_ quaternion: TSWQuaternion) {
        object.quaternion.copy(quaternion.value)
    }
    @objc(lookAtObjectX:y:z:) public func lookAtObject(x: CGFloat, y: CGFloat, z: CGFloat) {
        object.lookAt(x, y, z)
    }
    @objc public var childCount: Int { object.children.count }
    @objc(childAt:) public func child(at index: Int) -> TSWObject3D? {
        guard index >= 0, index < object.children.count else { return nil }
        return TSWObject3D(object: object.children[index])
    }
    @objc public var parentObject: TSWObject3D? {
        guard let parent = object.parent else { return nil }
        return TSWObject3D(object: parent)
    }
    @objc public func removeFromParent() { object.removeFromParent() }
    @objc public func updateMatrixWorld() { object.updateMatrixWorld() }
    @objc public func updateMatrix() { object.updateMatrix() }
    @objc public func getWorldPosition() -> TSWVector3 {
        var value = Vector3()
        object.getWorldPosition(&value)
        return TSWVector3(value: value)
    }
    @objc(localToWorld:) public func localToWorld(_ point: TSWVector3) -> TSWVector3 {
        var value = point.value
        object.localToWorld(&value)
        return TSWVector3(value: value)
    }
    @objc(worldToLocal:) public func worldToLocal(_ point: TSWVector3) -> TSWVector3 {
        var value = point.value
        object.worldToLocal(&value)
        return TSWVector3(value: value)
    }
}

extension TSWScene {
    @objc public var backgroundIntensity: CGFloat {
        get { scene.backgroundIntensity }
        set { scene.backgroundIntensity = newValue }
    }
    @objc public var backgroundBlurriness: CGFloat {
        get { scene.backgroundBlurriness }
        set { scene.backgroundBlurriness = newValue }
    }
    @objc public var environmentIntensity: CGFloat {
        get { scene.environmentIntensity }
        set { scene.environmentIntensity = newValue }
    }
    @objc public var autoUpdate: Bool {
        get { scene.autoUpdate }
        set { scene.autoUpdate = newValue }
    }
    @objc(setBackgroundColor:) public func setBackground(_ color: TSWColor) {
        scene.background = color.value
    }
    @objc public func clearBackground() { scene.background = nil }
    @objc(setEnvironment:) public func setEnvironment(_ texture: TSWTexture?) {
        scene.environment = texture?.texture
    }
    @objc(setOverrideMaterial:) public func setOverrideMaterial(_ material: TSWMaterial?) {
        scene.overrideMaterial = material?.material
    }
}

@objc(TSWGroup)
@MainActor
public final class TSWGroup: TSWObject3D {
    public override init() {
        super.init(object: Group())
    }
    convenience init(group: Group) {
        self.init()
        object = group
    }
}

extension TSWPerspectiveCamera {
    @objc public var zoom: CGFloat {
        get { camera.zoom }
        set { camera.zoom = newValue }
    }
    @objc public var focus: CGFloat {
        get { camera.focus }
        set { camera.focus = newValue }
    }
    @objc public var filmGauge: CGFloat {
        get { camera.filmGauge }
        set { camera.filmGauge = newValue }
    }
    @objc public var filmOffset: CGFloat {
        get { camera.filmOffset }
        set { camera.filmOffset = newValue }
    }
    @objc public func updateProjectionMatrix() { camera.updateProjectionMatrix() }
}

@objc(TSWOrthographicCamera)
@MainActor
public final class TSWOrthographicCamera: TSWObject3D {
    private var orthographic: OrthographicCamera { object as! OrthographicCamera }
    @objc(initWithLeft:right:top:bottom:near:far:)
    public init(left: CGFloat, right: CGFloat, top: CGFloat, bottom: CGFloat, near: CGFloat, far: CGFloat) {
        super.init(object: OrthographicCamera(left, right, top, bottom, near, far))
    }
    public override init() {
        super.init(object: OrthographicCamera())
    }
    @objc public var left: CGFloat {
        get { orthographic.left }
        set { orthographic.left = newValue }
    }
    @objc public var right: CGFloat {
        get { orthographic.right }
        set { orthographic.right = newValue }
    }
    @objc public var top: CGFloat {
        get { orthographic.top }
        set { orthographic.top = newValue }
    }
    @objc public var bottom: CGFloat {
        get { orthographic.bottom }
        set { orthographic.bottom = newValue }
    }
    @objc public var near: CGFloat {
        get { orthographic.near }
        set { orthographic.near = newValue }
    }
    @objc public var far: CGFloat {
        get { orthographic.far }
        set { orthographic.far = newValue }
    }
    @objc public var zoom: CGFloat {
        get { orthographic.zoom }
        set { orthographic.zoom = newValue }
    }
    @objc public func updateProjectionMatrix() { orthographic.updateProjectionMatrix() }
}

extension TSWMesh {
    @objc public var geometry: TSWGeometry {
        get { TSWGeometry(geometry: mesh.geometry) }
        set { mesh.geometry = newValue.geometry }
    }
    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: mesh.material) }
        set { mesh.material = newValue.material }
    }
    @objc public var materialCount: Int { mesh.materialArray?.count ?? 1 }
    @objc(materialAt:) public func material(at index: Int) -> TSWMaterial? {
        if let array = mesh.materialArray, index >= 0, index < array.count {
            return TSWMaterial(material: array[index])
        }
        return index == 0 ? TSWMaterial(material: mesh.material) : nil
    }
}

@objc(TSWLine)
@MainActor
public final class TSWLine: TSWObject3D {
    private var line: Line { object as! Line }
    @objc(initWithGeometry:material:)
    public init(geometry: TSWGeometry, material: TSWMaterial) {
        super.init(object: Line(geometry.geometry, material.material))
    }
    @objc public var geometry: TSWGeometry {
        get { TSWGeometry(geometry: line.geometry) }
        set { line.geometry = newValue.geometry }
    }
    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: line.material) }
        set { line.material = newValue.material }
    }
}

@objc(TSWLineSegments)
@MainActor
public final class TSWLineSegments: TSWObject3D {
    private var line: LineSegments { object as! LineSegments }
    @objc(initWithGeometry:material:)
    public init(geometry: TSWGeometry, material: TSWMaterial) {
        super.init(object: LineSegments(geometry.geometry, material.material))
    }
    @objc public var geometry: TSWGeometry {
        get { TSWGeometry(geometry: line.geometry) }
        set { line.geometry = newValue.geometry }
    }
    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: line.material) }
        set { line.material = newValue.material }
    }
}

@objc(TSWLineLoop)
@MainActor
public final class TSWLineLoop: TSWObject3D {
    private var line: LineLoop { object as! LineLoop }
    @objc(initWithGeometry:material:)
    public init(geometry: TSWGeometry, material: TSWMaterial) {
        super.init(object: LineLoop(geometry.geometry, material.material))
    }
    @objc public var geometry: TSWGeometry {
        get { TSWGeometry(geometry: line.geometry) }
        set { line.geometry = newValue.geometry }
    }
    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: line.material) }
        set { line.material = newValue.material }
    }
}

@objc(TSWPoints)
@MainActor
public final class TSWPoints: TSWObject3D {
    private var pointsObject: Points { object as! Points }
    @objc(initWithGeometry:material:)
    public init(geometry: TSWGeometry, material: TSWMaterial) {
        super.init(object: Points(geometry.geometry, material.material))
    }
    @objc public var geometry: TSWGeometry {
        get { TSWGeometry(geometry: pointsObject.geometry) }
        set { pointsObject.geometry = newValue.geometry }
    }
    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: pointsObject.material) }
        set { pointsObject.material = newValue.material }
    }
}

@objc(TSWSprite)
@MainActor
public final class TSWSprite: TSWObject3D {
    private var sprite: Sprite { object as! Sprite }
    @objc(initWithMaterial:)
    public init(material: TSWSpriteMaterial) {
        super.init(object: Sprite(material.material as! SpriteMaterial))
    }
    @objc public var material: TSWSpriteMaterial {
        get { TSWSpriteMaterial(spriteMaterial: sprite.material) }
        set { sprite.material = newValue.material as! SpriteMaterial }
    }
}

@objc(TSWInstancedMesh)
@MainActor
public final class TSWInstancedMesh: TSWObject3D {
    private var instanced: InstancedMesh { object as! InstancedMesh }
    @objc(initWithGeometry:material:count:)
    public init(geometry: TSWGeometry, material: TSWMaterial, count: Int) {
        super.init(object: InstancedMesh(geometry.geometry, material.material, count))
    }
    @objc public var count: Int {
        get { instanced.count }
        set { instanced.count = newValue }
    }
    @objc public var geometry: TSWGeometry {
        get { TSWGeometry(geometry: instanced.geometry) }
        set { instanced.geometry = newValue.geometry }
    }
    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: instanced.material) }
        set { instanced.material = newValue.material }
    }
    @objc(setPositionX:y:z:atIndex:) public func setPosition(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, at index: Int) {
        var matrix = instanced.getMatrixAt(index)
        matrix.elements[12] = x
        matrix.elements[13] = y
        matrix.elements[14] = z
        instanced.setMatrixAt(index, matrix)
    }
    @objc(setScaleX:y:z:atIndex:) public func setScale(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, at index: Int) {
        var matrix = instanced.getMatrixAt(index)
        matrix.elements[0] = x
        matrix.elements[5] = y
        matrix.elements[10] = z
        instanced.setMatrixAt(index, matrix)
    }
    @objc(setMatrix:atIndex:) public func setMatrix(_ matrix: TSWMatrix4, at index: Int) {
        instanced.setMatrixAt(index, matrix.value)
    }
    @objc(matrixAt:) public func matrix(at index: Int) -> TSWMatrix4 {
        TSWMatrix4(value: instanced.getMatrixAt(index))
    }
    @objc(setColorHex:atIndex:) public func setColor(_ hex: UInt32, at index: Int) {
        instanced.setColorAt(index, Color(Int(hex)))
    }
}

@objc(TSWBone)
@MainActor
public final class TSWBone: TSWObject3D {
    public override init() {
        super.init(object: Bone())
    }
}

@objc(TSWSkeleton)
@MainActor
public final class TSWSkeleton: NSObject {
    let skeleton: Skeleton
    public override init() {
        skeleton = Skeleton()
        super.init()
    }
    init(skeleton: Skeleton) {
        self.skeleton = skeleton
        super.init()
    }
    @objc(initWithBones:) public convenience init(bones: [TSWBone]) {
        self.init(skeleton: Skeleton(bones.map { $0.object as! Bone }))
    }
    @objc public var boneCount: Int { skeleton.bones.count }
    @objc public func calculateInverses() { skeleton.calculateInverses() }
    @objc public func update() { skeleton.update() }
    @objc public func pose() { skeleton.pose() }
}

@objc(TSWLOD)
@MainActor
public final class TSWLOD: TSWObject3D {
    private var lod: LOD { object as! LOD }
    public override init() {
        super.init(object: LOD())
    }
    @objc(addLevel:distance:) public func addLevel(_ object: TSWObject3D, _ distance: CGFloat) {
        lod.addLevel(object.object, distance)
    }
    @objc(removeLevelWithDistance:) public func removeLevel(distance: CGFloat) -> Bool {
        lod.removeLevel(distance)
    }
    @objc public var autoUpdate: Bool {
        get { lod.autoUpdate }
        set { lod.autoUpdate = newValue }
    }
    @objc public var levelCount: Int { lod.levels.count }
    @objc(updateObject:) public func updateObject(_ camera: TSWPerspectiveCamera) {
        lod.update(camera.camera)
    }
}

extension TSWAmbientLight {
    @objc public var colorHex: UInt32 {
        get { UInt32((object as! Light).color.getHex()) }
        set { (object as! Light).color.setHex(Int(newValue)) }
    }
    @objc public var intensity: CGFloat {
        get { (object as! Light).intensity }
        set { (object as! Light).intensity = newValue }
    }
}
extension TSWDirectionalLight {
    @objc public var colorHex: UInt32 {
        get { UInt32((object as! Light).color.getHex()) }
        set { (object as! Light).color.setHex(Int(newValue)) }
    }
    @objc public var intensity: CGFloat {
        get { (object as! Light).intensity }
        set { (object as! Light).intensity = newValue }
    }
    @objc public var target: TSWObject3D { TSWObject3D(object: (object as! DirectionalLight).target) }
}
extension TSWPointLight {
    @objc public var colorHex: UInt32 {
        get { UInt32((object as! Light).color.getHex()) }
        set { (object as! Light).color.setHex(Int(newValue)) }
    }
    @objc public var intensity: CGFloat {
        get { (object as! Light).intensity }
        set { (object as! Light).intensity = newValue }
    }
    @objc public var frequency: CGFloat {
        get { (object as! PointLight).distance }
        set { (object as! PointLight).distance = newValue }
    }
    @objc public var distance: CGFloat {
        get { (object as! PointLight).distance }
        set { (object as! PointLight).distance = newValue }
    }
    @objc public var decay: CGFloat {
        get { (object as! PointLight).decay }
        set { (object as! PointLight).decay = newValue }
    }
}

@objc(TSWHemisphereLight)
@MainActor
public final class TSWHemisphereLight: TSWObject3D {
    private var light: HemisphereLight { object as! HemisphereLight }
    @objc(initWithSkyColorHex:groundColorHex:intensity:)
    public init(skyColorHex: UInt32, groundColorHex: UInt32, intensity: CGFloat) {
        super.init(object: HemisphereLight(Color(Int(skyColorHex)), Color(Int(groundColorHex)), intensity))
    }
    @objc public var skyColorHex: UInt32 {
        get { UInt32(light.color.getHex()) }
        set { light.color.setHex(Int(newValue)) }
    }
    @objc public var groundColorHex: UInt32 {
        get { UInt32(light.groundColor.getHex()) }
        set { light.groundColor.setHex(Int(newValue)) }
    }
    @objc public var intensity: CGFloat {
        get { light.intensity }
        set { light.intensity = newValue }
    }
}

@objc(TSWSpotLight)
@MainActor
public final class TSWSpotLight: TSWObject3D {
    private var light: SpotLight { object as! SpotLight }
    @objc(initWithColorHex:intensity:distance:angle:penumbra:decay:)
    public init(
        colorHex: UInt32,
        intensity: CGFloat,
        distance: CGFloat,
        angle: CGFloat,
        penumbra: CGFloat,
        decay: CGFloat,
    ) {
        super.init(object: SpotLight(Color(Int(colorHex)), intensity, distance, angle, penumbra, decay))
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(light.color.getHex()) }
        set { light.color.setHex(Int(newValue)) }
    }
    @objc public var intensity: CGFloat {
        get { light.intensity }
        set { light.intensity = newValue }
    }
    @objc public var distance: CGFloat {
        get { light.distance }
        set { light.distance = newValue }
    }
    @objc public var angle: CGFloat {
        get { light.angle }
        set { light.angle = newValue }
    }
    @objc public var penumbra: CGFloat {
        get { light.penumbra }
        set { light.penumbra = newValue }
    }
    @objc public var decay: CGFloat {
        get { light.decay }
        set { light.decay = newValue }
    }
    @objc public var target: TSWObject3D { TSWObject3D(object: light.target) }
}

@objc(TSWRectAreaLight)
@MainActor
public final class TSWRectAreaLight: TSWObject3D {
    private var light: RectAreaLight { object as! RectAreaLight }
    @objc(initWithColorHex:intensity:width:height:)
    public init(colorHex: UInt32, intensity: CGFloat, width: CGFloat, height: CGFloat) {
        super.init(object: RectAreaLight(Color(Int(colorHex)), intensity, width, height))
    }
    @objc public var colorHex: UInt32 {
        get { UInt32(light.color.getHex()) }
        set { light.color.setHex(Int(newValue)) }
    }
    @objc public var intensity: CGFloat {
        get { light.intensity }
        set { light.intensity = newValue }
    }
    @objc public var width: CGFloat {
        get { light.width }
        set { light.width = newValue }
    }
    @objc public var height: CGFloat {
        get { light.height }
        set { light.height = newValue }
    }
}

@objc(TSWSky)
@MainActor
public final class TSWSky: TSWObject3D {
    private var sky: Sky { object as! Sky }

    public override init() {
        super.init(object: Sky())
    }

    @objc public var isSky: Bool { sky.isSky }

    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: sky.material) }
        set { sky.material = newValue.material }
    }

    @objc public var shaderName: String { Sky.SkyShader.name }

    @objc public var vertexShader: String { Sky.SkyShader.vertexShader }

    @objc public var fragmentShader: String { Sky.SkyShader.fragmentShader }
}
