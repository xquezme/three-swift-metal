import CoreGraphics
import Foundation
import ThreeSwift

// MARK: - ThreeAnimation

@objc(TSWLoopMode)
@MainActor
public final class TSWLoopMode: NSObject {
    @objc public static let once: Int = LoopMode.once.rawValue
    @objc(repeatMode) public static let repeatLoop: Int = LoopMode.repeat.rawValue
    @objc public static let pingPong: Int = LoopMode.pingPong.rawValue
}

@objc(TSWInterpolationMode)
@MainActor
public final class TSWInterpolationMode: NSObject {
    @objc public static let discrete: Int = InterpolationMode.discrete.rawValue
    @objc public static let linear: Int = InterpolationMode.linear.rawValue
    @objc public static let smooth: Int = InterpolationMode.smooth.rawValue
    @objc public static let bezier: Int = InterpolationMode.bezier.rawValue
}

@objc(TSWAnimationBlendMode)
@MainActor
public final class TSWAnimationBlendMode: NSObject {
    @objc public static let normal: Int = AnimationBlendMode.normal.rawValue
    @objc public static let additive: Int = AnimationBlendMode.additive.rawValue
}

@objc(TSWAnimationError)
@MainActor
public final class TSWAnimationError: NSObject {
    private let value: AnimationError?

    public override init() {
        value = AnimationError("")
        super.init()
    }

    @objc(initWithMessage:)
    public init(message: String) {
        value = AnimationError(message)
        super.init()
    }

    init(value: AnimationError) {
        self.value = value
        super.init()
    }

    @objc public var message: String { value?.message ?? "" }
    @objc public var errorDescription: String { message }
    @objc public var localizedDescription: String { message }
    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}

@objc(TSWAnimationRoot)
@MainActor
public final class TSWAnimationRoot: NSObject {
    var value: (any AnimationRoot)?

    public override init() {
        value = nil
        super.init()
    }

    init(value: (any AnimationRoot)?) {
        self.value = value
        super.init()
    }

    @objc(initWithObject:)
    public convenience init(object: TSWObject3D) {
        self.init(value: object.object)
    }

    @objc(initWithGroup:)
    public convenience init(group: TSWAnimationObjectGroup) {
        self.init(value: group.value)
    }

    @objc public var uuid: String { value?.uuid ?? "" }
}

@objc(TSWPropertyBindingParsedPath)
@MainActor
public final class TSWPropertyBindingParsedPath: NSObject {
    var value: PropertyBinding.ParsedPath

    public override init() {
        value = PropertyBinding.ParsedPath(propertyName: "")
        super.init()
    }

    @objc(initWithNodeName:objectName:objectIndex:propertyName:propertyIndex:)
    public init(
        nodeName: String?,
        objectName: String?,
        objectIndex: String?,
        propertyName: String,
        propertyIndex: String?,
    ) {
        value = PropertyBinding.ParsedPath(
            nodeName: nodeName,
            objectName: objectName,
            objectIndex: objectIndex,
            propertyName: propertyName,
            propertyIndex: propertyIndex,
        )
        super.init()
    }

    init(value: PropertyBinding.ParsedPath) {
        self.value = value
        super.init()
    }

    @objc public var nodeName: String? {
        get { value.nodeName }
        set { value.nodeName = newValue }
    }
    @objc public var objectName: String? {
        get { value.objectName }
        set { value.objectName = newValue }
    }
    @objc public var objectIndex: String? {
        get { value.objectIndex }
        set { value.objectIndex = newValue }
    }
    @objc public var propertyName: String {
        get { value.propertyName }
        set { value.propertyName = newValue }
    }
    @objc public var propertyIndex: String? {
        get { value.propertyIndex }
        set { value.propertyIndex = newValue }
    }
}

@objc(TSWPropertyBindingTarget)
@MainActor
public final class TSWPropertyBindingTarget: NSObject {
    var value: (any PropertyBindingTarget)?

    public override init() {
        value = nil
        super.init()
    }

