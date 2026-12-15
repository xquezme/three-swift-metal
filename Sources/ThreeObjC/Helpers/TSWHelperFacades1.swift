import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWAnimationPathHelper)
@MainActor
public class TSWAnimationPathHelper: NSObject {
    var storage: ThreeHelpers.AnimationPathHelper
    init(storage: ThreeHelpers.AnimationPathHelper) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.AnimationPathHelper()
        super.init()
    }
    @objc public var isAnimationPathHelper: Bool { storage.isAnimationPathHelper }
    @objc public var root: TSWObject3D { TSWObject3D(object: storage.root) }
    @objc public var clip: TSWAnimationClip { TSWAnimationClip(clip: storage.clip) }
    @objc public var object: TSWObject3D { TSWObject3D(object: storage.object) }
    @objc public var divisions: Int {
        get { storage.divisions }
        set { storage.divisions = newValue }
    }
    @objc public var points: TSWPoints? { (storage.points).map { tswWrapPoints($0) } }
    @objc(initWithRoot:clip:object:) public init(root: TSWObject3D, clip: TSWAnimationClip, object: TSWObject3D) {
        storage = ThreeHelpers.AnimationPathHelper(root: root.object, clip: clip.clip, object: object.object)
        super.init()
    }
    @objc(updateMatrixWorld:) public func updateMatrixWorld(_ force: Bool) { storage.updateMatrixWorld(force) }
    @objc(setColor:) public func setColor(_ color: TSWColor) { storage.setColor(color.value) }
    @objc(setMarkerColor:) public func setMarkerColor(_ color: TSWColor) { storage.setMarkerColor(color.value) }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWBrightnessModule)
@MainActor
public class TSWBrightnessModule: NSObject {
    var storage: ThreeHelpers.BrightnessModule
    init(storage: ThreeHelpers.BrightnessModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.BrightnessModule()
        super.init()
    }
    @objc public var params: TSWBrightnessParams {
        get { TSWBrightnessParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWBrightnessParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.BrightnessModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithParams:onChange:onRemove:id2:) public init(
        params: TSWColorGradingParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.BrightnessModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWBrightnessParams)
@MainActor
public class TSWBrightnessParams: NSObject {
    var storage: ThreeHelpers.BrightnessParams
    init(storage: ThreeHelpers.BrightnessParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.BrightnessParams()
        super.init()
    }
    @objc public var brightness: Double {
        get { storage.brightness }
        set { storage.brightness = newValue }
    }
    @objc(initWithBrightness:) public init(brightness: Double) {
        storage = ThreeHelpers.BrightnessParams(brightness: brightness)
        super.init()
    }
}

@objc(TSWChannelMixer)
@MainActor
public class TSWChannelMixer: NSObject {
    var storage: ThreeHelpers.ChannelMixer
    init(storage: ThreeHelpers.ChannelMixer) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ChannelMixer()
        super.init()
    }
    @objc public var red: TSWRGBColor {
        get { TSWRGBColor(storage: storage.red) }
        set { storage.red = newValue.storage }
    }
    @objc public var green: TSWRGBColor {
        get { TSWRGBColor(storage: storage.green) }
        set { storage.green = newValue.storage }
    }
    @objc public var blue: TSWRGBColor {
        get { TSWRGBColor(storage: storage.blue) }
        set { storage.blue = newValue.storage }
    }
    @objc public static var identity: TSWChannelMixer { TSWChannelMixer(storage: ThreeHelpers.ChannelMixer.identity) }
    @objc(initWithRed:green:blue:) public init(red: TSWRGBColor, green: TSWRGBColor, blue: TSWRGBColor) {
        storage = ThreeHelpers.ChannelMixer(red: red.storage, green: green.storage, blue: blue.storage)
        super.init()
    }
}

@objc(TSWClusteredLightsNode)
@MainActor
public class TSWClusteredLightsNode: NSObject {
    var storage: ThreeHelpers.ClusteredLightsNode
    init(storage: ThreeHelpers.ClusteredLightsNode) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ClusteredLightsNode()
        super.init()
    }
    @objc public static var type: String { ThreeHelpers.ClusteredLightsNode.type }
    @objc public var isClusteredLightsNode: Bool { storage.isClusteredLightsNode }
    @objc public var maxLights: Int {
        get { storage.maxLights }
        set { storage.maxLights = newValue }
    }
    @objc public var tileSize: Int {
        get { storage.tileSize }
        set { storage.tileSize = newValue }
    }
    @objc public var zSlices: Int {
        get { storage.zSlices }
        set { storage.zSlices = newValue }
    }
    @objc public var maxLightsPerCluster: Int {
        get { storage.maxLightsPerCluster }
        set { storage.maxLightsPerCluster = newValue }
    }
    @objc public var camera: TSWCamera? {
        get { (storage.camera).map { TSWCamera(camera: $0) } }
        set { storage.camera = (newValue).map { ($0.object as! Camera) } }
    }
    @objc public var gridDimensions: TSWVector2 { TSWVector2(value: storage.gridDimensions) }
    @objc public var bufferSize: TSWVector2 { TSWVector2(value: storage.bufferSize) }
    @objc public var clusterCount: Int { storage.clusterCount }
    @objc public var lightCount: Int { storage.lightCount }
    @objc public var cameraNear: CGFloat { storage.cameraNear }
    @objc public var cameraFar: CGFloat { storage.cameraFar }
    @objc public var clusteredLights: [TSWLight] { (storage.clusteredLights).map { TSWLight(light: $0) } }
    @objc public var materialLights: [TSWLight] { (storage.materialLights).map { TSWLight(light: $0) } }
    @objc public var lightsTexture: TSWDataTexture { TSWDataTexture(texture: storage.lightsTexture) }
    @objc public var zSliceRangesTexture: TSWDataTexture { TSWDataTexture(texture: storage.zSliceRangesTexture) }
    @objc public var clusterLightIndexTexture: TSWDataTexture {
        TSWDataTexture(texture: storage.clusterLightIndexTexture)
    }
    @objc(initWithMaxLights:tileSize:zSlices:maxLightsPerCluster:) public init(
        maxLights: Int,
        tileSize: Int,
        zSlices: Int,
        maxLightsPerCluster: Int,
    ) {
        storage = ThreeHelpers.ClusteredLightsNode(
            maxLights: maxLights,
            tileSize: tileSize,
            zSlices: zSlices,
            maxLightsPerCluster: maxLightsPerCluster,
        )
        super.init()
    }
    @objc(setLights:) @discardableResult public func setLights(_ lights: [TSWLight]) -> TSWClusteredLightsNode {
        storage.setLights((lights).map { ($0.object as! Light) })
        return self
    }
    @objc(getBuiltinLights) public func getBuiltinLights() -> [TSWLight] {
        (storage.getBuiltinLights()).map { TSWLight(light: $0) }
    }
    @objc(setSizeWidth:height:) @discardableResult public func setSize(
        width: CGFloat,
        height: CGFloat,
    ) -> TSWClusteredLightsNode {
        storage.setSize(width: width, height: height)
        return self
    }
    @objc(updateSize) public func updateSize() { storage.updateSize() }
    @objc(updateLightsDataCamera:near:far:) @discardableResult public func updateLightsData(
        camera: TSWCamera?,
        near: NSNumber?,
        far: NSNumber?,
    ) -> TSWClusteredLightsNode {
        storage.updateLightsData(
            camera: (camera).map { ($0.object as! Camera) },
            near: (near).map { CGFloat($0.doubleValue) },
            far: (far).map { CGFloat($0.doubleValue) },
        )
        return self
    }
    @objc(getLightDataIndex:row:) public func getLightData(index: Int, row: Int) -> TSWVector4 {
        TSWVector4(value: storage.getLightData(index: index, row: row))
    }
    @objc(getClusterLightIndexClusterIndex:slot:) public func getClusterLightIndex(clusterIndex: Int, slot: Int) -> Int
    { storage.getClusterLightIndex(clusterIndex: clusterIndex, slot: slot) }
    @objc(getClusterLightCountClusterIndex:) public func getClusterLightCount(clusterIndex: Int) -> Int {
        storage.getClusterLightCount(clusterIndex: clusterIndex)
    }
    @objc(disposeResources) public func disposeResources() { storage.disposeResources() }
}

