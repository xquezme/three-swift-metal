import CoreGraphics
import Foundation
import ThreeSwift

extension TSWPerspectiveCamera {
    convenience init(camera: PerspectiveCamera) {
        self.init()
        self.object = camera
    }
}

@MainActor
private func wrapFrustum(_ frustum: Frustum) -> TSWFrustum {
    let wrapper = TSWFrustum()
    wrapper.value = frustum
    return wrapper
}

@MainActor
private func wrapSphericalHarmonics(_ value: SphericalHarmonics3) -> TSWSphericalHarmonics3 {
    let wrapper = TSWSphericalHarmonics3()
    wrapper.value = value
    return wrapper
}

// MARK: - ThreeObjects

@objc(TSWBindMode)
@MainActor
public final class TSWBindMode: NSObject {
    @objc public static let attached: String = BindMode.attached.rawValue
    @objc public static let detached: String = BindMode.detached.rawValue
}

@objc(TSWCameraView)
@MainActor
public final class TSWCameraView: NSObject {
    var value: CameraView

    public override init() {
        value = CameraView()
        super.init()
    }

    @objc(initWithEnabled:fullWidth:fullHeight:offsetX:offsetY:width:height:)
    public init(
        enabled: Bool,
        fullWidth: CGFloat,
        fullHeight: CGFloat,
        offsetX: CGFloat,
        offsetY: CGFloat,
        width: CGFloat,
        height: CGFloat,
    ) {
        value = CameraView(
            enabled: enabled,
            fullWidth: fullWidth,
            fullHeight: fullHeight,
            offsetX: offsetX,
            offsetY: offsetY,
            width: width,
            height: height,
        )
        super.init()
    }

    init(value: CameraView) {
        self.value = value
        super.init()
    }

    @objc public var enabled: Bool {
        get { value.enabled }
        set { value.enabled = newValue }
    }
    @objc public var fullWidth: CGFloat {
        get { value.fullWidth }
        set { value.fullWidth = newValue }
    }
    @objc public var fullHeight: CGFloat {
        get { value.fullHeight }
        set { value.fullHeight = newValue }
    }
    @objc public var offsetX: CGFloat {
        get { value.offsetX }
        set { value.offsetX = newValue }
    }
    @objc public var offsetY: CGFloat {
        get { value.offsetY }
        set { value.offsetY = newValue }
    }
    @objc public var width: CGFloat {
        get { value.width }
        set { value.width = newValue }
    }
    @objc public var height: CGFloat {
        get { value.height }
        set { value.height = newValue }
    }
}

@objc(TSWCamera)
@MainActor
public final class TSWCamera: TSWObject3D {
    var camera: Camera { object as! Camera }

    public override init() {
        super.init(object: Camera())
    }

    init(camera: Camera) {
        super.init(object: camera)
    }

    @objc public var matrixWorldInverse: TSWMatrix4 {
        get { TSWMatrix4(value: camera.matrixWorldInverse) }
        set { camera.matrixWorldInverse.copy(newValue.value) }
    }
    @objc public var projectionMatrix: TSWMatrix4 {
        get { TSWMatrix4(value: camera.projectionMatrix) }
        set { camera.projectionMatrix.copy(newValue.value) }
    }
    @objc public var projectionMatrixInverse: TSWMatrix4 {
        get { TSWMatrix4(value: camera.projectionMatrixInverse) }
        set { camera.projectionMatrixInverse.copy(newValue.value) }
    }
    @objc public var coordinateSystem: Int {
        get { camera.coordinateSystem.rawValue }
        set { camera.coordinateSystem = CoordinateSystem(rawValue: newValue) ?? WebGLCoordinateSystem }
    }
    @objc public var reversedDepth: Bool {
        get { camera.reversedDepth }
        set { camera.reversedDepth = newValue }
    }
}

@objc(TSWArrayCamera)
@MainActor
public final class TSWArrayCamera: TSWObject3D {
    private var arrayCamera: ArrayCamera { object as! ArrayCamera }

    public override init() {
        super.init(object: ArrayCamera())
    }

    @objc(initWithCameras:)
    public init(cameras: [TSWPerspectiveCamera]) {
        super.init(object: ArrayCamera(cameras.map(\.camera)))
    }

    @objc public var isMultiViewCamera: Bool {
        get { arrayCamera.isMultiViewCamera }
        set { arrayCamera.isMultiViewCamera = newValue }
    }
    @objc public var cameras: [TSWPerspectiveCamera] {
        get { arrayCamera.cameras.map { TSWPerspectiveCamera(camera: $0) } }
        set { arrayCamera.cameras = newValue.map(\.camera) }
    }
    @objc public var subCameras: [TSWPerspectiveCamera] {
        get { arrayCamera.subCameras.map { TSWPerspectiveCamera(camera: $0) } }
        set { arrayCamera.subCameras = newValue.map(\.camera) }
    }
    @objc public var perCameraFrustumCulled: Bool {
        get { arrayCamera.perCameraFrustumCulled }
        set { arrayCamera.perCameraFrustumCulled = newValue }
    }
    @objc public var fov: CGFloat {
        get { arrayCamera.fov }
        set {
            arrayCamera.fov = newValue
            arrayCamera.updateProjectionMatrix()
        }
    }
    @objc public var aspect: CGFloat {
        get { arrayCamera.aspect }
        set {
            arrayCamera.aspect = newValue
            arrayCamera.updateProjectionMatrix()
        }
    }
    @objc public var near: CGFloat {
        get { arrayCamera.near }
        set {
            arrayCamera.near = newValue
            arrayCamera.updateProjectionMatrix()
        }
    }
    @objc public var far: CGFloat {
        get { arrayCamera.far }
        set {
            arrayCamera.far = newValue
            arrayCamera.updateProjectionMatrix()
        }
    }
    @objc public var zoom: CGFloat {
        get { arrayCamera.zoom }
        set {
            arrayCamera.zoom = newValue
            arrayCamera.updateProjectionMatrix()
        }
    }
    @objc public func updateProjectionMatrix() { arrayCamera.updateProjectionMatrix() }
}

@objc(TSWClippingGroup)
@MainActor
public final class TSWClippingGroup: TSWObject3D {
    private var clippingGroup: ClippingGroup { object as! ClippingGroup }

    public override init() {
        super.init(object: ClippingGroup())
    }