    init(value: any PropertyBindingTarget) {
        self.value = value
        super.init()
    }

    @objc public var path: String { value?.path ?? "" }
    @objc public var parsedPath: TSWPropertyBindingParsedPath? {
        value.map { TSWPropertyBindingParsedPath(value: $0.parsedPath) }
    }
    @objc public var rootNode: TSWAnimationRoot? {
        value.map { TSWAnimationRoot(value: $0.rootNode) }
    }
    @objc(getValueBuffer:offset:)
    public func getValue(_ buffer: [CGFloat], offset: Int) -> [NSNumber] {
        guard let value else { return buffer.map { NSNumber(value: $0) } }
        var result = buffer
        value.getValue(&result, offset)
        return result.map { NSNumber(value: $0) }
    }
    @objc(setValueBuffer:offset:)
    public func setValue(_ buffer: [CGFloat], offset: Int) {
        value?.setValue(buffer, offset)
    }
    @objc public func bind() { value?.bind() }
    @objc public func unbind() { value?.unbind() }
}

@objc(TSWPropertyBindingList)
@MainActor
public final class TSWPropertyBindingList: NSObject {
    let value: PropertyBindingList

    init(value: PropertyBindingList) {
        self.value = value
        super.init()
    }

    @objc public var count: Int { value.count }
    @objc public var isEmpty: Bool { value.isEmpty }
    @objc(bindingAt:) public func binding(at index: Int) -> TSWPropertyBinding? {
        guard index >= 0, index < value.count else { return nil }
        return value[index].map { TSWPropertyBinding(value: $0) }
    }
}

@objc(TSWPropertyBinding)
@MainActor
public final class TSWPropertyBinding: NSObject {
    var value: PropertyBinding

    @objc(initWithRootObject:path:)
    public convenience init(rootObject: TSWObject3D, path: String) {
        self.init(value: PropertyBinding(rootObject.object, path))
    }

    @objc(initWithRootObject:path:parsedPath:)
    public convenience init(
        rootObject: TSWObject3D,
        path: String,
        parsedPath: TSWPropertyBindingParsedPath,
    ) {
        self.init(value: PropertyBinding(rootObject.object, path, parsedPath.value))
    }

    @objc(initWithRootGroup:path:)
    public convenience init(rootGroup: TSWAnimationObjectGroup, path: String) {
        self.init(value: PropertyBinding(rootGroup.value, path))
    }

    init(value: PropertyBinding) {
        self.value = value
        super.init()
    }

    @objc public static let bindingTypeDirect: Int = PropertyBinding.BindingType.direct.rawValue
    @objc public static let bindingTypeEntireArray: Int = PropertyBinding.BindingType.entireArray.rawValue
    @objc public static let bindingTypeArrayElement: Int = PropertyBinding.BindingType.arrayElement.rawValue
    @objc public static let bindingTypeHasFromToArray: Int = PropertyBinding.BindingType.hasFromToArray.rawValue
    @objc public static let versioningNone: Int = PropertyBinding.Versioning.none.rawValue
    @objc public static let versioningNeedsUpdate: Int = PropertyBinding.Versioning.needsUpdate.rawValue
    @objc public static let versioningMatrixWorldNeedsUpdate: Int = PropertyBinding.Versioning.matrixWorldNeedsUpdate
        .rawValue

    @objc public var path: String { value.path }
    @objc public var parsedPath: TSWPropertyBindingParsedPath {
        TSWPropertyBindingParsedPath(value: value.parsedPath)
    }
    @objc public var rootNode: TSWAnimationRoot { TSWAnimationRoot(value: value.rootNode) }
    @objc public var node: TSWObject3D? {
        get { value.node.map(TSWObject3D.init(object:)) }
        set { value.node = newValue?.object }
    }
    @objc public var bindingType: Int { value.bindingType.rawValue }
    @objc public var versioning: Int { value.versioning.rawValue }
    @objc public var propertyName: String? { value.propertyName }
    @objc public var targetObject: AnyObject? { value.targetObject }