@objc(TSWColorGrading)
@MainActor
public class TSWColorGrading: NSObject {
    var storage: ThreeHelpers.ColorGrading
    init(storage: ThreeHelpers.ColorGrading) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ColorGrading()
        super.init()
    }
    @objc public var name: String { storage.name }
    @objc public var id: String { storage.id }
    @objc public var params: TSWColorGradingParams {
        get { TSWColorGradingParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc public var lutSize: Int {
        get { storage.lutSize }
        set { storage.lutSize = newValue }
    }
    @objc public var sceneGradingEnabled: Bool {
        get { storage.sceneGradingEnabled }
        set { storage.sceneGradingEnabled = newValue }
    }
    @objc public var selectedToneMapping: Int {
        get { (storage.selectedToneMapping).rawValue }
        set { storage.selectedToneMapping = (ToneMapping(rawValue: newValue) ?? .noToneMapping) }
    }
    @objc public var activeTab: String {
        get { storage.activeTab }
        set { storage.activeTab = newValue }
    }
    @objc public var pipelineOrder: [String] {
        get { storage.pipelineOrder }
        set { storage.pipelineOrder = newValue }
    }
    @objc public var isActive: Bool {
        get { storage.isActive }
        set { storage.isActive = newValue }
    }
    @objc public var isVisible: Bool {
        get { storage.isVisible }
        set { storage.isVisible = newValue }
    }
    @objc public var allowDetach: Bool {
        get { storage.allowDetach }
        set { storage.allowDetach = newValue }
    }
    @objc public var builtin: Bool {
        get { storage.builtin }
        set { storage.builtin = newValue }
    }
    @objc public var icon: String? {
        get { storage.icon }
        set { storage.icon = newValue }
    }
    @objc public var onChange: ((TSWColorGrading) -> Void)? {
        get {
            (storage.onChange).map {
                (({ (callback: @escaping (ThreeHelpers.ColorGrading) -> Void) in
                    { (a0: TSWColorGrading) in callback(a0.storage) }
                }))($0)
            }
        }
        set {
            storage.onChange = (newValue).map {
                (({ (callback: @escaping (TSWColorGrading) -> Void) in
                    { (a0: ThreeHelpers.ColorGrading) in callback(TSWColorGrading(storage: a0)) }
                }))($0)
            }
        }
    }
    @objc public var onRendererChange: ((TSWRendererModule) -> Void)? {
        get {
            (storage.onRendererChange).map {
                (({ (callback: @escaping (ThreeHelpers.RendererModule) -> Void) in
                    { (a0: TSWRendererModule) in callback(a0.storage) }
                }))($0)
            }
        }
        set {
            storage.onRendererChange = (newValue).map {
                (({ (callback: @escaping (TSWRendererModule) -> Void) in
                    { (a0: ThreeHelpers.RendererModule) in callback(TSWRendererModule(storage: a0)) }
                }))($0)
            }
        }
    }
    @objc public var onSceneGradingChange: ((Bool) -> Void)? {
        get {
            (storage.onSceneGradingChange).map {
                (({ (callback: @escaping (Bool) -> Void) in { (a0: Bool) in callback(a0) } }))($0)
            }
        }
        set {
            storage.onSceneGradingChange = (newValue).map {
                (({ (callback: @escaping (Bool) -> Void) in { (a0: Bool) in callback(a0) } }))($0)
            }
        }
    }
    @objc public var onLUTUpdate: (([CGFloat], Int) -> Void)? {
        get {
            (storage.onLUTUpdate).map {
                (({ (callback: @escaping ([CGFloat], Int) -> Void) in { (a0: [CGFloat], a1: Int) in callback(a0, a1) } }))(
                    $0
                )
            }
        }
        set {
            storage.onLUTUpdate = (newValue).map {
                (({ (callback: @escaping ([CGFloat], Int) -> Void) in { (a0: [CGFloat], a1: Int) in callback(a0, a1) } }))(
                    $0
                )
            }
        }
    }
    @objc public var autoSave: Bool {
        get { storage.autoSave }
        set { storage.autoSave = newValue }
    }
    @objc public var lastLUTData: [CGFloat]? {
        get { storage.lastLUTData }
        set { storage.lastLUTData = newValue }
    }
    @objc public var lutNeedsUpdate: Bool {
        get { storage.lutNeedsUpdate }
        set { storage.lutNeedsUpdate = newValue }
    }
    @objc(initWithOptions:) public init(options: TSWColorGradingOptions) {
        storage = ThreeHelpers.ColorGrading(options: options.storage)
        super.init()
    }
    @objc(onParameterChange) public func onParameterChange() { storage.onParameterChange() }
    @objc(save) public func save() { storage.save() }
    @objc(generate3DLUTDataSize:buffer:) public func generate3DLUTData(
        size: NSNumber?,
        buffer: [CGFloat]?,
    ) -> [CGFloat] { storage.generate3DLUTData(size: (size).map { $0.intValue }, buffer: buffer) }
    @objc(generate3DLUTData:buffer:) public func generate3DLUTData(_ size: Int, buffer: [CGFloat]?) -> [CGFloat] {
        storage.generate3DLUTData(size, buffer: buffer)
    }
    @objc(exportFileNameDefaultBase:) public func exportFileName(defaultBase: String) -> String {
        storage.exportFileName(defaultBase: defaultBase)
    }
    @objc(exportCubeStringSize:title:) public func exportCubeString(size: NSNumber?, title: String?) -> String {
        storage.exportCubeString(size: (size).map { $0.intValue }, title: title)
    }
    @objc(exportLUTImageSize:) public func exportLUTImage(size: NSNumber?) -> CGImage? {
        storage.exportLUTImage(size: (size).map { $0.intValue })
    }
    @objc(addCardType:insertIndex:initialParams:customId:) public func addCard(
        type: String,
        insertIndex: NSNumber?,
        initialParams: [String: Any],
        customId: String?,
    ) -> TSWModule? {
        (storage.addCard(
            type: type,
            insertIndex: (insertIndex).map { $0.intValue },
            initialParams: initialParams,
            customId: customId,
        )).map { TSWModule(storage: $0) }
    }
    @objc(removeCard:) public func removeCard(_ modId: String) { storage.removeCard(modId) }
    @objc(load:) public func load(_ data: [String: Any]) { storage.load(data) }
    @objc(load2:) public func load(_ jsonString: String) { storage.load(jsonString) }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(serialize) public func serialize() -> [String: Any] { storage.serialize() }
    @objc(deserialize:) public func deserialize(_ data: [String: Any]) { storage.deserialize(data) }
    @objc(deserialize2:) public func deserialize(_ jsonString: String) { storage.deserialize(jsonString) }
    @objc(reset) public func reset() { storage.reset() }
    @objc(setActive:) public func setActive(_ isActive: Bool) { storage.setActive(isActive) }
    @objc(setSceneGradingEnabled2:) public func setSceneGradingEnabled(_ enabled: Bool) {
        storage.setSceneGradingEnabled(enabled)
    }
    @objc(toggleSceneGrading) public func toggleSceneGrading() { storage.toggleSceneGrading() }
    @objc(applyLiveGrading) public func applyLiveGrading() { storage.applyLiveGrading() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWColorGradingOptions)
@MainActor
public class TSWColorGradingOptions: NSObject {
    var storage: ThreeHelpers.ColorGradingOptions
    init(storage: ThreeHelpers.ColorGradingOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ColorGradingOptions()
        super.init()
    }
    @objc public var nonce: String? {
        get { storage.nonce }
        set { storage.nonce = newValue }
    }
    @objc public var allowDetach: Bool {
        get { storage.allowDetach }
        set { storage.allowDetach = newValue }
    }
    @objc public var builtin: Bool {
        get { storage.builtin }
        set { storage.builtin = newValue }
    }
    @objc public var icon: String? {
        get { storage.icon }
        set { storage.icon = newValue }
    }
    @objc(initWithNonce:allowDetach:builtin:icon:) public init(
        nonce: String?,
        allowDetach: Bool,
        builtin: Bool,
        icon: String?,
    ) {
        storage = ThreeHelpers.ColorGradingOptions(
            nonce: nonce,
            allowDetach: allowDetach,
            builtin: builtin,
            icon: icon,
        )
        super.init()
    }
}

@objc(TSWColorGradingParams)
@MainActor
public class TSWColorGradingParams: NSObject {
    var storage: ThreeHelpers.ColorGradingParams
    init(storage: ThreeHelpers.ColorGradingParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ColorGradingParams()
        super.init()
    }
    @objc public var exposure: Double {
        get { storage.exposure }
        set { storage.exposure = newValue }
    }
    @objc public var brightness: Double {
        get { storage.brightness }
        set { storage.brightness = newValue }
    }
    @objc public var contrast: Double {
        get { storage.contrast }
        set { storage.contrast = newValue }
    }
    @objc public var contrastPivot: Double {
        get { storage.contrastPivot }
        set { storage.contrastPivot = newValue }
    }
    @objc public var gamma: Double {
        get { storage.gamma }
        set { storage.gamma = newValue }
    }
    @objc public var saturation: Double {
        get { storage.saturation }
        set { storage.saturation = newValue }
    }
    @objc public var vibrance: Double {
        get { storage.vibrance }
        set { storage.vibrance = newValue }
    }
    @objc public var temperature: Double {
        get { storage.temperature }
        set { storage.temperature = newValue }
    }
    @objc public var tint: Double {
        get { storage.tint }
        set { storage.tint = newValue }
    }
    @objc public var hueShift: Double {
        get { storage.hueShift }
        set { storage.hueShift = newValue }
    }
    @objc public var lift: TSWColorWheelValues {
        get { TSWColorWheelValues(storage: storage.lift) }
        set { storage.lift = newValue.storage }
    }
    @objc public var gammaBal: TSWColorWheelValues {
        get { TSWColorWheelValues(storage: storage.gammaBal) }
        set { storage.gammaBal = newValue.storage }
    }
    @objc public var gain: TSWColorWheelValues {
        get { TSWColorWheelValues(storage: storage.gain) }
        set { storage.gain = newValue.storage }
    }
    @objc public var offset: TSWColorWheelValues {
        get { TSWColorWheelValues(storage: storage.offset) }
        set { storage.offset = newValue.storage }
    }
    @objc public var channelMixer: TSWChannelMixer {
        get { TSWChannelMixer(storage: storage.channelMixer) }
        set { storage.channelMixer = newValue.storage }
    }
    @objc public var curves: TSWCurveSet {
        get { TSWCurveSet(storage: storage.curves) }
        set { storage.curves = newValue.storage }
    }
    @objc public var rendererToneMapping: NSNumber? {
        get { (storage.rendererToneMapping).map { NSNumber(value: $0) } }
        set { storage.rendererToneMapping = (newValue).map { $0.intValue } }
    }
    @objc public var rendererExposure: NSNumber? {
        get { (storage.rendererExposure).map { NSNumber(value: $0) } }
        set { storage.rendererExposure = (newValue).map { CGFloat($0.doubleValue) } }
    }
    @objc(
        initWithExposure:
        brightness:
        contrast:
        contrastPivot:
        gamma:
        saturation:
        vibrance:
        temperature:
        tint:
        hueShift:
        lift:
        gammaBal:
        gain:
        offset:
        channelMixer:
        curves:
        rendererToneMapping:
        rendererExposure:
    ) public init(
        exposure: Double,
        brightness: Double,
        contrast: Double,
        contrastPivot: Double,
        gamma: Double,
        saturation: Double,
        vibrance: Double,
        temperature: Double,
        tint: Double,
        hueShift: Double,
        lift: TSWColorWheelValues,
        gammaBal: TSWColorWheelValues,
        gain: TSWColorWheelValues,
        offset: TSWColorWheelValues,
        channelMixer: TSWChannelMixer,
        curves: TSWCurveSet,
        rendererToneMapping: NSNumber?,
        rendererExposure: NSNumber?,
    ) {
        storage = ThreeHelpers.ColorGradingParams(
            exposure: exposure,
            brightness: brightness,
            contrast: contrast,
            contrastPivot: contrastPivot,
            gamma: gamma,
            saturation: saturation,
            vibrance: vibrance,
            temperature: temperature,
            tint: tint,
            hueShift: hueShift,
            lift: lift.storage,
            gammaBal: gammaBal.storage,
            gain: gain.storage,
            offset: offset.storage,
            channelMixer: channelMixer.storage,
            curves: curves.storage,
            rendererToneMapping: (rendererToneMapping).map { $0.intValue },
            rendererExposure: (rendererExposure).map { CGFloat($0.doubleValue) },
        )
        super.init()
    }
}

@objc(TSWColorWheel)
@MainActor
public class TSWColorWheel: NSObject {
    var storage: ThreeHelpers.ColorWheel
    init(storage: ThreeHelpers.ColorWheel) {
        self.storage = storage
        super.init()
    }
    @objc public var title: String { storage.title }
    @objc public var values: TSWColorWheelValues {
        get { TSWColorWheelValues(storage: storage.values) }
        set { storage.values = newValue.storage }
    }
    @objc public var onChange: ((TSWColorWheelValues) -> Void)? {
        get {
            (storage.onChange).map {
                (({ (callback: @escaping (ThreeHelpers.ColorWheelValues) -> Void) in
                    { (a0: TSWColorWheelValues) in callback(a0.storage) }
                }))($0)
            }
        }
        set {
            storage.onChange = (newValue).map {
                (({ (callback: @escaping (TSWColorWheelValues) -> Void) in
                    { (a0: ThreeHelpers.ColorWheelValues) in callback(TSWColorWheelValues(storage: a0)) }
                }))($0)
            }
        }
    }
    @objc public var onRemove: (() -> Void)? {
        get { (storage.onRemove).map { (({ (callback: @escaping () -> Void) in { () in callback() } }))($0) } }
        set {
            storage.onRemove = (newValue).map { (({ (callback: @escaping () -> Void) in { () in callback() } }))($0) }
        }
    }
    @objc(initWithTitle:initialValues:onChange:onRemove:) public init(
        title: String,
        initialValues: TSWColorWheelValues,
        onChange: ((TSWColorWheelValues) -> Void)?,
        onRemove: (() -> Void)?,
    ) {
        storage = ThreeHelpers.ColorWheel(
            title: title,
            initialValues: initialValues.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWColorWheelValues) -> Void) in
                    { (a0: ThreeHelpers.ColorWheelValues) in callback(TSWColorWheelValues(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map { (({ (callback: @escaping () -> Void) in { () in callback() } }))($0) },
        )
        super.init()
    }
    @objc(setValues:g:b:y:) public func setValues(_ r: Double, _ g: Double, _ b: Double, _ y: NSNumber?) {
        storage.setValues(r, g, b, (y).map { CGFloat($0.doubleValue) })
    }
    @objc(handlePositionWidth:height:) public func handlePosition(width: Double, height: NSNumber?) -> CGPoint {
        storage.handlePosition(width: width, height: (height).map { CGFloat($0.doubleValue) })
    }
    @objc(setValuesFromPointerDx:dy:innerRadius:) public func setValuesFromPointer(
        dx: Double,
        dy: Double,
        innerRadius: Double,
    ) -> TSWColorWheelValues {
        TSWColorWheelValues(storage: storage.setValuesFromPointer(dx: dx, dy: dy, innerRadius: innerRadius))
    }
}

@objc(TSWColorWheelModule)
@MainActor
public class TSWColorWheelModule: NSObject {
    var storage: ThreeHelpers.ColorWheelModule
    init(storage: ThreeHelpers.ColorWheelModule) {
        self.storage = storage
        super.init()
    }
    @objc public var params: TSWColorWheelValues {
        get { TSWColorWheelValues(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc public var mode: String { storage.mode }
    @objc(initWithMode:title:initialParams:onChange:onRemove:id:) public init(
        mode: String,
        title: String,
        initialParams: TSWColorWheelValues,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String?,
    ) {
        storage = ThreeHelpers.ColorWheelModule(
            mode: mode,
            title: title,
            initialParams: initialParams.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithMode:title:initialParams:onChange:onRemove:id2:) public init(
        mode: String,
        title: String,
        initialParams: TSWColorGradingParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String?,
    ) {
        storage = ThreeHelpers.ColorWheelModule(
            mode: mode,
            title: title,
            initialParams: initialParams.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(updateUI) public func updateUI() { storage.updateUI() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWColorWheelValues)
@MainActor
public class TSWColorWheelValues: NSObject {
    var storage: ThreeHelpers.ColorWheelValues
    init(storage: ThreeHelpers.ColorWheelValues) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ColorWheelValues()
        super.init()
    }
    @objc public var r: Double {
        get { storage.r }
        set { storage.r = newValue }
    }
    @objc public var g: Double {
        get { storage.g }
        set { storage.g = newValue }
    }
    @objc public var b: Double {
        get { storage.b }
        set { storage.b = newValue }
    }
    @objc public var y: Double {
        get { storage.y }
        set { storage.y = newValue }
    }
    @objc(initWithR:g:b:y:) public init(r: Double, g: Double, b: Double, y: Double) {
        storage = ThreeHelpers.ColorWheelValues(r: r, g: g, b: b, y: y)
        super.init()
    }
}

@objc(TSWComputeStats)
@MainActor
public class TSWComputeStats: NSObject {
    var storage: ThreeHelpers.ComputeStats
    init(storage: ThreeHelpers.ComputeStats) {
        self.storage = storage
        super.init()
    }
    @objc public var computeNode: AnyObject? { storage.computeNode }
    @objc public var isComputeStats: Bool { storage.isComputeStats }
    @objc(initWithUid:computeNode:) public init(uid: String, computeNode: AnyObject?) {
        storage = ThreeHelpers.ComputeStats(uid: uid, computeNode: computeNode)
        super.init()
    }
}

@objc(TSWConsole)
@MainActor
public class TSWConsole: NSObject {
    var storage: ThreeHelpers.Console
    init(storage: ThreeHelpers.Console) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Console()
        super.init()
    }
    @objc public var filters: [String: Bool] {
        get { storage.filters }
        set { storage.filters = newValue }
    }
    @objc public var filterText: String {
        get { storage.filterText }
        set { storage.filterText = newValue }
    }
    @objc public var unreadErrors: Int {
        get { storage.unreadErrors }
        set { storage.unreadErrors = newValue }
    }
    @objc public var unreadWarns: Int {
        get { storage.unreadWarns }
        set { storage.unreadWarns = newValue }
    }
    @objc public var tabBadgeContainer: TSWInspectorElement { TSWInspectorElement(storage: storage.tabBadgeContainer) }
    @objc public var tabErrorBadge: TSWInspectorElement { TSWInspectorElement(storage: storage.tabErrorBadge) }
    @objc public var tabWarnBadge: TSWInspectorElement { TSWInspectorElement(storage: storage.tabWarnBadge) }
    @objc public var logContainer: TSWInspectorElement { TSWInspectorElement(storage: storage.logContainer) }
    @objc public var filterInput: TSWInspectorElement { TSWInspectorElement(storage: storage.filterInput) }
    @objc(initWithOptions:) public init(options: TSWTabOptions) {
        storage = ThreeHelpers.Console(options: options.storage)
        super.init()
    }
    @objc(applyFilters) public func applyFilters() { storage.applyFilters() }
    @objc(copyAll:) public func copyAll(_ button: TSWInspectorElement) { storage.copyAll(button.storage) }
    @objc(getIcon:subType:) public func getIcon(_ type: String, _ subType: String) -> String? {
        storage.getIcon(type, subType)
    }
    @objc(setActive:) public func setActive(_ isActive: Bool) { storage.setActive(isActive) }
    @objc(updateInspector:) public func update(inspector: TSWInspector) { storage.update(inspector: inspector.storage) }
    @objc(clearUnread) public func clearUnread() { storage.clearUnread() }
    @objc(updateBadges) public func updateBadges() { storage.updateBadges() }
    @objc(addMessage:text:) public func addMessage(_ type: String, _ text: String) { storage.addMessage(type, text) }
}

@objc(TSWContrastModule)
@MainActor
public class TSWContrastModule: NSObject {
    var storage: ThreeHelpers.ContrastModule
    init(storage: ThreeHelpers.ContrastModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ContrastModule()
        super.init()
    }
    @objc public var params: TSWContrastParams {
        get { TSWContrastParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWContrastParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.ContrastModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithParams:onChange:onRemove:id2:) public init(
        params: TSWColorGradingParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.ContrastModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWContrastParams)
@MainActor
public class TSWContrastParams: NSObject {
    var storage: ThreeHelpers.ContrastParams
    init(storage: ThreeHelpers.ContrastParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ContrastParams()
        super.init()
    }
    @objc public var contrast: Double {
        get { storage.contrast }
        set { storage.contrast = newValue }
    }
    @objc public var contrastPivot: Double {
        get { storage.contrastPivot }
        set { storage.contrastPivot = newValue }
    }
    @objc(initWithContrast:contrastPivot:) public init(contrast: Double, contrastPivot: Double) {
        storage = ThreeHelpers.ContrastParams(contrast: contrast, contrastPivot: contrastPivot)
        super.init()
    }
}

@objc(TSWCurveEditor)
@MainActor
public class TSWCurveEditor: NSObject {
    var storage: ThreeHelpers.CurveEditor
    init(storage: ThreeHelpers.CurveEditor) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.CurveEditor()
        super.init()
    }
    @objc public var curves: TSWCurveSet {
        get { TSWCurveSet(storage: storage.curves) }
        set { storage.curves = newValue.storage }
    }
    @objc public var activeChannel: String {
        get { storage.activeChannel }
        set { storage.activeChannel = newValue }
    }
    @objc public var onChange: ((TSWCurveSet) -> Void)? {
        get {
            (storage.onChange).map {
                (({ (callback: @escaping (ThreeHelpers.CurveSet) -> Void) in
                    { (a0: TSWCurveSet) in callback(a0.storage) }
                }))($0)
            }
        }
        set {
            storage.onChange = (newValue).map {
                (({ (callback: @escaping (TSWCurveSet) -> Void) in
                    { (a0: ThreeHelpers.CurveSet) in callback(TSWCurveSet(storage: a0)) }
                }))($0)
            }
        }
    }
    @objc public var selectedIndex: Int {
        get { storage.selectedIndex }
        set { storage.selectedIndex = newValue }
    }
    @objc public var isDragging: Bool {
        get { storage.isDragging }
        set { storage.isDragging = newValue }
    }
    @objc public var pointRadius: Double {
        get { storage.pointRadius }
        set { storage.pointRadius = newValue }
    }
    @objc(initWithOptions:) public init(options: TSWCurveEditorOptions) {
        storage = ThreeHelpers.CurveEditor(options: options.storage)
        super.init()
    }
    @objc(setChannel:) public func setChannel(_ channelId: String) { storage.setChannel(channelId) }
    @objc(setCurves2:) public func setCurves(_ curves: TSWCurveSet) { storage.setCurves(curves.storage) }
    @objc(getCurves) public func getCurves() -> TSWCurveSet { TSWCurveSet(storage: storage.getCurves()) }
    @objc(getChannelColor:) public func getChannelColor(_ channelId: String?) -> String {
        storage.getChannelColor(channelId)
    }
    @objc(addPointX:y:) public func addPoint(x: Double, y: Double) -> Int { storage.addPoint(x: x, y: y) }
    @objc(moveSelectedPointX:y:) public func moveSelectedPoint(x: Double, y: Double) {
        storage.moveSelectedPoint(x: x, y: y)
    }
    @objc(endDrag) public func endDrag() { storage.endDrag() }
    @objc(deleteSelectedPoint) public func deleteSelectedPoint() { storage.deleteSelectedPoint() }
    @objc(cancelDrag) public func cancelDrag() { storage.cancelDrag() }
    @objc(notifyChange) public func notifyChange() { storage.notifyChange() }
    @objc(render) public func render() { storage.render() }
}

@objc(TSWCurveEditorOptions)
@MainActor
public class TSWCurveEditorOptions: NSObject {
    var storage: ThreeHelpers.CurveEditorOptions
    init(storage: ThreeHelpers.CurveEditorOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.CurveEditorOptions()
        super.init()
    }
    @objc public var curves: TSWCurveSet {
        get { TSWCurveSet(storage: storage.curves) }
        set { storage.curves = newValue.storage }
    }
    @objc public var activeChannel: String {
        get { storage.activeChannel }
        set { storage.activeChannel = newValue }
    }
    @objc public var onChange: ((TSWCurveSet) -> Void)? {
        get {
            (storage.onChange).map {
                (({ (callback: @escaping (ThreeHelpers.CurveSet) -> Void) in
                    { (a0: TSWCurveSet) in callback(a0.storage) }
                }))($0)
            }
        }
        set {
            storage.onChange = (newValue).map {
                (({ (callback: @escaping (TSWCurveSet) -> Void) in
                    { (a0: ThreeHelpers.CurveSet) in callback(TSWCurveSet(storage: a0)) }
                }))($0)
            }
        }
    }
    @objc(initWithCurves:activeChannel:onChange:) public init(
        curves: TSWCurveSet,
        activeChannel: String,
        onChange: ((TSWCurveSet) -> Void)?,
    ) {
        storage = ThreeHelpers.CurveEditorOptions(
            curves: curves.storage,
            activeChannel: activeChannel,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWCurveSet) -> Void) in
                    { (a0: ThreeHelpers.CurveSet) in callback(TSWCurveSet(storage: a0)) }
                }))($0)
            },
        )
        super.init()
    }
}

@objc(TSWCurvePoint)
@MainActor
public class TSWCurvePoint: NSObject {
    var storage: CGPoint
    init(storage: CGPoint) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = CGPoint()
        super.init()
    }
    @objc public var x: Double {
        get { storage.x }
        set { storage.x = newValue }
    }
    @objc public var y: Double {
        get { storage.y }
        set { storage.y = newValue }
    }
    @objc(initWithX:y:) public init(x: Double, y: Double) {
        storage = CGPoint(x: x, y: y)
        super.init()
    }
}

@objc(TSWCurveSet)
@MainActor
public class TSWCurveSet: NSObject {
    var storage: ThreeHelpers.CurveSet
    init(storage: ThreeHelpers.CurveSet) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.CurveSet()
        super.init()
    }
    @objc public var rgb: [TSWCurvePoint] {
        get { (storage.rgb).map { TSWCurvePoint(storage: $0) } }
        set { storage.rgb = (newValue).map { $0.storage } }
    }
    @objc public var red: [TSWCurvePoint] {
        get { (storage.red).map { TSWCurvePoint(storage: $0) } }
        set { storage.red = (newValue).map { $0.storage } }
    }
    @objc public var green: [TSWCurvePoint] {
        get { (storage.green).map { TSWCurvePoint(storage: $0) } }
        set { storage.green = (newValue).map { $0.storage } }
    }
    @objc public var blue: [TSWCurvePoint] {
        get { (storage.blue).map { TSWCurvePoint(storage: $0) } }
        set { storage.blue = (newValue).map { $0.storage } }
    }
    @objc public static var identity: TSWCurveSet { TSWCurveSet(storage: ThreeHelpers.CurveSet.identity) }
    @objc(initWithRgb:red:green:blue:) public init(
        rgb: [TSWCurvePoint],
        red: [TSWCurvePoint],
        green: [TSWCurvePoint],
        blue: [TSWCurvePoint],
    ) {
        storage = ThreeHelpers.CurveSet(
            rgb: (rgb).map { $0.storage },
            red: (red).map { $0.storage },
            green: (green).map { $0.storage },
            blue: (blue).map { $0.storage },
        )
        super.init()
    }
}

@objc(TSWCurvesModule)
@MainActor
public class TSWCurvesModule: NSObject {
    var storage: ThreeHelpers.CurvesModule
    init(storage: ThreeHelpers.CurvesModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.CurvesModule()
        super.init()
    }
    @objc public var params: TSWCurvesParams {
        get { TSWCurvesParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWCurvesParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.CurvesModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithParams:onChange:onRemove:id2:) public init(
        params: TSWCurveSet,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.CurvesModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithParams:onChange:onRemove:id3:) public init(
        params: TSWColorGradingParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.CurvesModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(updateUI) public func updateUI() { storage.updateUI() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWCurvesParams)
@MainActor
public class TSWCurvesParams: NSObject {
    var storage: ThreeHelpers.CurvesParams
    init(storage: ThreeHelpers.CurvesParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.CurvesParams()
        super.init()
    }
    @objc public var curves: TSWCurveSet {
        get { TSWCurveSet(storage: storage.curves) }
        set { storage.curves = newValue.storage }
    }
    @objc(initWithCurves:) public init(curves: TSWCurveSet) {
        storage = ThreeHelpers.CurvesParams(curves: curves.storage)
        super.init()
    }
}

@objc(TSWDebugEnvironment)
@MainActor
public class TSWDebugEnvironment: NSObject {
    var storage: ThreeHelpers.DebugEnvironment
    init(storage: ThreeHelpers.DebugEnvironment) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.DebugEnvironment()
        super.init()
    }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWDetachedTabLayout)
@MainActor
public class TSWDetachedTabLayout: NSObject {
    var storage: ThreeHelpers.DetachedTabLayout
    init(storage: ThreeHelpers.DetachedTabLayout) {
        self.storage = storage
        super.init()
    }
    @objc public var tabId: String {
        get { storage.tabId }
        set { storage.tabId = newValue }
    }
    @objc public var originalIndex: Int {
        get { storage.originalIndex }
        set { storage.originalIndex = newValue }
    }
    @objc public var left: CGFloat {
        get { storage.left }
        set { storage.left = newValue }
    }
    @objc public var top: CGFloat {
        get { storage.top }
        set { storage.top = newValue }
    }
    @objc public var width: CGFloat {
        get { storage.width }
        set { storage.width = newValue }
    }
    @objc public var height: CGFloat {
        get { storage.height }
        set { storage.height = newValue }
    }
    @objc(initWithTabId:originalIndex:left:top:width:height:) public init(
        tabId: String,
        originalIndex: Int,
        left: CGFloat,
        top: CGFloat,
        width: CGFloat,
        height: CGFloat,
    ) {
        storage = ThreeHelpers.DetachedTabLayout(
            tabId: tabId,
            originalIndex: originalIndex,
            left: left,
            top: top,
            width: width,
            height: height,
        )
        super.init()
    }
}

@objc(TSWDynamicLightsNode)
@MainActor
public class TSWDynamicLightsNode: NSObject {
    var storage: ThreeHelpers.DynamicLightsNode
    init(storage: ThreeHelpers.DynamicLightsNode) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.DynamicLightsNode()
        super.init()
    }
    @objc public static var type: String { ThreeHelpers.DynamicLightsNode.type }
    @objc public var maxDirectionalLights: Int {
        get { storage.maxDirectionalLights }
        set { storage.maxDirectionalLights = newValue }
    }
    @objc public var maxPointLights: Int {
        get { storage.maxPointLights }
        set { storage.maxPointLights = newValue }
    }
    @objc public var maxSpotLights: Int {
        get { storage.maxSpotLights }
        set { storage.maxSpotLights = newValue }
    }
    @objc public var maxHemisphereLights: Int {
        get { storage.maxHemisphereLights }
        set { storage.maxHemisphereLights = newValue }
    }
    @objc public var camera: TSWCamera? {
        get { (storage.camera).map { TSWCamera(camera: $0) } }
        set { storage.camera = (newValue).map { ($0.object as! Camera) } }
    }
    @objc public var lights: [TSWLight] { (storage.lights).map { TSWLight(light: $0) } }
    @objc public var builtinLights: [TSWLight] { (storage.builtinLights).map { TSWLight(light: $0) } }
    @objc public var hasLights: Bool { storage.hasLights }
    @objc(setLights2:) @discardableResult public func setLights(_ lights: [TSWLight]) -> TSWDynamicLightsNode {
        storage.setLights((lights).map { ($0.object as! Light) })
        return self
    }
    @objc(getBuiltinLights) public func getBuiltinLights() -> [TSWLight] {
        (storage.getBuiltinLights()).map { TSWLight(light: $0) }
    }
    @objc(updateCamera:) public func update(camera: TSWCamera?) {
        storage.update(camera: (camera).map { ($0.object as! Camera) })
    }
}

@objc(TSWExposureHueModule)
@MainActor
public class TSWExposureHueModule: NSObject {
    var storage: ThreeHelpers.ExposureHueModule
    init(storage: ThreeHelpers.ExposureHueModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ExposureHueModule()
        super.init()
    }
    @objc public var params: TSWExposureHueParams {
        get { TSWExposureHueParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWExposureHueParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.ExposureHueModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithParams:onChange:onRemove:id2:) public init(
        params: TSWColorGradingParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.ExposureHueModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWExposureHueParams)
@MainActor
public class TSWExposureHueParams: NSObject {
    var storage: ThreeHelpers.ExposureHueParams
    init(storage: ThreeHelpers.ExposureHueParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ExposureHueParams()
        super.init()
    }
    @objc public var exposure: Double {
        get { storage.exposure }
        set { storage.exposure = newValue }
    }
    @objc public var brightness: Double {
        get { storage.brightness }
        set { storage.brightness = newValue }
    }
    @objc public var hueShift: Double {
        get { storage.hueShift }
        set { storage.hueShift = newValue }
    }
    @objc(initWithExposure:brightness:hueShift:) public init(exposure: Double, brightness: Double, hueShift: Double) {
        storage = ThreeHelpers.ExposureHueParams(exposure: exposure, brightness: brightness, hueShift: hueShift)
        super.init()
    }
}

@objc(TSWExposureModule)
@MainActor
public class TSWExposureModule: NSObject {
    var storage: ThreeHelpers.ExposureModule
    init(storage: ThreeHelpers.ExposureModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ExposureModule()
        super.init()
    }
    @objc public var params: TSWExposureParams {
        get { TSWExposureParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWExposureParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.ExposureModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithParams:onChange:onRemove:id2:) public init(
        params: TSWColorGradingParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.ExposureModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWExposureParams)
@MainActor
public class TSWExposureParams: NSObject {
    var storage: ThreeHelpers.ExposureParams
    init(storage: ThreeHelpers.ExposureParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ExposureParams()
        super.init()
    }
    @objc public var exposure: Double {
        get { storage.exposure }
        set { storage.exposure = newValue }
    }
    @objc(initWithExposure:) public init(exposure: Double) {
        storage = ThreeHelpers.ExposureParams(exposure: exposure)
        super.init()
    }
}

@objc(TSWExtension)
@MainActor
public class TSWExtension: NSObject {
    var storage: ThreeHelpers.Extension
    init(storage: ThreeHelpers.Extension) {
        self.storage = storage
        super.init()
    }
    @objc public var name: String { storage.name }
    @objc public var isExtension: Bool {
        get { storage.isExtension }
        set { storage.isExtension = newValue }
    }
    @objc(initWithName:options:) public init(_ name: String, options: TSWTabOptions) {
        storage = ThreeHelpers.Extension(name, options: options.storage)
        super.init()
    }
    @objc(initializeInspector:) public func initialize(inspector: TSWInspector) {
        storage.initialize(inspector: inspector.storage)
    }
    @objc(serialize) public func serialize() -> [String: Any]? { storage.serialize() }
    @objc(deserialize:) public func deserialize(_ data: [String: Any]) { storage.deserialize(data) }
    @objc(save) public func save() { storage.save() }
    @objc(onOrientationChange:) public func onOrientationChange(_ event: TSWEvent?) {
        storage.onOrientationChange((event).map { $0.value })
    }
    @objc(onLayoutChange:) public func onLayoutChange(_ event: TSWEvent?) {
        storage.onLayoutChange((event).map { $0.value })
    }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWGraph)
@MainActor
public class TSWGraph: NSObject {
    var storage: ThreeHelpers.Graph
    init(storage: ThreeHelpers.Graph) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Graph()
        super.init()
    }
    @objc public var maxPoints: Int {
        get { storage.maxPoints }
        set { storage.maxPoints = newValue }
    }
    @objc public var limit: Double {
        get { storage.limit }
        set { storage.limit = newValue }
    }
    @objc public var limitIndex: Int {
        get { storage.limitIndex }
        set { storage.limitIndex = newValue }
    }
    @objc public var domElement: TSWInspectorElement { TSWInspectorElement(storage: storage.domElement) }
    @objc public var width: CGFloat {
        get { storage.width }
        set { storage.width = newValue }
    }
    @objc public var height: CGFloat {
        get { storage.height }
        set { storage.height = newValue }
    }
    @objc public var devicePixelRatio: Double {
        get { storage.devicePixelRatio }
        set { storage.devicePixelRatio = newValue }
    }
    @objc public var drawCount: Int { storage.drawCount }
    @objc(initWithMaxPoints:) public init(maxPoints: Int) {
        storage = ThreeHelpers.Graph(maxPoints: maxPoints)
        super.init()
    }
    @objc(resizeWidth:height:) public func resize(width: Double, height: Double) {
        storage.resize(width: width, height: height)
    }
    @objc(addLineId:color:) public func addLine(id: String, color: String) { storage.addLine(id: id, color: color) }
    @objc(addPointLineId:value:) public func addPoint(lineId: String, value: Double) {
        storage.addPoint(lineId: lineId, value: value)
    }
    @objc(resetLimit) public func resetLimit() { storage.resetLimit() }
    @objc(update) public func update() { storage.update() }
    @objc(draw) public func draw() { storage.draw() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWGraphPoint)
@MainActor
public class TSWGraphPoint: NSObject {
    var storage: CGPoint
    init(storage: CGPoint) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = CGPoint()
        super.init()
    }
    @objc public var x: Double {
        get { storage.x }
        set { storage.x = newValue }
    }
    @objc public var y: Double {
        get { storage.y }
        set { storage.y = newValue }
    }
    @objc(initWithX:y:) public init(x: Double, y: Double) {
        storage = CGPoint(x: x, y: y)
        super.init()
    }
}

@objc(TSWGroundedSkyboxError)
@MainActor
public class TSWGroundedSkyboxError: NSObject {
    var storage: ThreeHelpers.GroundedSkyboxError
    init(storage: ThreeHelpers.GroundedSkyboxError) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .invalidDimensions
        super.init()
    }
    @objc public static var invalidDimensions: TSWGroundedSkyboxError {
        TSWGroundedSkyboxError(storage: .invalidDimensions)
    }
    @objc public var localizedDescription: String { storage.localizedDescription }
}

@objc(TSWHSVColor)
@MainActor
public class TSWHSVColor: NSObject {
    var storage: ThreeHelpers.HSVColor
    init(storage: ThreeHelpers.HSVColor) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.HSVColor()
        super.init()
    }
    @objc public var h: Double {
        get { storage.h }
        set { storage.h = newValue }
    }
    @objc public var s: Double {
        get { storage.s }
        set { storage.s = newValue }
    }
    @objc public var v: Double {
        get { storage.v }
        set { storage.v = newValue }
    }
    @objc(initWithH:s:v:) public init(h: Double, s: Double, v: Double) {
        storage = ThreeHelpers.HSVColor(h: h, s: s, v: v)
        super.init()
    }
}

@objc(TSWHueModule)
@MainActor
public class TSWHueModule: NSObject {
    var storage: ThreeHelpers.HueModule
    init(storage: ThreeHelpers.HueModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.HueModule()
        super.init()
    }
    @objc public var params: TSWHueParams {
        get { TSWHueParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWHueParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.HueModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(initWithParams:onChange:onRemove:id2:) public init(
        params: TSWColorGradingParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.HueModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
            id: id,
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWHueParams)
@MainActor
public class TSWHueParams: NSObject {
    var storage: ThreeHelpers.HueParams
    init(storage: ThreeHelpers.HueParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.HueParams()
        super.init()
    }
    @objc public var hueShift: Double {
        get { storage.hueShift }
        set { storage.hueShift = newValue }
    }
    @objc(initWithHueShift:) public init(hueShift: Double) {
        storage = ThreeHelpers.HueParams(hueShift: hueShift)
        super.init()
    }
}

@objc(TSWImportedCubeInfo)
@MainActor
public class TSWImportedCubeInfo: NSObject {
    var storage: ThreeHelpers.ImportedCubeInfo
    init(storage: ThreeHelpers.ImportedCubeInfo) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ImportedCubeInfo()
        super.init()
    }
    @objc public var title: String {
        get { storage.title }
        set { storage.title = newValue }
    }
    @objc public var size: Int {
        get { storage.size }
        set { storage.size = newValue }
    }
    @objc public var dataLines: [[Double]] {
        get { storage.dataLines }
        set { storage.dataLines = newValue }
    }
    @objc public var weight: Double {
        get { storage.weight }
        set { storage.weight = newValue }
    }
    @objc(initWithTitle:size:dataLines:weight:) public init(
        title: String,
        size: Int,
        dataLines: [[Double]],
        weight: Double,
    ) {
        storage = ThreeHelpers.ImportedCubeInfo(title: title, size: size, dataLines: dataLines, weight: weight)
        super.init()
    }
}

@objc(TSWImportedCubeModule)
@MainActor
public class TSWImportedCubeModule: NSObject {
    var storage: ThreeHelpers.ImportedCubeModule
    init(storage: ThreeHelpers.ImportedCubeModule) {
        self.storage = storage
        super.init()
    }
    @objc public var params: TSWImportedCubeParams {
        get { TSWImportedCubeParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithId:cubeInfo:onChange:onRemove:) public init(
        id: String,
        cubeInfo: TSWImportedCubeInfo,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
    ) {
        storage = ThreeHelpers.ImportedCubeModule(
            id: id,
            cubeInfo: cubeInfo.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRemove: (onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            },
        )
        super.init()
    }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWImportedCubeParams)
@MainActor
public class TSWImportedCubeParams: NSObject {
    var storage: ThreeHelpers.ImportedCubeParams
    init(storage: ThreeHelpers.ImportedCubeParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ImportedCubeParams()
        super.init()
    }
    @objc public var title: String {
        get { storage.title }
        set { storage.title = newValue }
    }
    @objc public var size: Int {
        get { storage.size }
        set { storage.size = newValue }
    }
    @objc public var dataLines: [[Double]] {
        get { storage.dataLines }
        set { storage.dataLines = newValue }
    }
    @objc public var weight: Double {
        get { storage.weight }
        set { storage.weight = newValue }
    }
    @objc(initWithTitle:size:dataLines:weight:) public init(
        title: String,
        size: Int,
        dataLines: [[Double]],
        weight: Double,
    ) {
        storage = ThreeHelpers.ImportedCubeParams(title: title, size: size, dataLines: dataLines, weight: weight)
        super.init()
    }
}

@objc(TSWInspector)
@MainActor
public class TSWInspector: NSObject {
    var storage: ThreeHelpers.Inspector
    init(storage: ThreeHelpers.Inspector) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Inspector()
        super.init()
    }
    @objc public var nonce: String? { storage.nonce }
    @objc public var profiler: TSWProfiler { TSWProfiler(storage: storage.profiler) }
    @objc public var performance: TSWPerformance { TSWPerformance(storage: storage.performance) }
    @objc public var memory: TSWMemory { TSWMemory(storage: storage.memory) }
    @objc public var console: TSWConsole { TSWConsole(storage: storage.console) }
    @objc public var parameters: TSWParameters { TSWParameters(storage: storage.parameters) }
    @objc public var viewer: TSWViewer { TSWViewer(storage: storage.viewer) }
    @objc public var timeline: TSWTimeline { TSWTimeline(storage: storage.timeline) }
    @objc public var settings: TSWSettings { TSWSettings(storage: storage.settings) }
    @objc public var once: [String: Bool] {
        get { storage.once }
        set { storage.once = newValue }
    }
    @objc public var displayCycle: TSWInspectorDisplayCycle {
        get { TSWInspectorDisplayCycle(storage: storage.displayCycle) }
        set { storage.displayCycle = newValue.storage }
    }
    @objc public var domElement: TSWInspectorElement { TSWInspectorElement(storage: storage.domElement) }
    @objc(initWithOptions:) public init(options: TSWInspectorOptions) {
        storage = ThreeHelpers.Inspector(options: options.storage)
        super.init()
    }
    @objc(isVertical) public func isVertical() -> Bool { storage.isVertical() }
    @objc(onExtensionName:callback:) @discardableResult public func onExtension(
        name: String,
        _ callback: @escaping (TSWExtension) -> Void,
    ) -> TSWInspector {
        storage.onExtension(
            name: name,
            (({ (callback: @escaping (TSWExtension) -> Void) in
                { (a0: ThreeHelpers.Extension) in callback(TSWExtension(storage: a0)) }
            }))(callback),
        )
        return self
    }
    @objc(hide) public func hide() { storage.hide() }
    @objc(show) public func show() { storage.show() }
    @objc(setVisible:) @discardableResult public func setVisible(_ value: Bool) -> TSWInspector {
        storage.setVisible(value)
        return self
    }
    @objc(getVisible) public func getVisible() -> Bool { storage.getVisible() }
    @objc(getSize) public func getSize() -> CGSize { storage.getSize() }
    @objc(setActiveTab:) @discardableResult public func setActiveTab(_ tab: TSWTab) -> TSWInspector {
        storage.setActiveTab(tab.storage)
        return self
    }
    @objc(setActiveTab2:) @discardableResult public func setActiveTab(_ id: String) -> TSWInspector {
        storage.setActiveTab(id)
        return self
    }
    @objc(setHorizontalAlign:) @discardableResult public func setHorizontalAlign(_ value: String) -> TSWInspector {
        storage.setHorizontalAlign(value)
        return self
    }
    @objc(setVerticalAlign:) @discardableResult public func setVerticalAlign(_ value: String) -> TSWInspector {
        storage.setVerticalAlign(value)
        return self
    }
    @objc(addTab:) @discardableResult public func addTab(_ tab: TSWTab) -> TSWInspector {
        storage.addTab(tab.storage)
        return self
    }
    @objc(removeTab:) @discardableResult public func removeTab(_ tab: TSWTab?) -> TSWInspector {
        storage.removeTab((tab).map { $0.storage })
        return self
    }
    @objc(setActiveExtension:value:) @discardableResult public func setActiveExtension(
        _ name: String,
        _ value: Bool,
    ) -> TSWInspector {
        storage.setActiveExtension(name, value)
        return self
    }
    @objc(resolveConsoleOnce:message:) public func resolveConsoleOnce(_ type: String, _ message: String) {
        storage.resolveConsoleOnce(type, message)
    }
    @objc(resolveConsole:message:stackTrace:) public func resolveConsole(
        _ type: String,
        _ message: String,
        stackTrace: TSWInspectorStackTrace?,
    ) { storage.resolveConsole(type, message, stackTrace: (stackTrace).map { $0.storage }) }
    @objc(setRenderer:) @discardableResult public func setRenderer(
        _ renderer: TSWInspectorRendererSource?
    ) -> TSWInspector {
        storage.setRenderer((renderer).map { $0.storage })
        return self
    }
    @objc(createParameters:) public func createParameters(_ name: String) -> TSWParametersGroup {
        TSWParametersGroup(storage: storage.createParameters(name))
    }
    @objc(getStatsData:) public func getStatsData(_ cid: String) -> TSWInspectorStatsData {
        TSWInspectorStatsData(storage: storage.getStatsData(cid))
    }
    @objc(resolveStats:) public func resolveStats(_ stats: TSWObjectStats) { storage.resolveStats(stats.storage) }
    @objc(getNodes) public func getNodes() -> [Any]? { storage.getNodes() }
    @objc(getAverageDeltaTime:property:frames:) public func getAverageDeltaTime(
        _ statsData: TSWInspectorStatsData,
        _ property: String,
        frames: NSNumber?,
    ) -> Double {
        storage.getAverageDeltaTime(statsData.storage, property, frames: (frames).map { CGFloat($0.doubleValue) })
    }
    @objc(updateTabs) public func updateTabs() { storage.updateTabs() }
    @objc(resolveFrame:) public func resolveFrame(_ frame: TSWInspectorFrame) { storage.resolveFrame(frame.storage) }
    @objc(updateCycle:) public func updateCycle(_ cycle: TSWInspectorCycle) { storage.updateCycle(cycle.storage) }
    @objc(dispose) public func dispose() { storage.dispose() }
}