    @objc public var clippingPlanes: [TSWPlane] {
        get { clippingGroup.clippingPlanes.map { TSWPlane(value: $0) } }
        set { clippingGroup.clippingPlanes = newValue.map(\.value) }
    }
    @objc public var enabled: Bool {
        get { clippingGroup.enabled }
        set { clippingGroup.enabled = newValue }
    }
    @objc public var clipIntersection: Bool {
        get { clippingGroup.clipIntersection }
        set { clippingGroup.clipIntersection = newValue }
    }
    @objc public var clipShadows: Bool {
        get { clippingGroup.clipShadows }
        set { clippingGroup.clipShadows = newValue }
    }
}

@objc(TSWColorEnvironment)
@MainActor
public final class TSWColorEnvironment: TSWObject3D {
    private var colorEnvironment: ColorEnvironment { object as! ColorEnvironment }

    public override init() {
        super.init(object: ColorEnvironment())
    }

    @objc(initWithColorHex:)
    public init(colorHex: UInt32) {
        super.init(object: ColorEnvironment(Int(colorHex)))
    }

    @objc(initWithColor:)
    public init(color: TSWColor) {
        super.init(object: ColorEnvironment(color: color.value))
    }

    @objc public var scene: TSWScene { TSWScene(scene: colorEnvironment) }
    @objc public func dispose() { colorEnvironment.dispose() }
}

@objc(TSWCubeCamera)
@MainActor
public final class TSWCubeCamera: TSWObject3D {
    private var cubeCamera: CubeCamera { object as! CubeCamera }

    public override init() {
        super.init(object: CubeCamera())
    }

    @objc(initWithNear:far:renderTarget:)
    public init(near: CGFloat, far: CGFloat, renderTarget: TSWRenderTarget?) {
        super.init(object: CubeCamera(near, far, renderTarget?.value))
    }

    @objc(initWithNear:far:)
    public convenience init(near: CGFloat, far: CGFloat) {
        self.init(near: near, far: far, renderTarget: nil)
    }

    init(cubeCamera: CubeCamera) {
        super.init(object: cubeCamera)
    }

    @objc public var renderTarget: TSWRenderTarget? {
        get { cubeCamera.renderTarget.map(TSWRenderTarget.init(value:)) }
        set { cubeCamera.renderTarget = newValue?.value }
    }
    @objc public var coordinateSystem: NSNumber? {
        get { cubeCamera.coordinateSystem.map { NSNumber(value: $0.rawValue) } }
        set { cubeCamera.coordinateSystem = newValue.flatMap { CoordinateSystem(rawValue: $0.intValue) } }
    }
    @objc public var activeMipmapLevel: Int {
        get { cubeCamera.activeMipmapLevel }
        set { cubeCamera.activeMipmapLevel = newValue }
    }
    @objc public var onRender: ((TSWCubeCamera, TSWScene, TSWPerspectiveCamera, Int) -> Void)? {
        get {
            guard let handler = cubeCamera.onRender else { return nil }
            return { camera, scene, face, faceIndex in
                handler(camera.cubeCamera, scene.scene, face.camera, faceIndex)
            }
        }
        set {
            if let newValue {
                cubeCamera.onRender = { camera, scene, face, faceIndex in
                    newValue(
                        TSWCubeCamera(cubeCamera: camera),
                        TSWScene(scene: scene),
                        TSWPerspectiveCamera(camera: face),
                        faceIndex,
                    )
                }
            } else {
                cubeCamera.onRender = nil
            }
        }
    }
    @objc public func updateCoordinateSystem() { cubeCamera.updateCoordinateSystem() }
    @objc(updateScene:)
    public func update(_ scene: TSWScene) { cubeCamera.update(scene.scene) }
    @objc(updateScene:renderHandler:)
    public func update(
        _ scene: TSWScene,
        renderHandler: @escaping (TSWScene, TSWPerspectiveCamera, Int) -> Void,
    ) {
        cubeCamera.update(scene.scene) { scene, camera, faceIndex in
            renderHandler(TSWScene(scene: scene), TSWPerspectiveCamera(camera: camera), faceIndex)
        }
    }
}

@objc(TSWLightShadow)
@MainActor
public class TSWLightShadow: NSObject {
    var value: LightShadow

    public override init() {
        value = LightShadow()
        super.init()
    }

    init(shadow: LightShadow) {
        value = shadow
        super.init()
    }

    static func wrap(_ shadow: LightShadow) -> TSWLightShadow {
        if let value = shadow as? SunLightShadow { return TSWSunLightShadow(sunLightShadow: value) }
        if let value = shadow as? SpotLightShadow { return TSWSpotLightShadow(spotShadow: value) }
        if let value = shadow as? PointLightShadow { return TSWPointLightShadow(pointShadow: value) }
        if let value = shadow as? DirectionalLightShadow { return TSWDirectionalLightShadow(directionalShadow: value) }
        return TSWLightShadow(shadow: shadow)
    }

    @objc public var camera: TSWCamera {
        get { TSWCamera(camera: value.camera) }
        set { value.camera = newValue.camera }
    }
    @objc public var intensity: CGFloat {
        get { value.intensity }
        set { value.intensity = newValue }
    }
    @objc public var bias: CGFloat {
        get { value.bias }
        set { value.bias = newValue }
    }
    @objc public var biasNode: AnyObject? {
        get { value.biasNode }
        set { value.biasNode = newValue }
    }
    @objc public var normalBias: CGFloat {
        get { value.normalBias }
        set { value.normalBias = newValue }
    }
    @objc public var radius: CGFloat {
        get { value.radius }
        set { value.radius = newValue }
    }
    @objc public var blurSamples: Int {
        get { value.blurSamples }
        set { value.blurSamples = newValue }
    }
    @objc public var mapSize: TSWVector2 {
        get { TSWVector2(value: value.mapSize) }
        set { value.mapSize.copy(newValue.value) }
    }
    @objc public var mapType: Int {
        get { value.mapType.rawValue }
        set { value.mapType = TextureDataType(rawValue: newValue) ?? UnsignedByteType }
    }
    @objc public var map: TSWRenderTarget? {
        get { value.map.map(TSWRenderTarget.init(value:)) }
        set { value.map = newValue?.value }
    }
    @objc public var mapPass: TSWRenderTarget? {
        get { value.mapPass.map(TSWRenderTarget.init(value:)) }
        set { value.mapPass = newValue?.value }
    }
    @objc public var matrix: TSWMatrix4 {
        get { TSWMatrix4(value: value.matrix) }
        set { value.matrix.copy(newValue.value) }
    }
    @objc public var autoUpdate: Bool {
        get { value.autoUpdate }
        set { value.autoUpdate = newValue }
    }
    @objc public var needsUpdate: Bool {
        get { value.needsUpdate }
        set { value.needsUpdate = newValue }
    }