    @objc(bind)
    public func bind() { value.bind() }
    @objc(unbind)
    public func unbind() { value.unbind() }
    @objc(getValueBuffer:offset:)
    public func getValue(_ buffer: [CGFloat], offset: Int) -> [NSNumber] {
        var result = buffer
        value.getValue(&result, offset)
        return result.map { NSNumber(value: $0) }
    }
    @objc(setValueBuffer:offset:)
    public func setValue(_ buffer: [CGFloat], offset: Int) {
        value.setValue(buffer, offset)
    }

    @objc(sanitizeNodeName:)
    public static func sanitizeNodeName(_ name: String) -> String {
        PropertyBinding.sanitizeNodeName(name)
    }

    @objc(parseTrackName:error:)
    public static func parseTrackName(_ trackName: String) throws -> TSWPropertyBindingParsedPath {
        TSWPropertyBindingParsedPath(value: try PropertyBinding.parseTrackName(trackName))
    }

    @objc(findNode:forNodeName:)
    public static func findNode(_ root: TSWObject3D, nodeName: String?) -> TSWObject3D? {
        PropertyBinding.findNode(root.object, nodeName).map(TSWObject3D.init(object:))
    }
}

@objc(TSWPropertyMixer)
@MainActor
public final class TSWPropertyMixer: NSObject {
    let value: PropertyMixer

    @objc(initWithBinding:typeName:valueSize:)
    public init(binding: TSWPropertyBinding, typeName: String, valueSize: Int) {
        value = PropertyMixer(binding.value, typeName, valueSize)
        super.init()
    }

    init(value: PropertyMixer) {
        self.value = value
        super.init()
    }

    @objc public var valueSize: Int { value.valueSize }
    @objc public var buffer: [CGFloat] {
        get { value.buffer }
        set { value.buffer = newValue }
    }
    @objc public var cumulativeWeight: CGFloat {
        get { value.cumulativeWeight }
        set { value.cumulativeWeight = newValue }
    }
    @objc public var cumulativeWeightAdditive: CGFloat {
        get { value.cumulativeWeightAdditive }
        set { value.cumulativeWeightAdditive = newValue }
    }
    @objc public var useCount: Int {
        get { value.useCount }
        set { value.useCount = newValue }
    }
    @objc public var referenceCount: Int {
        get { value.referenceCount }
        set { value.referenceCount = newValue }
    }
    @objc public var valueTypeName: String { value.ValueTypeName }

    @objc(accumulateWithAccuIndex:weight:)
    public func accumulate(_ accuIndex: Int, _ weight: CGFloat) {
        value.accumulate(accuIndex, weight)
    }
    @objc(accumulateAdditiveWithWeight:)
    public func accumulateAdditive(_ weight: CGFloat) {
        value.accumulateAdditive(weight)
    }
    @objc(applyWithAccuIndex:)
    public func apply(_ accuIndex: Int) {
        value.apply(accuIndex)
    }
    @objc public func saveOriginalState() { value.saveOriginalState() }
    @objc public func restoreOriginalState() { value.restoreOriginalState() }
}

@objc(TSWKeyframeTrackSettings)
@MainActor
public final class TSWKeyframeTrackSettings: NSObject {
    var value: KeyframeTrackSettings

    public override init() {
        value = KeyframeTrackSettings()
        super.init()
    }

    @objc(initWithInTangents:outTangents:)
    public init(inTangents: [NSNumber]?, outTangents: [NSNumber]?) {
        value = KeyframeTrackSettings(
            inTangents: inTangents?.map { CGFloat($0.doubleValue) },
            outTangents: outTangents?.map { CGFloat($0.doubleValue) },
        )
        super.init()
    }

    init(value: KeyframeTrackSettings) {
        self.value = value
        super.init()
    }