    @objc public func getViewportCount() -> Int { value.getViewportCount() }
    @objc(cameraAt:) public func getCamera(_ viewportIndex: Int) -> TSWCamera {
        TSWCamera(camera: value.getCamera(viewportIndex))
    }
    @objc public func getFrustum() -> TSWFrustum {
        wrapFrustum(value.getFrustum())
    }
    @objc(updateMatricesWithLight:)
    public func updateMatrices(_ light: TSWObject3D) {
        if let lightObject = light.object as? Light {
            value.updateMatrices(lightObject)
        }
    }
    @objc(viewportAt:) public func getViewport(_ viewportIndex: Int) -> TSWVector4? {
        value.getViewport(viewportIndex).map(TSWVector4.init(value:))
    }
    @objc public func getFrameExtents() -> TSWVector2 {
        TSWVector2(value: value.getFrameExtents())
    }
    @objc public func dispose() { value.dispose() }
    @objc(copyWithSource:)
    @discardableResult
    public func copy(_ source: TSWLightShadow) -> TSWLightShadow {
        TSWLightShadow.wrap(value.copy(source.value))
    }
    @objc public func clone() -> TSWLightShadow {
        TSWLightShadow.wrap(value.clone())
    }
}

@objc(TSWDirectionalLightShadow)
@MainActor
public final class TSWDirectionalLightShadow: TSWLightShadow {
    public override init() {
        super.init(shadow: DirectionalLightShadow())
    }

    init(directionalShadow: DirectionalLightShadow) {
        super.init(shadow: directionalShadow)
    }
}

@objc(TSWPointLightShadow)
@MainActor
public final class TSWPointLightShadow: TSWLightShadow {
    public override init() {
        super.init(shadow: PointLightShadow())
    }

    init(pointShadow: PointLightShadow) {
        super.init(shadow: pointShadow)
    }
}

@objc(TSWSpotLightShadow)
@MainActor
public final class TSWSpotLightShadow: TSWLightShadow {
    private var spotShadow: SpotLightShadow { value as! SpotLightShadow }

    public override init() {
        super.init(shadow: SpotLightShadow())
    }

    init(spotShadow: SpotLightShadow) {
        super.init(shadow: spotShadow)
    }

    @objc public var focus: CGFloat {
        get { spotShadow.focus }
        set { spotShadow.focus = newValue }
    }
    @objc public var aspect: CGFloat {
        get { spotShadow.aspect }
        set { spotShadow.aspect = newValue }
    }
}

@objc(TSWSunLightShadow)
@MainActor
public final class TSWSunLightShadow: TSWLightShadow {
    private var sunShadow: SunLightShadow { value as! SunLightShadow }

    public override init() {
        super.init(shadow: SunLightShadow())
    }

    init(sunLightShadow: SunLightShadow) {
        super.init(shadow: sunLightShadow)
    }

    @objc public static var cascadeCount: Int { SunLightShadow.cascadeCount }
    @objc public static var cascadeFade: CGFloat { SunLightShadow.cascadeFade }
    @objc public var isSunLightShadow: Bool { sunShadow.isSunLightShadow }
    @objc public var cameras: [TSWObject3D] { sunShadow.cameras.map { TSWObject3D(object: $0) } }
    @objc public var matrices: [TSWMatrix4] { sunShadow.matrices.map(TSWMatrix4.init(value:)) }
    @objc public var frustums: [TSWFrustum] { sunShadow.frustums.map(wrapFrustum) }
    @objc public var cascadeSplits: [CGFloat] { sunShadow.cascadeSplits }
    @objc public var cascadeData: [TSWVector4] { sunShadow.cascadeData.map(TSWVector4.init(value:)) }
    @objc public var viewports: [TSWVector4] { sunShadow.viewports.map(TSWVector4.init(value:)) }

    @objc(matrixAt:) public func getMatrix(_ cascadeIndex: Int) -> TSWMatrix4 {
        TSWMatrix4(value: sunShadow.getMatrix(cascadeIndex))
    }
    @objc(frustumAt:) public func getFrustum(_ cascadeIndex: Int) -> TSWFrustum {
        wrapFrustum(sunShadow.getFrustum(cascadeIndex))
    }
    @objc(updateMatricesWithLight:viewCamera:)
    public func updateMatrices(light: TSWObject3D, viewCamera: TSWObject3D) {
        guard let sunLight = light.object as? SunLight, let camera = viewCamera.object as? Camera else { return }
        sunShadow.updateMatrices(light: sunLight, viewCamera: camera)
    }
}

@objc(TSWGaussianSplat)
@MainActor
public final class TSWGaussianSplat: TSWObject3D {
    private var splat: GaussianSplat { object as! GaussianSplat }

    public override init() {
        super.init(object: GaussianSplat())
    }

    @objc(initWithGeometry:)
    public convenience init(geometry: TSWGeometry) {
        self.init(geometry: geometry, autoSort: true)
    }

    @objc(initWithGeometry:autoSort:)
    public init(geometry: TSWGeometry, autoSort: Bool) {
        super.init(object: GaussianSplat(geometry.geometry, options: .init(autoSort: autoSort)))
    }

    @objc public var splatGeometry: TSWGeometry {
        get { TSWGeometry(geometry: splat.splatGeometry) }
        set { splat.splatGeometry = newValue.geometry }
    }
    @objc public var boundingBox: TSWBox3? {
        get { splat.boundingBox.map(TSWBox3.init(value:)) }
        set { splat.boundingBox = newValue?.value }
    }
    @objc public var boundingSphere: TSWSphere? {
        get { splat.boundingSphere.map(TSWSphere.init(value:)) }
        set { splat.boundingSphere = newValue?.value }
    }
    @objc public var autoSort: Bool {
        get { splat.autoSort }
        set { splat.autoSort = newValue }
    }
    @objc public var geometry: TSWGeometry {
        get { TSWGeometry(geometry: splat.geometry) }
        set { splat.geometry = newValue.geometry }
    }
    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: splat.material) }
        set { splat.material = newValue.material }
    }
    @objc public func computeBoundingBox() { splat.computeBoundingBox() }
    @objc public func computeBoundingSphere() { splat.computeBoundingSphere() }
}