    @objc public var inTangents: [NSNumber]? {
        get { value.inTangents?.map { NSNumber(value: $0) } }
        set { value.inTangents = newValue?.map { CGFloat($0.doubleValue) } }
    }
    @objc public var outTangents: [NSNumber]? {
        get { value.outTangents?.map { NSNumber(value: $0) } }
        set { value.outTangents = newValue?.map { CGFloat($0.doubleValue) } }
    }
}

@objc(TSWBezierInterpolant)
@MainActor
public final class TSWBezierInterpolant: NSObject {
    var value: BezierInterpolant

    public override convenience init() {
        self.init(parameterPositions: [], sampleValues: [], sampleSize: 1)
    }

    @objc(initWithParameterPositions:sampleValues:sampleSize:)
    public convenience init(parameterPositions: [CGFloat], sampleValues: [CGFloat], sampleSize: Int) {
        self.init(
            parameterPositions: parameterPositions,
            sampleValues: sampleValues,
            sampleSize: sampleSize,
            resultBuffer: nil,
            inTangents: nil,
            outTangents: nil,
        )
    }

    @objc(initWithParameterPositions:sampleValues:sampleSize:resultBuffer:inTangents:outTangents:)
    public init(
        parameterPositions: [CGFloat],
        sampleValues: [CGFloat],
        sampleSize: Int,
        resultBuffer: [NSNumber]?,
        inTangents: [NSNumber]?,
        outTangents: [NSNumber]?,
    ) {
        value = BezierInterpolant(
            parameterPositions,
            sampleValues,
            sampleSize,
            resultBuffer?.map { CGFloat($0.doubleValue) },
            inTangents: inTangents?.map { CGFloat($0.doubleValue) },
            outTangents: outTangents?.map { CGFloat($0.doubleValue) },
        )
        super.init()
    }

    init(value: BezierInterpolant) {
        self.value = value
        super.init()
    }

    @objc public var parameterPositions: [CGFloat] {
        get { value.parameterPositions }
        set { value.parameterPositions = newValue }
    }
    @objc public var sampleValues: [CGFloat] {
        get { value.sampleValues }
        set { value.sampleValues = newValue }
    }
    @objc public var valueSize: Int {
        get { value.valueSize }
        set { value.valueSize = newValue }
    }
    @objc public var resultBuffer: [CGFloat] {
        get { value.resultBuffer }
        set { value.resultBuffer = newValue }
    }
    @objc public var cachedIndex: Int {
        get { value._cachedIndex }
        set { value._cachedIndex = newValue }
    }
    @objc public var inTangents: [NSNumber]? {
        get { value.inTangents?.map { NSNumber(value: $0) } }
        set { value.inTangents = newValue?.map { CGFloat($0.doubleValue) } }
    }
    @objc public var outTangents: [NSNumber]? {
        get { value.outTangents?.map { NSNumber(value: $0) } }
        set { value.outTangents = newValue?.map { CGFloat($0.doubleValue) } }
    }
    @objc public var settings: TSWInterpolantSettings? {
        get {
            guard let settings = value.settings else { return nil }
            let wrapper = TSWInterpolantSettings()
            wrapper.value = settings
            return wrapper
        }
        set { value.settings = newValue?.value }
    }

    @objc(interpolateWithI1:t0:t:t1:)
    public func interpolate(i1: Int, t0: CGFloat, t: CGFloat, t1: CGFloat) -> [NSNumber] {
        value.interpolate_(i1, t0, t, t1).map { NSNumber(value: $0) }
    }
}

@objc(TSWAnimationObjectGroup)
@MainActor
public final class TSWAnimationObjectGroup: NSObject {
    let value: AnimationObjectGroup

    public override init() {
        value = AnimationObjectGroup()
        super.init()
    }

    @objc(initWithObjects:)
    public init(objects: [TSWObject3D]) {
        let group = AnimationObjectGroup()
        for object in objects {
            group.add(object.object)
        }
        value = group
        super.init()
    }

    @objc public var uuid: String { value.uuid }
    @objc public var nCachedObjects: Int {
        get { value.nCachedObjects_ }
        set { value.nCachedObjects_ = newValue }
    }
    @objc public var objectCount: Int { value.stats.objects.total }
    @objc public var inUseObjectCount: Int { value.stats.objects.inUse }
    @objc public var bindingsPerObject: Int { value.stats.bindingsPerObject }