@objc(TSWLight)
@MainActor
public final class TSWLight: TSWObject3D {
    private var light: Light { object as! Light }

    public override init() {
        super.init(object: Light())
    }

    @objc(initWithColorHex:intensity:)
    public init(colorHex: UInt32, intensity: CGFloat) {
        super.init(object: Light(Color(Int(colorHex)), intensity))
    }

    init(light: Light) {
        super.init(object: light)
    }

    @objc public var colorHex: UInt32 {
        get { UInt32(light.color.getHex()) }
        set { light.color.setHex(Int(newValue)) }
    }
    @objc public var color: TSWColor {
        get { TSWColor(value: light.color) }
        set { light.color = newValue.value }
    }
    @objc public var intensity: CGFloat {
        get { light.intensity }
        set { light.intensity = newValue }
    }
}

@objc(TSWLightProbe)
@MainActor
public final class TSWLightProbe: TSWObject3D {
    private var probe: LightProbe { object as! LightProbe }

    public override init() {
        super.init(object: LightProbe())
    }

    @objc(initWithSH:intensity:)
    public init(sh: TSWSphericalHarmonics3, intensity: CGFloat) {
        super.init(object: LightProbe(sh.value, intensity))
    }

    @objc public var colorHex: UInt32 {
        get { UInt32(probe.color.getHex()) }
        set { probe.color.setHex(Int(newValue)) }
    }
    @objc public var color: TSWColor {
        get { TSWColor(value: probe.color) }
        set { probe.color = newValue.value }
    }
    @objc public var intensity: CGFloat {
        get { probe.intensity }
        set { probe.intensity = newValue }
    }
    @objc public var sh: TSWSphericalHarmonics3 {
        get { wrapSphericalHarmonics(probe.sh) }
        set { probe.sh = newValue.value }
    }
}

@objc(TSWSunLight)
@MainActor
public final class TSWSunLight: TSWObject3D {
    private var sun: SunLight { object as! SunLight }

    public override init() {
        super.init(object: SunLight())
    }

    @objc(initWithColorHex:intensity:)
    public init(colorHex: UInt32, intensity: CGFloat) {
        super.init(object: SunLight(Color(Int(colorHex)), intensity))
    }

    @objc public var isSunLight: Bool { sun.isSunLight }
    @objc public var colorHex: UInt32 {
        get { UInt32(sun.color.getHex()) }
        set { sun.color.setHex(Int(newValue)) }
    }
    @objc public var color: TSWColor {
        get { TSWColor(value: sun.color) }
        set { sun.color = newValue.value }
    }
    @objc public var intensity: CGFloat {
        get { sun.intensity }
        set { sun.intensity = newValue }
    }
    @objc public var shadow: TSWSunLightShadow {
        get { TSWSunLightShadow(sunLightShadow: sun.shadow) }
        set { sun.shadow = (newValue.value as? SunLightShadow) ?? SunLightShadow() }
    }
    @objc public func dispose() { sun.dispose() }
}

@objc(TSWMeshSurfaceSampler)
@MainActor
public final class TSWMeshSurfaceSampler: NSObject {
    let sampler: MeshSurfaceSampler

    public override convenience init() {
        self.init(mesh: TSWMesh())
    }

    @objc(initWithMesh:)
    public init(mesh: TSWMesh) {
        sampler = MeshSurfaceSampler(mesh.mesh)
        super.init()
    }

    @objc public var geometry: TSWGeometry { TSWGeometry(geometry: sampler.geometry) }
    @objc public var randomFunction: () -> CGFloat {
        get { sampler.randomFunction }
        set { sampler.randomFunction = newValue }
    }
    @objc public var indexAttribute: TSWBufferAttribute? {
        sampler.indexAttribute.map(TSWBufferAttribute.init(attribute:))
    }
    @objc public var positionAttribute: TSWBufferAttribute? {
        sampler.positionAttribute.map(TSWBufferAttribute.init(attribute:))
    }
    @objc public var normalAttribute: TSWBufferAttribute? {
        sampler.normalAttribute.map(TSWBufferAttribute.init(attribute:))
    }
    @objc public var colorAttribute: TSWBufferAttribute? {
        sampler.colorAttribute.map(TSWBufferAttribute.init(attribute:))
    }
    @objc public var uvAttribute: TSWBufferAttribute? {
        sampler.uvAttribute.map(TSWBufferAttribute.init(attribute:))
    }
    @objc public var weightAttribute: TSWBufferAttribute? {
        get { sampler.weightAttribute.map(TSWBufferAttribute.init(attribute:)) }
        set { sampler.weightAttribute = newValue?.attribute }
    }
    @objc public var hasDistribution: Bool { sampler.distribution != nil }
    @objc public var distribution: [CGFloat] {
        get { sampler.distribution ?? [] }
        set { sampler.distribution = newValue }
    }

    @objc(setWeightAttributeName:)
    @discardableResult
    public func useWeightAttribute(_ name: String?) -> TSWMeshSurfaceSampler {
        _ = sampler.setWeightAttribute(name)
        return self
    }
    @objc public func build() -> TSWMeshSurfaceSampler {
        _ = sampler.build()
        return self
    }
    @objc(setRandomGenerator:)
    @discardableResult
    public func setRandomGenerator(_ randomFunction: @escaping () -> CGFloat) -> TSWMeshSurfaceSampler {
        _ = sampler.setRandomGenerator(randomFunction)
        return self
    }
    @objc(samplePosition:)
    @discardableResult
    public func samplePosition(_ target: TSWVector3) -> TSWMeshSurfaceSampler {
        var position = target.value
        _ = sampler.sample(&position)
        target.value = position
        return self
    }
    @objc(samplePosition:normal:)
    @discardableResult
    public func samplePosition(_ target: TSWVector3, normal targetNormal: TSWVector3) -> TSWMeshSurfaceSampler {
        var position = target.value
        var normal = targetNormal.value
        _ = sampler.sample(&position, &normal)
        target.value = position
        targetNormal.value = normal
        return self
    }
    @objc(samplePosition:normal:color:)
    @discardableResult
    public func samplePosition(
        _ target: TSWVector3,
        normal targetNormal: TSWVector3,
        color targetColor: TSWColor,
    ) -> TSWMeshSurfaceSampler {
        var position = target.value
        var normal = targetNormal.value
        var color = targetColor.value
        _ = sampler.sample(&position, &normal, &color)
        target.value = position
        targetNormal.value = normal
        targetColor.value = color
        return self
    }
    @objc(samplePosition:normal:color:uv:)
    @discardableResult
    public func samplePosition(
        _ target: TSWVector3,
        normal targetNormal: TSWVector3,
        color targetColor: TSWColor,
        uv targetUV: TSWVector2,
    ) -> TSWMeshSurfaceSampler {
        var position = target.value
        var normal = targetNormal.value
        var color = targetColor.value
        var uv = targetUV.value
        _ = sampler.sample(&position, &normal, &color, &uv)
        target.value = position
        targetNormal.value = normal
        targetColor.value = color
        targetUV.value = uv
        return self
    }
}

@objc(TSWSceneBackground)
@MainActor
public final class TSWSceneBackground: NSObject {
    var value: (any SceneBackground)?

    public override init() {
        value = nil
        super.init()
    }

    init(value: (any SceneBackground)?) {
        self.value = value
        super.init()
    }

    @objc(initWithColor:)
    public init(color: TSWColor) {
        value = color.value
        super.init()
    }

    @objc(initWithTexture:)
    public init(texture: TSWTexture) {
        value = texture.texture
        super.init()
    }

    @objc public var isColor: Bool { value is Color }
    @objc public var isTexture: Bool { value is Texture }
    @objc public var color: TSWColor? { (value as? Color).map(TSWColor.init(value:)) }
    @objc public var texture: TSWTexture? { (value as? Texture).map(TSWTexture.init(texture:)) }
    @objc public func cloneBackground() -> TSWSceneBackground {
        TSWSceneBackground(value: value?.cloneBackground())
    }
}

@objc(TSWSceneFog)
@MainActor
public final class TSWSceneFog: NSObject {
    var value: (any SceneFog)?

    public override init() {
        value = nil
        super.init()
    }

    init(value: (any SceneFog)?) {
        self.value = value
        super.init()
    }

    @objc(initWithFog:)
    public init(fog: TSWFog) {
        value = fog.fog
        super.init()
    }

    @objc(initWithFogExp2:)
    public init(fogExp2: TSWFogExp2) {
        value = fogExp2.fog
        super.init()
    }

    @objc public var name: String {
        get { value?.name ?? "" }
        set { value?.name = newValue }
    }
    @objc public var color: TSWColor {
        get { TSWColor(value: value?.color ?? Color()) }
        set { value?.color = newValue.value }
    }
    @objc public func cloneFog() -> TSWSceneFog? {
        value.map { TSWSceneFog(value: $0.cloneFog()) }
    }
    @objc public var json: [String: Any] { value?.toJSON() ?? [:] }
}

@objc(TSWShadowMesh)
@MainActor
public final class TSWShadowMesh: TSWObject3D {
    private var shadow: ShadowMesh { object as! ShadowMesh }

    public override init() {
        super.init(object: ShadowMesh())
    }

    @objc(initWithMesh:)
    public init(mesh: TSWMesh) {
        super.init(object: ShadowMesh(mesh: mesh.mesh))
    }

    @objc public var meshMatrix: TSWMatrix4 {
        get { TSWMatrix4(value: shadow.meshMatrix) }
        set { shadow.meshMatrix.copy(newValue.value) }
    }
    @objc(updateWithPlane:lightPosition4D:)
    public func update(plane: TSWPlane, lightPosition4D: TSWVector4) {
        shadow.update(plane: plane.value, lightPosition4D: lightPosition4D.value)
    }
}

@objc(TSWStereoCamera)
@MainActor
public final class TSWStereoCamera: NSObject {
    let value: StereoCamera

    public override init() {
        value = StereoCamera()
        super.init()
    }

    init(value: StereoCamera) {
        self.value = value
        super.init()
    }

    @objc public var type: String {
        get { value.type }
        set { value.type = newValue }
    }
    @objc public var aspect: CGFloat {
        get { value.aspect }
        set { value.aspect = newValue }
    }
    @objc public var eyeSep: CGFloat {
        get { value.eyeSep }
        set { value.eyeSep = newValue }
    }
    @objc public var cameraL: TSWPerspectiveCamera { TSWPerspectiveCamera(camera: value.cameraL) }
    @objc public var cameraR: TSWPerspectiveCamera { TSWPerspectiveCamera(camera: value.cameraR) }
    @objc(updateWithCamera:)
    public func update(_ camera: TSWPerspectiveCamera) {
        value.update(camera.camera)
    }
}

@objc(TSWBatchedMeshError)
@MainActor
public final class TSWBatchedMeshError: NSObject {
    private let value: BatchedMeshError?

    public override init() {
        value = nil
        super.init()
    }

    init(value: BatchedMeshError) {
        self.value = value
        super.init()
    }

    @objc(initWithMessage:)
    public init(message: String) {
        value = nil
        self.message = message
        super.init()
    }

    private var message: String = ""

    @objc public var errorDescription: String {
        value?.errorDescription ?? message
    }
    @objc public var localizedDescription: String { errorDescription }
    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: errorDescription])
    }
}

@objc(TSWBatchedMeshSortItem)
@MainActor
public final class TSWBatchedMeshSortItem: NSObject {
    var value: BatchedMesh.SortItem

    public override init() {
        value = BatchedMesh.SortItem()
        super.init()
    }

    @objc(initWithStart:count:z:index:)
    public init(start: Int, count: Int, z: CGFloat, index: Int) {
        value = BatchedMesh.SortItem(start: start, count: count, z: z, index: index)
        super.init()
    }

    init(value: BatchedMesh.SortItem) {
        self.value = value
        super.init()
    }

    @objc public var start: Int {
        get { value.start }
        set { value.start = newValue }
    }
    @objc public var count: Int {
        get { value.count }
        set { value.count = newValue }
    }
    @objc public var z: CGFloat {
        get { value.z }
        set { value.z = newValue }
    }
    @objc public var index: Int {
        get { value.index }
        set { value.index = newValue }
    }
}

@objc(TSWBatchedMeshGeometryRange)
@MainActor
public final class TSWBatchedMeshGeometryRange: NSObject {
    var value: BatchedMesh.GeometryRange

    public override init() {
        value = BatchedMesh.GeometryRange()
        super.init()
    }

    init(value: BatchedMesh.GeometryRange) {
        self.value = value
        super.init()
    }