    @objc(addObject:)
    public func add(_ object: TSWObject3D) { value.add(object.object) }
    @objc(addObjects:)
    public func addObjects(_ objects: [TSWObject3D]) {
        for object in objects { value.add(object.object) }
    }
    @objc(removeObject:)
    public func remove(_ object: TSWObject3D) { value.remove(object.object) }
    @objc(removeObjects:)
    public func removeObjects(_ objects: [TSWObject3D]) {
        for object in objects { value.remove(object.object) }
    }
    @objc(uncacheObject:)
    public func uncache(_ object: TSWObject3D) { value.uncache(object.object) }
    @objc(uncacheObjects:)
    public func uncacheObjects(_ objects: [TSWObject3D]) {
        for object in objects { value.uncache(object.object) }
    }
    @objc(subscribePath:)
    public func subscribePath(_ path: String) -> TSWPropertyBindingList {
        TSWPropertyBindingList(value: value.subscribe_(path))
    }
    @objc(unsubscribePath:)
    public func unsubscribePath(_ path: String) {
        value.unsubscribe_(path)
    }
}

@objc(TSWMorphAnimMesh)
@MainActor
public final class TSWMorphAnimMesh: TSWObject3D {
    private var morph: MorphAnimMesh { object as! MorphAnimMesh }

    public override init() {
        super.init(object: MorphAnimMesh())
    }

    @objc(initWithGeometry:material:)
    public init(geometry: TSWGeometry, material: TSWMaterial) {
        super.init(object: MorphAnimMesh(geometry.geometry, material.material))
    }

    init(morph: MorphAnimMesh) {
        super.init(object: morph)
    }

    @objc public var activeAction: TSWAnimationAction? {
        get { morph.activeAction.map(TSWAnimationAction.init(action:)) }
        set { morph.activeAction = newValue?.action }
    }
    @objc public var mixerTimeScale: CGFloat {
        get { morph.mixer.timeScale }
        set { morph.mixer.timeScale = newValue }
    }
    @objc public var geometry: TSWGeometry {
        get { TSWGeometry(geometry: morph.geometry) }
        set { morph.geometry = newValue.geometry }
    }
    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: morph.material) }
        set { morph.material = newValue.material }
    }
    @objc public func setDirectionForward() { morph.setDirectionForward() }
    @objc public func setDirectionBackward() { morph.setDirectionBackward() }
    @objc(playAnimation:fps:error:)
    public func playAnimation(_ label: String, fps: CGFloat) throws {
        try morph.playAnimation(label, fps: fps)
    }
    @objc(updateAnimation:)
    public func updateAnimation(_ delta: CGFloat) {
        morph.updateAnimation(delta)
    }
}

// MARK: - ThreePostprocessing

extension TSWPass {
    @objc(sizeWidth:height:)
    public func setSize(width: Int, height: Int) {
        pass.setSize(width: width, height: height)
    }
}

@objc(TSWBlurShaderUtils)
@MainActor
public final class TSWBlurShaderUtils: NSObject {
    @objc(createSampleWeights:stdDev:)
    public static func createSampleWeights(_ kernelRadius: Int, _ stdDev: CGFloat) -> [CGFloat] {
        BlurShaderUtils.createSampleWeights(kernelRadius, stdDev)
    }

    @objc(createSampleOffsets:uvIncrement:)
    public static func createSampleOffsets(_ kernelRadius: Int, _ uvIncrement: TSWVector2) -> [TSWVector2] {
        BlurShaderUtils.createSampleOffsets(kernelRadius, uvIncrement.value).map(TSWVector2.init(value:))
    }