    @objc public var vertexStart: Int {
        get { value.vertexStart }
        set { value.vertexStart = newValue }
    }
    @objc public var vertexCount: Int {
        get { value.vertexCount }
        set { value.vertexCount = newValue }
    }
    @objc public var reservedVertexCount: Int {
        get { value.reservedVertexCount }
        set { value.reservedVertexCount = newValue }
    }
    @objc public var indexStart: Int {
        get { value.indexStart }
        set { value.indexStart = newValue }
    }
    @objc public var indexCount: Int {
        get { value.indexCount }
        set { value.indexCount = newValue }
    }
    @objc public var reservedIndexCount: Int {
        get { value.reservedIndexCount }
        set { value.reservedIndexCount = newValue }
    }
    @objc public var start: Int {
        get { value.start }
        set { value.start = newValue }
    }
    @objc public var count: Int {
        get { value.count }
        set { value.count = newValue }
    }
}

@objc(TSWBatchedMesh)
@MainActor
public final class TSWBatchedMesh: TSWObject3D {
    private var batched: BatchedMesh { object as! BatchedMesh }

    public override init() {
        super.init(object: BatchedMesh())
    }

    @objc(initWithMaxInstanceCount:maxVertexCount:maxIndexCount:material:)
    public init(
        maxInstanceCount: Int,
        maxVertexCount: Int,
        maxIndexCount: Int,
        material: TSWMaterial,
    ) {
        super.init(
            object: BatchedMesh(maxInstanceCount, maxVertexCount, maxIndexCount, material.material)
        )
    }

    @objc(initWithMaxInstanceCount:maxVertexCount:material:)
    public init(maxInstanceCount: Int, maxVertexCount: Int, material: TSWMaterial) {
        super.init(object: BatchedMesh(maxInstanceCount, maxVertexCount, material.material))
    }

    @objc(initWithMaxInstanceCount:maxVertexCount:maxIndexCount:materials:)
    public init(
        maxInstanceCount: Int,
        maxVertexCount: Int,
        maxIndexCount: Int,
        materials: [TSWMaterial],
    ) {
        super.init(
            object: BatchedMesh(
                maxInstanceCount,
                maxVertexCount,
                maxIndexCount,
                materials.map(\.material),
            )
        )
    }

    @objc public var perObjectFrustumCulled: Bool {
        get { batched.perObjectFrustumCulled }
        set { batched.perObjectFrustumCulled = newValue }
    }
    @objc public var sortObjects: Bool {
        get { batched.sortObjects }
        set { batched.sortObjects = newValue }
    }
    @objc public var boundingBox: TSWBox3? {
        get { batched.boundingBox.map(TSWBox3.init(value:)) }
        set { batched.boundingBox = newValue?.value }
    }
    @objc public var boundingSphere: TSWSphere? {
        get { batched.boundingSphere.map(TSWSphere.init(value:)) }
        set { batched.boundingSphere = newValue?.value }
    }
    @objc public var maxInstanceCount: Int { batched.maxInstanceCount }
    @objc public var maxVertexCount: Int { batched.maxVertexCount }
    @objc public var maxIndexCount: Int { batched.maxIndexCount }
    @objc public var instanceCount: Int { batched.instanceCount }
    @objc public var geometryCount: Int { batched.geometryCount }
    @objc public var unusedVertexCount: Int { batched.unusedVertexCount }
    @objc public var unusedIndexCount: Int { batched.unusedIndexCount }
    @objc public var multiDrawCount: Int { batched.multiDrawCount }
    @objc public var mergedDrawCount: Int { batched.mergedDrawCount }
    @objc public var multiDrawBytesPerElement: Int { batched.multiDrawBytesPerElement }
    @objc public var multiDrawStarts: [Int] { batched.multiDrawStarts }
    @objc public var multiDrawCounts: [Int] { batched.multiDrawCounts }
    @objc public var mergedDrawStarts: [Int] { batched.mergedDrawStarts }
    @objc public var mergedDrawCounts: [Int] { batched.mergedDrawCounts }
    @objc public var mergedDrawInstanceCounts: [Int] { batched.mergedDrawInstanceCounts }
    @objc public var indirectInstanceIds: [Int] { batched.indirectInstanceIds }

    @objc public var geometry: TSWGeometry {
        get { TSWGeometry(geometry: batched.geometry) }
        set { batched.geometry = newValue.geometry }
    }
    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: batched.material) }
        set { batched.material = newValue.material }
    }

    @objc(setCustomSort:)
    @discardableResult
    public func setCustomSort(
        _ block: (([TSWBatchedMeshSortItem], TSWCamera) -> [TSWBatchedMeshSortItem])?
    ) -> TSWBatchedMesh {
        if let block {
            batched.customSort = { list, camera in
                let wrapped = list.map(TSWBatchedMeshSortItem.init(value:))
                let sorted = block(wrapped, TSWCamera(camera: camera))
                list = sorted.map(\.value)
            }
        } else {
            batched.customSort = nil
        }
        return self
    }

    @objc(validateInstanceId:error:)
    public func validateInstanceId(_ instanceId: Int) throws {
        try batched.validateInstanceId(instanceId)
    }
    @objc(validateGeometryId:error:)
    public func validateGeometryId(_ geometryId: Int) throws {
        try batched.validateGeometryId(geometryId)
    }
    @objc public func computeBoundingBox() { batched.computeBoundingBox() }
    @objc public func computeBoundingSphere() { batched.computeBoundingSphere() }

    @objc(addInstance:error:)
    public func addInstance(_ geometryId: Int) throws -> NSNumber {
        NSNumber(value: try batched.addInstance(geometryId))
    }
    @objc(addGeometry:reservedVertexCount:reservedIndexCount:error:)
    public func addGeometry(
        _ geometry: TSWGeometry,
        reservedVertexCount: Int,
        reservedIndexCount: Int,
    ) throws -> NSNumber {
        NSNumber(value: try batched.addGeometry(geometry.geometry, reservedVertexCount, reservedIndexCount))
    }
    @objc(addGeometry:error:)
    public func addGeometry(_ geometry: TSWGeometry) throws -> NSNumber {
        NSNumber(value: try batched.addGeometry(geometry.geometry))
    }
    @objc(setGeometryAt:geometry:error:)
    public func setGeometryAt(_ geometryId: Int, _ geometry: TSWGeometry) throws -> NSNumber {
        NSNumber(value: try batched.setGeometryAt(geometryId, geometry.geometry))
    }
    @objc(deleteGeometry:)
    @discardableResult
    public func deleteGeometry(_ geometryId: Int) -> TSWBatchedMesh {
        _ = batched.deleteGeometry(geometryId)
        return self
    }
    @objc(deleteInstance:error:)
    @discardableResult
    public func deleteInstance(_ instanceId: Int) throws -> TSWBatchedMesh {
        _ = try batched.deleteInstance(instanceId)
        return self
    }
    @objc public func optimize() -> TSWBatchedMesh {
        _ = batched.optimize()
        return self
    }
    @objc(boundingBoxAt:) public func getBoundingBoxAt(_ geometryId: Int) -> TSWBox3? {
        batched.getBoundingBoxAt(geometryId).map(TSWBox3.init(value:))
    }
    @objc(boundingSphereAt:) public func getBoundingSphereAt(_ geometryId: Int) -> TSWSphere? {
        batched.getBoundingSphereAt(geometryId).map(TSWSphere.init(value:))
    }
    @objc(setMatrixAt:matrix:error:)
    @discardableResult
    public func setMatrixAt(_ instanceId: Int, _ matrix: TSWMatrix4) throws -> TSWBatchedMesh {
        _ = try batched.setMatrixAt(instanceId, matrix.value)
        return self
    }
    @objc(getMatrixAt:error:)
    public func getMatrixAt(_ instanceId: Int) throws -> TSWMatrix4 {
        let matrix = try batched.getMatrixAt(instanceId)
        let wrapper = TSWMatrix4()
        wrapper.value = matrix
        return wrapper
    }
    @objc(setColorAt:color:error:)
    @discardableResult
    public func setColorAt(_ instanceId: Int, color: TSWColor) throws -> TSWBatchedMesh {
        _ = try batched.setColorAt(instanceId, color.value)
        return self
    }
    @objc(setColorAt:vector4:error:)
    @discardableResult
    public func setColorAt(_ instanceId: Int, vector4: TSWVector4) throws -> TSWBatchedMesh {
        _ = try batched.setColorAt(instanceId, vector4.value)
        return self
    }
    @objc(getColorAt:error:)
    public func getColorAt(_ instanceId: Int) throws -> TSWColor {
        TSWColor(value: try batched.getColorAt(instanceId))
    }
    @objc(getColorVectorAt:error:)
    public func getColorVectorAt(_ instanceId: Int) throws -> TSWVector4 {
        var vector = Vector4()
        _ = try batched.getColorAt(instanceId, &vector)
        return TSWVector4(value: vector)
    }
    @objc(setVisibleAt:visible:error:)
    @discardableResult
    public func setVisibleAt(_ instanceId: Int, _ visible: Bool) throws -> TSWBatchedMesh {
        _ = try batched.setVisibleAt(instanceId, visible)
        return self
    }
    @objc(getVisibleAt:error:)
    public func getVisibleAt(_ instanceId: Int) throws -> NSNumber {
        NSNumber(value: try batched.getVisibleAt(instanceId))
    }
    @objc(isVisibleAt:error:)
    public func isVisibleAt(_ instanceId: Int) throws -> NSNumber {
        NSNumber(value: try batched.isVisibleAt(instanceId))
    }
    @objc(setGeometryIdAt:geometryId:error:)
    @discardableResult
    public func setGeometryIdAt(_ instanceId: Int, _ geometryId: Int) throws -> TSWBatchedMesh {
        _ = try batched.setGeometryIdAt(instanceId, geometryId)
        return self
    }
    @objc(getGeometryIdAt:error:)
    public func getGeometryIdAt(_ instanceId: Int) throws -> NSNumber {
        NSNumber(value: try batched.getGeometryIdAt(instanceId))
    }
    @objc(getGeometryRangeAt:error:)
    public func getGeometryRangeAt(_ geometryId: Int) throws -> TSWBatchedMeshGeometryRange {
        TSWBatchedMeshGeometryRange(value: try batched.getGeometryRangeAt(geometryId))
    }
    @objc(setInstanceCount:error:)
    public func setInstanceCount(_ maxInstanceCount: Int) throws {
        try batched.setInstanceCount(maxInstanceCount)
    }
    @objc(setGeometrySizeWithMaxVertexCount:maxIndexCount:error:)
    public func setGeometrySize(_ maxVertexCount: Int, _ maxIndexCount: Int) throws {
        try batched.setGeometrySize(maxVertexCount, maxIndexCount)
    }
    @objc(updateDrawParametersWithCamera:geometry:material:drawFormat:)
    @discardableResult
    public func updateDrawParameters(
        _ camera: TSWCamera,
        geometry: TSWGeometry?,
        material: TSWMaterial?,
        drawFormat: Int,
    ) -> TSWBatchedMesh {
        _ = batched.updateDrawParameters(
            camera.camera,
            geometry?.geometry,
            material?.material,
            drawFormat == 1 ? .merged : .multiDraw,
        )
        return self
    }
}

@objc(TSWWebXRPose)
@MainActor
public final class TSWWebXRPose: NSObject {
    var value: WebXRPose

    public override init() {
        value = WebXRPose()
        super.init()
    }

    @objc(initWithTransform:linearVelocity:angularVelocity:radius:)
    public init(
        transform: TSWMatrix4,
        linearVelocity: TSWVector3?,
        angularVelocity: TSWVector3?,
        radius: NSNumber?,
    ) {
        value = WebXRPose(
            transform: transform.value,
            linearVelocity: linearVelocity?.value,
            angularVelocity: angularVelocity?.value,
            radius: radius.map { CGFloat($0.doubleValue) },
        )
        super.init()
    }

    init(value: WebXRPose) {
        self.value = value
        super.init()
    }

    @objc public var transform: TSWMatrix4 {
        get { TSWMatrix4(value: value.transform) }
        set { value.transform = newValue.value }
    }
    @objc public var linearVelocity: TSWVector3? {
        get { value.linearVelocity.map(TSWVector3.init(value:)) }
        set { value.linearVelocity = newValue?.value }
    }
    @objc public var angularVelocity: TSWVector3? {
        get { value.angularVelocity.map(TSWVector3.init(value:)) }
        set { value.angularVelocity = newValue?.value }
    }
    @objc public var radius: NSNumber? {
        get { value.radius.map { NSNumber(value: $0) } }
        set { value.radius = newValue.map { CGFloat($0.doubleValue) } }
    }
}

@objc(TSWWebXRInputState)
@MainActor
public final class TSWWebXRInputState: NSObject {
    var value: WebXRInputState

    public override init() {
        value = WebXRInputState()
        super.init()
    }