    @objc(configurePass:kernelRadius:stdDev:uvIncrement:)
    public static func configure(
        _ pass: TSWShaderPass,
        kernelRadius: Int,
        stdDev: CGFloat,
        uvIncrement: TSWVector2,
    ) {
        guard let shaderPass = pass.pass as? ShaderPass else { return }
        shaderPass.material.defines["KERNEL_RADIUS"] = String(kernelRadius)
        shaderPass.material.uniforms["sampleUvOffsets"]?.value = BlurShaderUtils.createSampleOffsets(
            kernelRadius,
            uvIncrement.value,
        )
        shaderPass.material.uniforms["sampleWeights"]?.value = BlurShaderUtils.createSampleWeights(
            kernelRadius,
            stdDev,
        )
    }
}

@objc(TSWDepthLimitedBlurShader)
@MainActor
public final class TSWDepthLimitedBlurShader: NSObject {
    var value: DepthLimitedBlurShader

    public override init() {
        value = DepthLimitedBlurShader()
        super.init()
    }

    init(value: DepthLimitedBlurShader) {
        self.value = value
        super.init()
    }

    @objc public static var defaultVertexShader: String { DepthLimitedBlurShader.defaultVertexShader }
    @objc public static var defaultFragmentShader: String { DepthLimitedBlurShader.defaultFragmentShader }
    @objc public static var defaultDefines: [String: String] { DepthLimitedBlurShader.defaultDefines }

    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var defines: [String: String] { value.defines }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWBokehShader2)
@MainActor
public final class TSWBokehShader2: NSObject {
    var value: BokehShader2

    public override init() {
        value = BokehShader2()
        super.init()
    }

    init(value: BokehShader2) {
        self.value = value
        super.init()
    }

    @objc public static var defaultFragmentShader: String { BokehShader2.defaultFragmentShader }
    @objc public static var defaultDefines: [String: String] { BokehShader2.defaultDefines }

    @objc public var name: String { value.name }
    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var defines: [String: String] { value.defines }
    @objc public var uniformNames: [String] { value.uniforms.keys.sorted() }
}

@objc(TSWFullScreenQuad)
@MainActor
public final class TSWFullScreenQuad: NSObject {
    var value: FullScreenQuad

    public override convenience init() {
        self.init(value: FullScreenQuad(material: MeshBasicMaterial()))
    }

    @objc(initWithMaterial:)
    public convenience init(material: TSWMaterial) {
        self.init(value: FullScreenQuad(material: material.material))
    }

    init(value: FullScreenQuad) {
        self.value = value
        super.init()
    }

    @objc public var material: TSWMaterial {
        get { TSWMaterial(material: value.material) }
        set { value.material = newValue.material }
    }
    @objc(render:)
    public func render(_ renderer: TSWRenderer) {
        value.render(renderer.renderer)
    }
    @objc public func dispose() { value.dispose() }
}

@objc(TSWCubeTexturePass)
@MainActor
public final class TSWCubeTexturePass: TSWPass {
    private var cubePass: CubeTexturePass { pass as! CubeTexturePass }

    @objc(initWithCamera:cubeTexture:opacity:)
    public init(camera: TSWPerspectiveCamera, cubeTexture: TSWTexture, opacity: CGFloat) {
        let cube = (cubeTexture.texture as? CubeTexture) ?? CubeTexture()
        super.init(pass: CubeTexturePass(camera: camera.camera, cubeTexture: cube, opacity: opacity))
    }

    @objc(initWithCamera:cubeTexture:)
    public convenience init(camera: TSWPerspectiveCamera, cubeTexture: TSWTexture) {
        self.init(camera: camera, cubeTexture: cubeTexture, opacity: 1)
    }

    @objc public var camera: TSWPerspectiveCamera {
        TSWPerspectiveCamera(camera: cubePass.camera)
    }
    @objc public var cubeTexture: TSWTexture {
        get { TSWTexture(texture: cubePass.cubeTexture) }
        set { cubePass.cubeTexture = (newValue.texture as? CubeTexture) ?? CubeTexture() }
    }
    @objc public var opacity: CGFloat {
        get { cubePass.opacity }
        set { cubePass.opacity = newValue }
    }
    @objc public var scene: TSWScene { TSWScene(scene: cubePass.scene) }
    @objc public var cubeCamera: TSWPerspectiveCamera {
        TSWPerspectiveCamera(camera: cubePass.cubeCamera)
    }
    @objc public var mesh: TSWMesh { TSWMesh(mesh: cubePass.mesh) }
    @objc public var material: TSWMaterial { TSWMaterial(material: cubePass.material) }
}

@objc(TSWGlitchPass)
@MainActor
public final class TSWGlitchPass: TSWPass {
    private var glitch: GlitchPass { pass as! GlitchPass }

    @objc public init() {
        super.init(pass: GlitchPass())
    }

    @objc(initWithDtSize:)
    public init(dtSize: Int) {
        super.init(pass: GlitchPass(dtSize: dtSize))
    }

    @objc public var goWild: Bool {
        get { glitch.goWild }
        set { glitch.goWild = newValue }
    }
}

@objc(TSWLUTPass)
@MainActor
public final class TSWLUTPass: TSWPass {
    private var lutPass: LUTPass { pass as! LUTPass }

    @objc(initWithLut:intensity:)
    public init(lut: TSWData3DTexture?, intensity: CGFloat) {
        super.init(pass: LUTPass(lut: lut?.texture as? Data3DTexture, intensity: intensity))
    }

    @objc(initWithLut:)
    public convenience init(lut: TSWData3DTexture?) {
        self.init(lut: lut, intensity: 1)
    }

    @objc public convenience init() {
        self.init(lut: nil, intensity: 1)
    }

    @objc public var lut: TSWTexture? {
        get { lutPass.lut.map { TSWTexture(texture: $0) } }
        set { lutPass.lut = newValue?.texture as? Data3DTexture }
    }
    @objc public var intensity: CGFloat {
        get { lutPass.intensity }
        set { lutPass.intensity = newValue }
    }
}

@objc(TSWRenderPixelatedPass)
@MainActor
public final class TSWRenderPixelatedPass: TSWPass {
    private var pixelated: RenderPixelatedPass { pass as! RenderPixelatedPass }

    @objc(initWithPixelSize:scene:camera:normalEdgeStrength:depthEdgeStrength:)
    public init(
        pixelSize: CGFloat,
        scene: TSWScene,
        camera: TSWObject3D,
        normalEdgeStrength: CGFloat,
        depthEdgeStrength: CGFloat,
    ) {
        let cameraObject = (camera.object as? Camera) ?? PerspectiveCamera()
        super.init(
            pass: RenderPixelatedPass(
                pixelSize: pixelSize,
                scene: scene.scene,
                camera: cameraObject,
                normalEdgeStrength: normalEdgeStrength,
                depthEdgeStrength: depthEdgeStrength,
            )
        )
    }

    @objc(initWithPixelSize:scene:camera:)
    public convenience init(pixelSize: CGFloat, scene: TSWScene, camera: TSWObject3D) {
        self.init(
            pixelSize: pixelSize,
            scene: scene,
            camera: camera,
            normalEdgeStrength: 0.3,
            depthEdgeStrength: 1.0,
        )
    }

    @objc public var pixelSize: CGFloat {
        get { pixelated.pixelSize }
        set { pixelated.pixelSize = newValue }
    }
    @objc public var scene: TSWScene { TSWScene(scene: pixelated.scene) }
    @objc public var camera: TSWCamera { TSWCamera(camera: pixelated.camera) }
    @objc public var normalEdgeStrength: CGFloat {
        get { pixelated.normalEdgeStrength }
        set { pixelated.normalEdgeStrength = newValue }
    }
    @objc public var depthEdgeStrength: CGFloat {
        get { pixelated.depthEdgeStrength }
        set { pixelated.depthEdgeStrength = newValue }
    }
    @objc public var renderPass: TSWPass { TSWPass(pass: pixelated.renderPass) }
}