    @objc(initWithPinching:)
    public init(pinching: Bool) {
        value = WebXRInputState(pinching: pinching)
        super.init()
    }

    init(value: WebXRInputState) {
        self.value = value
        super.init()
    }

    @objc public var pinching: Bool {
        get { value.pinching }
        set { value.pinching = newValue }
    }
}

@objc(TSWWebXRInputSource)
@MainActor
public final class TSWWebXRInputSource: NSObject {
    var value: WebXRInputSource

    public override init() {
        value = WebXRInputSource()
        super.init()
    }

    @objc(
        initWithHandedness:
        hasHand:
        targetRayPose:
        gripPose:
        jointPoses:
        isVisibilityBlurred:
        profile:
        targetRayMode:
        hasGamepad:
    )
    public init(
        handedness: String,
        hasHand: Bool,
        targetRayPose: TSWWebXRPose?,
        gripPose: TSWWebXRPose?,
        jointPoses: [String: TSWWebXRPose],
        isVisibilityBlurred: Bool,
        profile: String,
        targetRayMode: String,
        hasGamepad: Bool,
    ) {
        value = WebXRInputSource(
            handedness: handedness,
            hasHand: hasHand,
            targetRayPose: targetRayPose?.value,
            gripPose: gripPose?.value,
            jointPoses: jointPoses.mapValues(\.value),
            isVisibilityBlurred: isVisibilityBlurred,
            profile: profile,
            targetRayMode: targetRayMode,
            hasGamepad: hasGamepad,
        )
        super.init()
    }

    init(value: WebXRInputSource) {
        self.value = value
        super.init()
    }

    @objc public var handedness: String {
        get { value.handedness }
        set { value.handedness = newValue }
    }
    @objc public var hasHand: Bool {
        get { value.hasHand }
        set { value.hasHand = newValue }
    }
    @objc public var targetRayPose: TSWWebXRPose? {
        get { value.targetRayPose.map(TSWWebXRPose.init(value:)) }
        set { value.targetRayPose = newValue?.value }
    }
    @objc public var gripPose: TSWWebXRPose? {
        get { value.gripPose.map(TSWWebXRPose.init(value:)) }
        set { value.gripPose = newValue?.value }
    }
    @objc public var jointPoses: [String: TSWWebXRPose] {
        get { value.jointPoses.mapValues(TSWWebXRPose.init(value:)) }
        set { value.jointPoses = newValue.mapValues(\.value) }
    }
    @objc public var isVisibilityBlurred: Bool {
        get { value.isVisibilityBlurred }
        set { value.isVisibilityBlurred = newValue }
    }
    @objc public var profile: String {
        get { value.profile }
        set { value.profile = newValue }
    }
    @objc public var targetRayMode: String {
        get { value.targetRayMode }
        set { value.targetRayMode = newValue }
    }
    @objc public var hasGamepad: Bool {
        get { value.hasGamepad }
        set { value.hasGamepad = newValue }
    }
}

@objc(TSWWebXRControllerSpace)
@MainActor
public final class TSWWebXRControllerSpace: TSWObject3D {
    private var controllerSpace: WebXRControllerSpace { object as! WebXRControllerSpace }

    public override init() {
        super.init(object: WebXRControllerSpace())
    }

    init(space: WebXRControllerSpace) {
        super.init(object: space)
    }

    @objc public var joints: [String: TSWObject3D] {
        get { controllerSpace.joints.mapValues { TSWObject3D(object: $0) } }
        set { controllerSpace.joints = newValue.mapValues { ($0.object as? Group) ?? Group() } }
    }
    @objc public var inputState: TSWWebXRInputState {
        get { TSWWebXRInputState(value: controllerSpace.inputState) }
        set { controllerSpace.inputState = newValue.value }
    }
    @objc public var hasLinearVelocity: Bool {
        get { controllerSpace.hasLinearVelocity }
        set { controllerSpace.hasLinearVelocity = newValue }
    }
    @objc public var linearVelocity: TSWVector3 {
        get { TSWVector3(value: controllerSpace.linearVelocity) }
        set { controllerSpace.linearVelocity.copy(newValue.value) }
    }
    @objc public var hasAngularVelocity: Bool {
        get { controllerSpace.hasAngularVelocity }
        set { controllerSpace.hasAngularVelocity = newValue }
    }
    @objc public var angularVelocity: TSWVector3 {
        get { TSWVector3(value: controllerSpace.angularVelocity) }
        set { controllerSpace.angularVelocity.copy(newValue.value) }
    }
    @objc public var eventsEnabled: Bool {
        get { controllerSpace.eventsEnabled }
        set { controllerSpace.eventsEnabled = newValue }
    }
    @objc public var jointRadius: CGFloat {
        get { controllerSpace.jointRadius }
        set { controllerSpace.jointRadius = newValue }
    }
    @objc public var jointName: String {
        get { controllerSpace.jointName }
        set { controllerSpace.jointName = newValue }
    }
    @objc public var handedness: String {
        get { controllerSpace.handedness }
        set { controllerSpace.handedness = newValue }
    }
}

@objc(TSWWebXRController)
@MainActor
public final class TSWWebXRController: NSObject {
    let value: WebXRController

    public override init() {
        value = WebXRController()
        super.init()
    }

    @objc public func getHandSpace() -> TSWWebXRControllerSpace {
        TSWWebXRControllerSpace(space: value.getHandSpace())
    }
    @objc public func getTargetRaySpace() -> TSWWebXRControllerSpace {
        TSWWebXRControllerSpace(space: value.getTargetRaySpace())
    }
    @objc public func getGripSpace() -> TSWWebXRControllerSpace {
        TSWWebXRControllerSpace(space: value.getGripSpace())
    }
    @objc(dispatchEvent:)
    @discardableResult
    public func dispatchEvent(_ event: TSWEvent) -> TSWWebXRController {
        _ = value.dispatchEvent(event.value)
        return self
    }
    @objc(connect:)
    @discardableResult
    public func connect(_ inputSource: TSWWebXRInputSource?) -> TSWWebXRController {
        _ = value.connect(inputSource?.value)
        return self
    }
    @objc(disconnect:)
    @discardableResult
    public func disconnect(_ inputSource: TSWWebXRInputSource?) -> TSWWebXRController {
        _ = value.disconnect(inputSource?.value)
        return self
    }
    @objc(update:)
    @discardableResult
    public func update(_ inputSource: TSWWebXRInputSource?) -> TSWWebXRController {
        _ = value.update(inputSource?.value)
        return self
    }
}