@objc(TSWRenderTransitionPass)
@MainActor
public final class TSWRenderTransitionPass: TSWPass {
    private var transition: RenderTransitionPass { pass as! RenderTransitionPass }

    @objc(initWithSceneA:cameraA:sceneB:cameraB:)
    public init(sceneA: TSWScene, cameraA: TSWObject3D, sceneB: TSWScene, cameraB: TSWObject3D) {
        let cameraAObject = (cameraA.object as? Camera) ?? PerspectiveCamera()
        let cameraBObject = (cameraB.object as? Camera) ?? PerspectiveCamera()
        super.init(
            pass: RenderTransitionPass(
                sceneA: sceneA.scene,
                cameraA: cameraAObject,
                sceneB: sceneB.scene,
                cameraB: cameraBObject,
            )
        )
    }

    @objc public var sceneA: TSWScene { TSWScene(scene: transition.sceneA) }
    @objc public var cameraA: TSWCamera { TSWCamera(camera: transition.cameraA) }
    @objc public var sceneB: TSWScene { TSWScene(scene: transition.sceneB) }
    @objc public var cameraB: TSWCamera { TSWCamera(camera: transition.cameraB) }
    @objc public var material: TSWMaterial { TSWMaterial(material: transition.material) }
    @objc public var mixRatio: CGFloat {
        get { transition.mixRatio }
        set { transition.mixRatio = newValue }
    }
    @objc public var useTexture: Bool {
        get { transition.useTexture }
        set { transition.useTexture = newValue }
    }
    @objc public var textureThreshold: CGFloat {
        get { transition.textureThreshold }
        set { transition.textureThreshold = newValue }
    }
    @objc(setTexture:)
    public func setTexture(_ texture: TSWTexture?) {
        transition.setTexture(texture?.texture)
    }
    @objc(applyTextureThreshold:)
    public func applyTextureThreshold(_ value: CGFloat) {
        transition.setTextureThreshold(value)
    }
}

@objc(TSWSMAAPass)
@MainActor
public final class TSWSMAAPass: TSWPass {
    @objc public init() {
        super.init(pass: SMAAPass())
    }
}

@objc(TSWSMAAShader)
@MainActor
public final class TSWSMAAShader: NSObject {
    @objc public static var edgesVertex: String { SMAAShader.edgesVertex }
    @objc public static var edgesFragment: String { SMAAShader.edgesFragment }
    @objc public static var edgesDefines: [String: String] { SMAAShader.edgesDefines }
    @objc public static var weightsVertex: String { SMAAShader.weightsVertex }
    @objc public static var weightsFragment: String { SMAAShader.weightsFragment }
    @objc public static var weightsDefines: [String: String] { SMAAShader.weightsDefines }
    @objc public static var blendVertex: String { SMAAShader.blendVertex }
    @objc public static var blendFragment: String { SMAAShader.blendFragment }
    @objc public static var blendDefines: [String: String] { SMAAShader.blendDefines }
    @objc public static var edgesUniformNames: [String] { SMAAShader.edgesUniforms.keys.sorted() }
    @objc public static var weightsUniformNames: [String] { SMAAShader.weightsUniforms.keys.sorted() }
    @objc public static var blendUniformNames: [String] { SMAAShader.blendUniforms.keys.sorted() }
}

@objc(TSWSavePass)
@MainActor
public final class TSWSavePass: TSWPass {
    private var savePass: SavePass { pass as! SavePass }

    @objc(initWithRenderTarget:)
    public init(renderTarget: AnyObject?) {
        super.init(pass: SavePass(renderTarget: renderTarget as? MetalRenderTarget))
    }

    @objc public convenience init() {
        self.init(renderTarget: nil)
    }

    @objc public var material: TSWMaterial { TSWMaterial(material: savePass.material) }
    @objc public var fsQuad: TSWFullScreenQuad { TSWFullScreenQuad(value: savePass.fsQuad) }
    @objc public var renderTarget: AnyObject? {
        get { savePass.renderTarget }
        set { savePass.renderTarget = newValue as? MetalRenderTarget }
    }
}
