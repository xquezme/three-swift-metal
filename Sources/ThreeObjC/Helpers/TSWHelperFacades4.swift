import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWStyle)
@MainActor
public class TSWStyle: NSObject {
    public override init() { super.init() }
    @objc public static var revision: String { ThreeHelpers.Style.revision }
    @objc public static var profilerBackground: String { ThreeHelpers.Style.profilerBackground }
    @objc public static var profilerHeaderBackground: String { ThreeHelpers.Style.profilerHeaderBackground }
    @objc public static var profilerHeader: String { ThreeHelpers.Style.profilerHeader }
    @objc public static var profilerBorder: String { ThreeHelpers.Style.profilerBorder }
    @objc public static var textPrimary: String { ThreeHelpers.Style.textPrimary }
    @objc public static var textSecondary: String { ThreeHelpers.Style.textSecondary }
    @objc public static var colorAccent: String { ThreeHelpers.Style.colorAccent }
    @objc public static var colorGreen: String { ThreeHelpers.Style.colorGreen }
    @objc public static var colorYellow: String { ThreeHelpers.Style.colorYellow }
    @objc public static var colorRed: String { ThreeHelpers.Style.colorRed }
    @objc public static var colorFPS: String { ThreeHelpers.Style.colorFPS }
    @objc public static var colorCall: String { ThreeHelpers.Style.colorCall }
    @objc public static var fontFamily: String { ThreeHelpers.Style.fontFamily }
    @objc public static var fontMono: String { ThreeHelpers.Style.fontMono }
    @objc public static var cssVariables: [String: String] { ThreeHelpers.Style.cssVariables }
    @objc public static var isInitialized: Bool { ThreeHelpers.Style.isInitialized }
    @objc public static var nonce: String? { ThreeHelpers.Style.nonce }
    @objc(initializeContainer:nonce:) public static func initialize(container: AnyObject?, nonce: String?) -> String {
        ThreeHelpers.Style.initialize(container: container, nonce: nonce)
    }
    @objc public static var cssText: String { ThreeHelpers.Style.cssText }
}

@objc(TSWTSLGraphLoader)
@MainActor
public class TSWTSLGraphLoader: NSObject {
    var storage: ThreeHelpers.TSLGraphLoader
    init(storage: ThreeHelpers.TSLGraphLoader) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.TSLGraphLoader()
        super.init()
    }
    @objc public var manager: TSWLoadingManager {
        get { TSWLoadingManager(value: storage.manager) }
        set { storage.manager = newValue.value }
    }
    @objc public var path: String {
        get { storage.path }
        set { storage.path = newValue }
    }
    @objc public var requestHeader: [String: String] {
        get { storage.requestHeader }
        set { storage.requestHeader = newValue }
    }
    @objc public static var hasGraphs: Bool { ThreeHelpers.TSLGraphLoader.hasGraphs }
    @objc(initWithManager:) public init(_ manager: TSWLoadingManager?) {
        storage = ThreeHelpers.TSLGraphLoader((manager).map { $0.value })
        super.init()
    }
    @objc(setPath2:) @discardableResult public func setPath(_ path: String) -> TSWTSLGraphLoader {
        storage.setPath(path)
        return self
    }
    @objc(setRequestHeader2:) @discardableResult public func setRequestHeader(
        _ headers: [String: String]
    ) -> TSWTSLGraphLoader {
        storage.setRequestHeader(headers)
        return self
    }
    @objc(abort) @discardableResult public func abort() -> TSWTSLGraphLoader {
        storage.abort()
        return self
    }
    @objc(getCodes) public static func getCodes() -> [String: Any] { ThreeHelpers.TSLGraphLoader.getCodes() }
    @objc(setCodes:) public static func setCodes(_ codes: [String: Any]) { ThreeHelpers.TSLGraphLoader.setCodes(codes) }
    @objc(setGraph:graphData:) public static func setGraph(_ graphId: String, _ graphData: Any) {
        ThreeHelpers.TSLGraphLoader.setGraph(graphId, graphData)
    }
    @objc(getGraph:) public static func getGraph(_ graphId: String) -> Any? {
        ThreeHelpers.TSLGraphLoader.getGraph(graphId)
    }
    @objc(deleteGraph:) public static func deleteGraph(_ graphId: String) {
        ThreeHelpers.TSLGraphLoader.deleteGraph(graphId)
    }
    @objc(clearGraphs) public static func clearGraphs() { ThreeHelpers.TSLGraphLoader.clearGraphs() }
}

@objc(TSWTSLGraphLoaderApplier)
@MainActor
public class TSWTSLGraphLoaderApplier: NSObject {
    var storage: ThreeHelpers.TSLGraphLoaderApplier
    init(storage: ThreeHelpers.TSLGraphLoaderApplier) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.TSLGraphLoaderApplier()
        super.init()
    }
    @objc(apply:) public func apply(_ scene: TSWObject3D) { storage.apply(scene.object) }
}

@objc(TSWTSLGraphLoaderError)
@MainActor
public class TSWTSLGraphLoaderError: NSObject {
    var storage: ThreeHelpers.TSLGraphLoaderError
    init(storage: ThreeHelpers.TSLGraphLoaderError) {
        self.storage = storage
        super.init()
    }
    @objc public var localizedDescription: String { storage.localizedDescription }
    @objc public var failureReason: String? { storage.failureReason }
    @objc public var recoverySuggestion: String? { storage.recoverySuggestion }
    @objc public var helpAnchor: String? { storage.helpAnchor }
    @objc public var message: String { storage.message }
    @objc public var errorDescription: String? { storage.errorDescription }
    @objc(initWithMessage:) public init(_ message: String) {
        storage = ThreeHelpers.TSLGraphLoaderError(message)
        super.init()
    }
}

@objc(TSWTab)
@MainActor
public class TSWTab: NSObject {
    var storage: ThreeHelpers.Tab
    init(storage: ThreeHelpers.Tab) {
        self.storage = storage
        super.init()
    }
    @objc public var title: String { storage.title }
    @objc public var id: String { storage.id }
    @objc public var button: TSWInspectorElement { TSWInspectorElement(storage: storage.button) }
    @objc public var content: TSWInspectorElement { TSWInspectorElement(storage: storage.content) }
    @objc public var isVisible: Bool {
        get { storage.isVisible }
        set { storage.isVisible = newValue }
    }
    @objc public var isDetached: Bool {
        get { storage.isDetached }
        set { storage.isDetached = newValue }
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
    @objc public var builtinButton: TSWInspectorElement? {
        get { (storage.builtinButton).map { TSWInspectorElement(storage: $0) } }
        set { storage.builtinButton = (newValue).map { $0.storage } }
    }
    @objc public var miniContent: TSWInspectorElement? {
        get { (storage.miniContent).map { TSWInspectorElement(storage: $0) } }
        set { storage.miniContent = (newValue).map { $0.storage } }
    }
    @objc public var profiler: TSWProfiler? {
        get { (storage.profiler).map { TSWProfiler(storage: $0) } }
        set { storage.profiler = (newValue).map { $0.storage } }
    }
    @objc public var onVisibilityChange: (() -> Void)? {
        get {
            (storage.onVisibilityChange).map { (({ (callback: @escaping () -> Void) in { () in callback() } }))($0) }
        }
        set {
            storage.onVisibilityChange = (newValue).map {
                (({ (callback: @escaping () -> Void) in { () in callback() } }))($0)
            }
        }
    }
    @objc public var originalIndex: NSNumber? {
        get { (storage.originalIndex).map { NSNumber(value: $0) } }
        set { storage.originalIndex = (newValue).map { $0.intValue } }
    }
    @objc public var inspector: AnyObject? { storage.inspector }
    @objc public var isActive: Bool {
        get { storage.isActive }
        set { storage.isActive = newValue }
    }
    @objc(initWithTitle:options:) public init(_ title: String, options: TSWTabOptions) {
        storage = ThreeHelpers.Tab(title, options: options.storage)
        super.init()
    }
    @objc(initWithTitle:allowDetach:builtin:icon:) public init(
        _ title: String,
        allowDetach: Bool,
        builtin: Bool,
        icon: String?,
    ) {
        storage = ThreeHelpers.Tab(title, allowDetach: allowDetach, builtin: builtin, icon: icon)
        super.init()
    }
    @objc(initialize) public func initialize() { storage.initialize() }
    @objc(update) public func update() { storage.update() }
    @objc(setActive:) public func setActive(_ isActive: Bool) { storage.setActive(isActive) }
    @objc(show) public func show() { storage.show() }
    @objc(hide) public func hide() { storage.hide() }
    @objc(showBuiltin) public func showBuiltin() { storage.showBuiltin() }
    @objc(hideBuiltin) public func hideBuiltin() { storage.hideBuiltin() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWTabOptions)
@MainActor
public class TSWTabOptions: NSObject {
    var storage: ThreeHelpers.TabOptions
    init(storage: ThreeHelpers.TabOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.TabOptions()
        super.init()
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
    @objc(initWithAllowDetach:builtin:icon:) public init(allowDetach: Bool, builtin: Bool, icon: String?) {
        storage = ThreeHelpers.TabOptions(allowDetach: allowDetach, builtin: builtin, icon: icon)
        super.init()
    }
}

@objc(TSWTextureHelperGPU)
@MainActor
public class TSWTextureHelperGPU: NSObject {
    var storage: ThreeHelpers.TextureHelperGPU
    init(storage: ThreeHelpers.TextureHelperGPU) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.TextureHelperGPU()
        super.init()
    }
    @objc(initWithTexture:width:height:depth:) public init(
        _ texture: TSWTexture,
        width: CGFloat,
        height: CGFloat,
        depth: CGFloat,
    ) {
        storage = ThreeHelpers.TextureHelperGPU(texture.texture, width: width, height: height, depth: depth)
        super.init()
    }
}

@objc(TSWTileShadowBounds)
@MainActor
public class TSWTileShadowBounds: NSObject {
    var storage: ThreeHelpers.TileShadowBounds
    init(storage: ThreeHelpers.TileShadowBounds) {
        self.storage = storage
        super.init()
    }
    @objc public var top: CGFloat {
        get { storage.top }
        set { storage.top = newValue }
    }
    @objc public var bottom: CGFloat {
        get { storage.bottom }
        set { storage.bottom = newValue }
    }
    @objc public var left: CGFloat {
        get { storage.left }
        set { storage.left = newValue }
    }
    @objc public var right: CGFloat {
        get { storage.right }
        set { storage.right = newValue }
    }
    @objc public var width: CGFloat { storage.width }
    @objc public var height: CGFloat { storage.height }
    @objc(initWithTop:bottom:left:right:) public init(top: CGFloat, bottom: CGFloat, left: CGFloat, right: CGFloat) {
        storage = ThreeHelpers.TileShadowBounds(top: top, bottom: bottom, left: left, right: right)
        super.init()
    }
}

@objc(TSWTileShadowCoordNodes)
@MainActor
public class TSWTileShadowCoordNodes: NSObject {
    var storage: ThreeHelpers.TileShadowCoordNodes
    init(storage: ThreeHelpers.TileShadowCoordNodes) {
        self.storage = storage
        super.init()
    }
}

@objc(TSWTileShadowEntry)
@MainActor
public class TSWTileShadowEntry: NSObject {
    var storage: ThreeHelpers.TileShadowEntry
    init(storage: ThreeHelpers.TileShadowEntry) {
        self.storage = storage
        super.init()
    }
    @objc public var light: TSWDirectionalLight { tswWrapDirectionalLight(storage.light) }
    @objc public var shadow: TSWLightShadow { TSWLightShadow.wrap(storage.shadow) }
    @objc public var camera: TSWCamera { TSWCamera(camera: storage.camera) }
    @objc public var depthLayer: Int { storage.depthLayer }
    @objc(initWithLight:shadow:camera:depthLayer:) public init(
        light: TSWDirectionalLight,
        shadow: TSWLightShadow,
        camera: TSWCamera,
        depthLayer: Int,
    ) {
        storage = ThreeHelpers.TileShadowEntry(
            light: (light.object as! DirectionalLight),
            shadow: shadow.value,
            camera: (camera.object as! Camera),
            depthLayer: depthLayer,
        )
        super.init()
    }
}

@objc(TSWTileShadowNode)
@MainActor
public class TSWTileShadowNode: NSObject {
    var storage: ThreeHelpers.TileShadowNode
    init(storage: ThreeHelpers.TileShadowNode) {
        self.storage = storage
        super.init()
    }
    @objc public static var type: String { ThreeHelpers.TileShadowNode.type }
    @objc public var originalLight: TSWLight { TSWLight(light: storage.originalLight) }
    @objc public var config: TSWTileShadowNodeConfig {
        get { TSWTileShadowNodeConfig(storage: storage.config) }
        set { storage.config = newValue.storage }
    }
    @objc public var debug: Bool {
        get { storage.debug }
        set { storage.debug = newValue }
    }
    @objc public var shadowSize: TSWTileShadowBounds {
        get { TSWTileShadowBounds(storage: storage.shadowSize) }
        set { storage.shadowSize = newValue.storage }
    }
    @objc public var initialLightDirection: TSWVector3 {
        get { TSWVector3(value: storage.initialLightDirection) }
        set { storage.initialLightDirection = newValue.value }
    }
    @objc public var tiles: [TSWTileShadowTile] {
        get { (storage.tiles).map { TSWTileShadowTile(storage: $0) } }
        set { storage.tiles = (newValue).map { $0.storage } }
    }
    @objc public var lights: [TSWDirectionalLight] { (storage.lights).map { tswWrapDirectionalLight($0) } }
    @objc public var shadowNodes: [TSWTileShadowEntry] { (storage.shadowNodes).map { TSWTileShadowEntry(storage: $0) } }
    @objc public var depthTexture: TSWTexture? {
        get { (storage.depthTexture).map { TSWTexture(texture: $0) } }
        set { storage.depthTexture = (newValue).map { ($0.texture as! DepthTexture) } }
    }
    @objc public var shadowTexture: TSWTexture? {
        get { (storage.shadowTexture).map { TSWTexture(texture: $0) } }
        set { storage.shadowTexture = (newValue).map { $0.texture } }
    }
    @objc public var isInitialized: Bool { storage.isInitialized }
    @objc(initWithLight:options:) public init(light: TSWLight, options: TSWTileShadowNodeOptions) {
        storage = ThreeHelpers.TileShadowNode(light: (light.object as! Light), options: options.storage)
        super.init()
    }
    @objc(generateTiles:tilesY:) public func generateTiles(_ tilesX: Int, _ tilesY: Int) -> [TSWTileShadowTile] {
        (storage.generateTiles(tilesX, tilesY)).map { TSWTileShadowTile(storage: $0) }
    }
    @objc(updateLightDirection) public func updateLightDirection() { storage.updateLightDirection() }
    @objc(initializeParent:) public func initialize(parent: TSWObject3D?) {
        storage.initialize(parent: (parent).map { $0.object })
    }
    @objc(update) public func update() { storage.update() }
    @objc(makeRenderPlanScene:camera:) public func makeRenderPlan(
        scene: TSWScene,
        camera: TSWCamera,
    ) -> [TSWTileShadowRenderItem] {
        (storage.makeRenderPlan(scene: (scene.object as! Scene), camera: (camera.object as! Camera))).map {
            TSWTileShadowRenderItem(storage: $0)
        }
    }
    @objc(disposeLightsAndNodes) public func disposeLightsAndNodes() { storage.disposeLightsAndNodes() }
    @objc(disposeResources) public func disposeResources() { storage.disposeResources() }
}

@objc(TSWTileShadowNodeConfig)
@MainActor
public class TSWTileShadowNodeConfig: NSObject {
    var storage: ThreeHelpers.TileShadowNodeConfig
    init(storage: ThreeHelpers.TileShadowNodeConfig) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.TileShadowNodeConfig()
        super.init()
    }
    @objc public var tilesX: Int {
        get { storage.tilesX }
        set { storage.tilesX = newValue }
    }
    @objc public var tilesY: Int {
        get { storage.tilesY }
        set { storage.tilesY = newValue }
    }
    @objc public var resolution: TSWVector2 {
        get { TSWVector2(value: storage.resolution) }
        set { storage.resolution = newValue.value }
    }
    @objc public var depthType: TSWTextureDataType {
        get { TSWTextureDataType(value: storage.depthType) }
        set { storage.depthType = newValue.value }
    }
    @objc public var debug: Bool {
        get { storage.debug }
        set { storage.debug = newValue }
    }
    @objc(initWithTilesX:tilesY:resolution:depthType:debug:) public init(
        tilesX: Int,
        tilesY: Int,
        resolution: TSWVector2,
        depthType: TSWTextureDataType,
        debug: Bool,
    ) {
        storage = ThreeHelpers.TileShadowNodeConfig(
            tilesX: tilesX,
            tilesY: tilesY,
            resolution: resolution.value,
            depthType: depthType.value,
            debug: debug,
        )
        super.init()
    }
}

@objc(TSWTileShadowNodeHelper)
@MainActor
public class TSWTileShadowNodeHelper: NSObject {
    var storage: ThreeHelpers.TileShadowNodeHelper
    init(storage: ThreeHelpers.TileShadowNodeHelper) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.TileShadowNodeHelper()
        super.init()
    }
    @objc public var tileShadowNode: TSWTileShadowNode { TSWTileShadowNode(storage: storage.tileShadowNode) }
    @objc public var config: TSWTileShadowNodeConfig { TSWTileShadowNodeConfig(storage: storage.config) }
    @objc public var tiles: [TSWTileShadowTile] { (storage.tiles).map { TSWTileShadowTile(storage: $0) } }
    @objc public var debugMeshes: [TSWMesh] { (storage.debugMeshes).map { TSWMesh(mesh: $0) } }
    @objc public var initialized: Bool { storage.initialized }
    @objc public var screenSize: TSWVector2 {
        get { TSWVector2(value: storage.screenSize) }
        set { storage.screenSize = newValue.value }
    }
    @objc(initWithTileShadowNode:) public init(tileShadowNode: TSWTileShadowNode) {
        storage = ThreeHelpers.TileShadowNodeHelper(tileShadowNode: tileShadowNode.storage)
        super.init()
    }
    @objc(initialize) public func initialize() { storage.initialize() }
    @objc(update) public func update() { storage.update() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWTileShadowNodeHelperError)
@MainActor
public class TSWTileShadowNodeHelperError: NSObject {
    var storage: ThreeHelpers.TileShadowNodeHelperError
    init(storage: ThreeHelpers.TileShadowNodeHelperError) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .missingTileShadowNode
        super.init()
    }
    @objc public static var missingTileShadowNode: TSWTileShadowNodeHelperError {
        TSWTileShadowNodeHelperError(storage: .missingTileShadowNode)
    }
    @objc public var localizedDescription: String { storage.localizedDescription }
    @objc public var failureReason: String? { storage.failureReason }
    @objc public var recoverySuggestion: String? { storage.recoverySuggestion }
    @objc public var helpAnchor: String? { storage.helpAnchor }
    @objc public var errorDescription: String? { storage.errorDescription }
}

@objc(TSWTileShadowNodeOptions)
@MainActor
public class TSWTileShadowNodeOptions: NSObject {
    var storage: ThreeHelpers.TileShadowNodeOptions
    init(storage: ThreeHelpers.TileShadowNodeOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.TileShadowNodeOptions()
        super.init()
    }
    @objc public var tilesX: Int {
        get { storage.tilesX }
        set { storage.tilesX = newValue }
    }
    @objc public var tilesY: Int {
        get { storage.tilesY }
        set { storage.tilesY = newValue }
    }
    @objc public var resolution: TSWVector2? {
        get { (storage.resolution).map { TSWVector2(value: $0) } }
        set { storage.resolution = (newValue).map { $0.value } }
    }
    @objc public var depthType: TSWTextureDataType {
        get { TSWTextureDataType(value: storage.depthType) }
        set { storage.depthType = newValue.value }
    }
    @objc public var debug: Bool {
        get { storage.debug }
        set { storage.debug = newValue }
    }
    @objc(initWithTilesX:tilesY:resolution:depthType:debug:) public init(
        tilesX: Int,
        tilesY: Int,
        resolution: TSWVector2?,
        depthType: TSWTextureDataType,
        debug: Bool,
    ) {
        storage = ThreeHelpers.TileShadowNodeOptions(
            tilesX: tilesX,
            tilesY: tilesY,
            resolution: (resolution).map { $0.value },
            depthType: depthType.value,
            debug: debug,
        )
        super.init()
    }
}

@objc(TSWTileShadowRenderItem)
@MainActor
public class TSWTileShadowRenderItem: NSObject {
    var storage: ThreeHelpers.TileShadowRenderItem
    init(storage: ThreeHelpers.TileShadowRenderItem) {
        self.storage = storage
        super.init()
    }
    @objc public var light: TSWDirectionalLight { tswWrapDirectionalLight(storage.light) }
    @objc public var shadow: TSWLightShadow { TSWLightShadow.wrap(storage.shadow) }
    @objc public var camera: TSWCamera { TSWCamera(camera: storage.camera) }
    @objc public var depthLayer: Int { storage.depthLayer }
    @objc(initWithLight:shadow:camera:depthLayer:) public init(
        light: TSWDirectionalLight,
        shadow: TSWLightShadow,
        camera: TSWCamera,
        depthLayer: Int,
    ) {
        storage = ThreeHelpers.TileShadowRenderItem(
            light: (light.object as! DirectionalLight),
            shadow: shadow.value,
            camera: (camera.object as! Camera),
            depthLayer: depthLayer,
        )
        super.init()
    }
}

@objc(TSWTileShadowTile)
@MainActor
public class TSWTileShadowTile: NSObject {
    var storage: ThreeHelpers.TileShadowTile
    init(storage: ThreeHelpers.TileShadowTile) {
        self.storage = storage
        super.init()
    }
    @objc public var x: [CGFloat] {
        get { storage.x }
        set { storage.x = newValue }
    }
    @objc public var y: [CGFloat] {
        get { storage.y }
        set { storage.y = newValue }
    }
    @objc public var index: Int {
        get { storage.index }
        set { storage.index = newValue }
    }
    @objc(initWithX:y:index:) public init(x: [CGFloat], y: [CGFloat], index: Int) {
        storage = ThreeHelpers.TileShadowTile(x: x, y: y, index: index)
        super.init()
    }
}

@objc(TSWTimeline)
@MainActor
public class TSWTimeline: NSObject {
    var storage: ThreeHelpers.Timeline
    init(storage: ThreeHelpers.Timeline) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Timeline()
        super.init()
    }
    @objc public var graph: TSWGraph { TSWGraph(storage: storage.graph) }
    @objc public var recordButton: TSWInspectorElement { TSWInspectorElement(storage: storage.recordButton) }
    @objc public var clearButton: TSWInspectorElement { TSWInspectorElement(storage: storage.clearButton) }
    @objc public var viewModeSelect: TSWInspectorElement { TSWInspectorElement(storage: storage.viewModeSelect) }
    @objc public var recordRefreshButton: TSWInspectorElement {
        TSWInspectorElement(storage: storage.recordRefreshButton)
    }
    @objc public var exportButton: TSWInspectorElement { TSWInspectorElement(storage: storage.exportButton) }
    @objc public var frameInfo: TSWInspectorElement { TSWInspectorElement(storage: storage.frameInfo) }
    @objc public var graphSlider: TSWInspectorElement { TSWInspectorElement(storage: storage.graphSlider) }
    @objc public var hoverIndicator: TSWInspectorElement { TSWInspectorElement(storage: storage.hoverIndicator) }
    @objc public var playhead: TSWInspectorElement { TSWInspectorElement(storage: storage.playhead) }
    @objc public var timelineContent: TSWInspectorElement { TSWInspectorElement(storage: storage.timelineContent) }
    @objc public var isRecording: Bool {
        get { storage.isRecording }
        set { storage.isRecording = newValue }
    }
    @objc public var frames: [TSWTimelineFrame] {
        get { (storage.frames).map { TSWTimelineFrame(storage: $0) } }
        set { storage.frames = (newValue).map { $0.storage } }
    }
    @objc public var currentFrame: TSWTimelineFrame? {
        get { (storage.currentFrame).map { TSWTimelineFrame(storage: $0) } }
        set { storage.currentFrame = (newValue).map { $0.storage } }
    }
    @objc public var isHierarchicalView: Bool {
        get { storage.isHierarchicalView }
        set { storage.isHierarchicalView = newValue }
    }
    @objc public var baseTriangles: Int {
        get { storage.baseTriangles }
        set { storage.baseTriangles = newValue }
    }
    @objc public var selectedFrameIndex: Int {
        get { storage.selectedFrameIndex }
        set { storage.selectedFrameIndex = newValue }
    }
    @objc public var fixedScreenX: Double {
        get { storage.fixedScreenX }
        set { storage.fixedScreenX = newValue }
    }
    @objc public var isTrackingLatest: Bool {
        get { storage.isTrackingLatest }
        set { storage.isTrackingLatest = newValue }
    }
    @objc public var isManualScrubbing: Bool {
        get { storage.isManualScrubbing }
        set { storage.isManualScrubbing = newValue }
    }
    @objc public var renderer: TSWInspectorRendererSource? {
        get { (storage.renderer).map { TSWInspectorRendererSource(storage: $0) } }
        set { storage.renderer = (newValue).map { $0.storage } }
    }
    @objc(initWithOptions:) public init(options: TSWTabOptions) {
        storage = ThreeHelpers.Timeline(options: options.storage)
        super.init()
    }
    @objc(initializeInspector:) public func initialize(inspector: TSWInspector) {
        storage.initialize(inspector: inspector.storage)
    }
    @objc(setActive:) public func setActive(_ isActive: Bool) { storage.setActive(isActive) }
    @objc(buildHeader) public func buildHeader() { storage.buildHeader() }
    @objc(buildUI) public func buildUI() { storage.buildUI() }
    @objc(setRenderer2:) public func setRenderer(_ renderer: TSWInspectorRendererSource?) {
        storage.setRenderer((renderer).map { $0.storage })
    }
    @objc(toggleRecording) public func toggleRecording() { storage.toggleRecording() }
    @objc(startRecording) public func startRecording() { storage.startRecording() }
    @objc(stopRecording) public func stopRecording() { storage.stopRecording() }
    @objc(updateInspector:) public func update(inspector: TSWInspector) { storage.update(inspector: inspector.storage) }
    @objc(clear) public func clear() { storage.clear() }
    @objc(exportData) public func exportData() -> String? { storage.exportData() }
    @objc(getColorForMethod:) public func getColorForMethod(_ method: String) -> String {
        storage.getColorForMethod(method)
    }
    @objc(getColorForCall:) public func getColorForCall(_ call: TSWTimelineCall) -> String {
        storage.getColorForCall(call.storage)
    }
    @objc(renderSlider) public func renderSlider() { storage.renderSlider() }
    @objc(selectFrame:) public func selectFrame(_ index: Int) { storage.selectFrame(index) }
    @objc(clearActiveBlocks) public func clearActiveBlocks() { storage.clearActiveBlocks() }
    @objc(updateVisibleBlocks) public func updateVisibleBlocks() { storage.updateVisibleBlocks() }
    @objc(createBlock:) public func createBlock(_ call: TSWTimelineCall) -> TSWInspectorElement {
        TSWInspectorElement(storage: storage.createBlock(call.storage))
    }
    @objc(renderTimelineTrack:) public func renderTimelineTrack(_ frame: TSWTimelineFrame) {
        storage.renderTimelineTrack(frame.storage)
    }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWTimelineCall)
@MainActor
public class TSWTimelineCall: NSObject {
    var storage: ThreeHelpers.TimelineCall
    init(storage: ThreeHelpers.TimelineCall) {
        self.storage = storage
        super.init()
    }
    @objc public var method: String {
        get { storage.method }
        set { storage.method = newValue }
    }
    @objc public var name: String {
        get { storage.name }
        set { storage.name = newValue }
    }
    @objc public var start: Double {
        get { storage.start }
        set { storage.start = newValue }
    }
    @objc public var duration: Double {
        get { storage.duration }
        set { storage.duration = newValue }
    }
    @objc public var gpu: Double {
        get { storage.gpu }
        set { storage.gpu = newValue }
    }
    @objc(initWithMethod:name:start:duration:gpu:) public init(
        method: String,
        name: String,
        start: Double,
        duration: Double,
        gpu: Double,
    ) {
        storage = ThreeHelpers.TimelineCall(method: method, name: name, start: start, duration: duration, gpu: gpu)
        super.init()
    }
}

@objc(TSWTimelineFrame)
@MainActor
public class TSWTimelineFrame: NSObject {
    var storage: ThreeHelpers.TimelineFrame
    init(storage: ThreeHelpers.TimelineFrame) {
        self.storage = storage
        super.init()
    }
    @objc public var id: Int {
        get { storage.id }
        set { storage.id = newValue }
    }
    @objc public var fps: Double {
        get { storage.fps }
        set { storage.fps = newValue }
    }
    @objc public var triangles: Int {
        get { storage.triangles }
        set { storage.triangles = newValue }
    }
    @objc public var deltaTime: Double {
        get { storage.deltaTime }
        set { storage.deltaTime = newValue }
    }
    @objc public var calls: [TSWTimelineCall] {
        get { (storage.calls).map { TSWTimelineCall(storage: $0) } }
        set { storage.calls = (newValue).map { $0.storage } }
    }
    @objc(initWithId:fps:triangles:deltaTime:calls:) public init(
        id: Int,
        fps: Double,
        triangles: Int,
        deltaTime: Double,
        calls: [TSWTimelineCall],
    ) {
        storage = ThreeHelpers.TimelineFrame(
            id: id,
            fps: fps,
            triangles: triangles,
            deltaTime: deltaTime,
            calls: (calls).map { $0.storage },
        )
        super.init()
    }
}

@objc(TSWTreeMaterialParameters)
@MainActor
public class TSWTreeMaterialParameters: NSObject {
    var storage: ThreeHelpers.TreeMaterialParameters
    init(storage: ThreeHelpers.TreeMaterialParameters) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.TreeMaterialParameters()
        super.init()
    }
    @objc public var barkColor: TSWColor {
        get { TSWColor(value: storage.barkColor) }
        set { storage.barkColor = newValue.value }
    }
    @objc public var barkScale: TSWVector3 {
        get { TSWVector3(value: storage.barkScale) }
        set { storage.barkScale = newValue.value }
    }
    @objc(initWithBarkColor:barkScale:) public init(barkColor: TSWColor, barkScale: TSWVector3) {
        storage = ThreeHelpers.TreeMaterialParameters(barkColor: barkColor.value, barkScale: barkScale.value)
        super.init()
    }
}

@objc(TSWUnwrapUVsChart)
@MainActor
public class TSWUnwrapUVsChart: NSObject {
    var storage: ThreeHelpers.UnwrapUVsChart
    init(storage: ThreeHelpers.UnwrapUVsChart) {
        self.storage = storage
        super.init()
    }
    @objc public var x: CGFloat {
        get { CGFloat(storage.origin.x) }
        set { storage.origin.x = CGFloat(newValue) }
    }
    @objc public var y: CGFloat {
        get { CGFloat(storage.origin.y) }
        set { storage.origin.y = CGFloat(newValue) }
    }
    @objc public var width: CGFloat {
        get { CGFloat(storage.size.width) }
        set { storage.size.width = CGFloat(newValue) }
    }
    @objc public var height: CGFloat {
        get { CGFloat(storage.size.height) }
        set { storage.size.height = CGFloat(newValue) }
    }
}

@objc(TSWUnwrapUVsMesh)
@MainActor
public class TSWUnwrapUVsMesh: NSObject {
    var storage: ThreeHelpers.UnwrapUVsMesh
    init(storage: ThreeHelpers.UnwrapUVsMesh) {
        self.storage = storage
        super.init()
    }
    @objc public var sourceVertices: Int {
        get { storage.sourceVertices }
        set { storage.sourceVertices = newValue }
    }
    @objc public var faceCharts: [Int] {
        get { storage.faceCharts }
        set { storage.faceCharts = newValue }
    }
}

@objc(TSWUnwrapUVsWarnings)
@MainActor
public class TSWUnwrapUVsWarnings: NSObject {
    var storage: ThreeHelpers.UnwrapUVsWarnings
    init(storage: ThreeHelpers.UnwrapUVsWarnings) {
        self.storage = storage
        super.init()
    }
    @objc public var excludedFaces: Int {
        get { storage.excludedFaces }
        set { storage.excludedFaces = newValue }
    }
    @objc public var tinyFaces: Int {
        get { storage.tinyFaces }
        set { storage.tinyFaces = newValue }
    }
    @objc public var singleTriangleCharts: Int {
        get { storage.singleTriangleCharts }
        set { storage.singleTriangleCharts = newValue }
    }
}

@objc(TSWVXGIConeSample)
@MainActor
public class TSWVXGIConeSample: NSObject {
    var storage: ThreeHelpers.VXGIConeSample
    init(storage: ThreeHelpers.VXGIConeSample) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGIConeSample()
        super.init()
    }
    @objc public var color: TSWVector3 {
        get { TSWVector3(value: storage.color) }
        set { storage.color = newValue.value }
    }
    @objc public var alpha: CGFloat {
        get { storage.alpha }
        set { storage.alpha = newValue }
    }
    @objc public var ao: CGFloat {
        get { storage.ao }
        set { storage.ao = newValue }
    }
    @objc(initWithColor:alpha:ao:) public init(color: TSWVector3, alpha: CGFloat, ao: CGFloat) {
        storage = ThreeHelpers.VXGIConeSample(color: color.value, alpha: alpha, ao: ao)
        super.init()
    }
}

@objc(TSWVXGIConeTracer)
@MainActor
public class TSWVXGIConeTracer: NSObject {
    var storage: ThreeHelpers.VXGIConeTracer
    init(storage: ThreeHelpers.VXGIConeTracer) {
        self.storage = storage
        super.init()
    }
    @objc public var volume: TSWVXGIVolume { TSWVXGIVolume(storage: storage.volume) }
    @objc public var maxSteps: Int { storage.maxSteps }
    @objc(callAsFunction:direction:tanHalfAngle:maxDistance:aoDistance:) public func callAsFunction(
        _ origin: TSWVector3,
        _ direction: TSWVector3,
        _ tanHalfAngle: CGFloat,
        _ maxDistance: CGFloat,
        _ aoDistance: NSNumber?,
    ) -> TSWVXGIConeSample {
        TSWVXGIConeSample(
            storage: storage.callAsFunction(
                origin.value,
                direction.value,
                tanHalfAngle,
                maxDistance,
                (aoDistance).map { CGFloat($0.doubleValue) },
            )
        )
    }
    @objc(callAsFunctionOrigin:direction:tanHalfAngle:maxDistance:aoDistance:) public func callAsFunction2(
        origin: TSWVector3,
        direction: TSWVector3,
        tanHalfAngle: CGFloat,
        maxDistance: CGFloat,
        aoDistance: NSNumber?,
    ) -> TSWVXGIConeSample {
        TSWVXGIConeSample(
            storage: storage.callAsFunction(
                origin: origin.value,
                direction: direction.value,
                tanHalfAngle: tanHalfAngle,
                maxDistance: maxDistance,
                aoDistance: (aoDistance).map { CGFloat($0.doubleValue) },
            )
        )
    }
}

@objc(TSWVXGIConeTracerOptions)
@MainActor
public class TSWVXGIConeTracerOptions: NSObject {
    var storage: ThreeHelpers.VXGIConeTracerOptions
    init(storage: ThreeHelpers.VXGIConeTracerOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGIConeTracerOptions()
        super.init()
    }
    @objc public var radianceNode: TSWVXGITexture3D? {
        get { (storage.radianceNode).map { TSWVXGITexture3D(storage: $0) } }
        set { storage.radianceNode = (newValue).map { $0.storage } }
    }
    @objc public var directionalNode: TSWVXGITexture3D? {
        get { (storage.directionalNode).map { TSWVXGITexture3D(storage: $0) } }
        set { storage.directionalNode = (newValue).map { $0.storage } }
    }
    @objc public var maxSteps: Int {
        get { storage.maxSteps }
        set { storage.maxSteps = newValue }
    }
    @objc(initWithRadianceNode:directionalNode:maxSteps:) public init(
        radianceNode: TSWVXGITexture3D?,
        directionalNode: TSWVXGITexture3D?,
        maxSteps: Int,
    ) {
        storage = ThreeHelpers.VXGIConeTracerOptions(
            radianceNode: (radianceNode).map { $0.storage },
            directionalNode: (directionalNode).map { $0.storage },
            maxSteps: maxSteps,
        )
        super.init()
    }
}

@objc(TSWVXGIGatherResult)
@MainActor
public class TSWVXGIGatherResult: NSObject {
    var storage: ThreeHelpers.VXGIGatherResult
    init(storage: ThreeHelpers.VXGIGatherResult) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGIGatherResult()
        super.init()
    }
    @objc public var color: TSWVector3 {
        get { TSWVector3(value: storage.color) }
        set { storage.color = newValue.value }
    }
    @objc public var ao: CGFloat {
        get { storage.ao }
        set { storage.ao = newValue }
    }
    @objc(initWithColor:ao:) public init(color: TSWVector3, ao: CGFloat) {
        storage = ThreeHelpers.VXGIGatherResult(color: color.value, ao: ao)
        super.init()
    }
}

@objc(TSWVXGIIrradianceOptions)
@MainActor
public class TSWVXGIIrradianceOptions: NSObject {
    var storage: ThreeHelpers.VXGIIrradianceOptions
    init(storage: ThreeHelpers.VXGIIrradianceOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGIIrradianceOptions()
        super.init()
    }
    @objc public var coneCount: Int {
        get { storage.coneCount }
        set { storage.coneCount = newValue }
    }
    @objc(initWithConeCount:) public init(coneCount: Int) {
        storage = ThreeHelpers.VXGIIrradianceOptions(coneCount: coneCount)
        super.init()
    }
}

@objc(TSWVXGIIrradianceSampler)
@MainActor
public class TSWVXGIIrradianceSampler: NSObject {
    var storage: ThreeHelpers.VXGIIrradianceSampler
    init(storage: ThreeHelpers.VXGIIrradianceSampler) {
        self.storage = storage
        super.init()
    }
    @objc public var volume: TSWVXGIVolume { TSWVXGIVolume(storage: storage.volume) }
    @objc public var coneCount: Int { storage.coneCount }
    @objc(callAsFunction:normal:sample:) public func callAsFunction(
        _ position: TSWVector3,
        _ normal: TSWVector3,
        _ sample: CGFloat,
    ) -> TSWVector3 { TSWVector3(value: storage.callAsFunction(position.value, normal.value, sample)) }
    @objc(callAsFunctionPosition:normal:sample:) public func callAsFunction2(
        position: TSWVector3,
        normal: TSWVector3,
        sample: CGFloat,
    ) -> TSWVector3 {
        TSWVector3(value: storage.callAsFunction(position: position.value, normal: normal.value, sample: sample))
    }
    @objc(sampleIrradiance:normal:sample:screenCoordinate:) public func sampleIrradiance(
        _ position: TSWVector3,
        _ normal: TSWVector3,
        _ sample: CGFloat,
        screenCoordinate: TSWVector2?,
    ) -> TSWVector3 {
        TSWVector3(
            value: storage.sampleIrradiance(
                position.value,
                normal.value,
                sample,
                screenCoordinate: (screenCoordinate).map { $0.value },
            )
        )
    }
}

@objc(TSWVXGINode)
@MainActor
public class TSWVXGINode: NSObject {
    var storage: ThreeHelpers.VXGINode
    init(storage: ThreeHelpers.VXGINode) {
        self.storage = storage
        super.init()
    }
    @objc public static var type: String { ThreeHelpers.VXGINode.type }
    @objc public var isNode: Bool { storage.isNode }
    @objc public var scene: TSWScene {
        get { TSWScene(scene: storage.scene) }
        set { storage.scene = (newValue.object as! Scene) }
    }
    @objc public var camera: TSWCamera {
        get { TSWCamera(camera: storage.camera) }
        set { storage.camera = (newValue.object as! Camera) }
    }
    @objc public var volume: TSWVXGIVolume {
        get { TSWVXGIVolume(storage: storage.volume) }
        set { storage.volume = newValue.storage }
    }
    @objc public var coneCount: Int {
        get { storage.coneCount }
        set { storage.coneCount = newValue }
    }
    @objc public var coneAngle: CGFloat {
        get { storage.coneAngle }
        set { storage.coneAngle = newValue }
    }
    @objc public var giIntensity: CGFloat {
        get { storage.giIntensity }
        set { storage.giIntensity = newValue }
    }
    @objc public var aoIntensity: CGFloat {
        get { storage.aoIntensity }
        set { storage.aoIntensity = newValue }
    }
    @objc public var aoMinVisibility: CGFloat {
        get { storage.aoMinVisibility }
        set { storage.aoMinVisibility = newValue }
    }
    @objc public var aoDistance: CGFloat {
        get { storage.aoDistance }
        set { storage.aoDistance = newValue }
    }
    @objc public var normalOffset: CGFloat {
        get { storage.normalOffset }
        set { storage.normalOffset = newValue }
    }
    @objc public var debug: Int {
        get { storage.debug }
        set { storage.debug = newValue }
    }
    @objc public var debugLevel: CGFloat {
        get { storage.debugLevel }
        set { storage.debugLevel = newValue }
    }
    @objc public var useTemporalFiltering: Bool {
        get { storage.useTemporalFiltering }
        set { storage.useTemporalFiltering = newValue }
    }
    @objc public var outputSize: TSWVector2 { TSWVector2(value: storage.outputSize) }
    @objc public var frame: Int { storage.frame }
    @objc public var bounces: Int {
        get { storage.bounces }
        set { storage.bounces = newValue }
    }
    @objc public var directionalRadiance: Bool {
        get { storage.directionalRadiance }
        set { storage.directionalRadiance = newValue }
    }
    @objc public var needsUpdate: Bool {
        get { storage.needsUpdate }
        set { storage.needsUpdate = newValue }
    }
    @objc public var lightingNeedsUpdate: Bool {
        get { storage.lightingNeedsUpdate }
        set { storage.lightingNeedsUpdate = newValue }
    }
    @objc(getAONode) public func getAONode() -> TSWVXGIPassTextureNode {
        TSWVXGIPassTextureNode(storage: storage.getAONode())
    }
    @objc(getGINode) public func getGINode() -> TSWVXGIPassTextureNode {
        TSWVXGIPassTextureNode(storage: storage.getGINode())
    }
    @objc(setSize:height:) public func setSize(_ width: Int, _ height: Int) { storage.setSize(width, height) }
    @objc(setSizeWidth:height:) public func setSize2(width: Int, height: Int) {
        storage.setSize(width: width, height: height)
    }
    @objc(evaluate:normal:sample:screenCoordinate:) public func evaluate(
        _ position: TSWVector3,
        _ normal: TSWVector3,
        sample: CGFloat,
        screenCoordinate: TSWVector2?,
    ) -> TSWVXGISample {
        TSWVXGISample(
            storage: storage.evaluate(
                position.value,
                normal.value,
                sample: sample,
                screenCoordinate: (screenCoordinate).map { $0.value },
            )
        )
    }
    @objc(evaluatePosition:normal:sample:screenCoordinate:) public func evaluate2(
        position: TSWVector3,
        normal: TSWVector3,
        sample: CGFloat,
        screenCoordinate: TSWVector2?,
    ) -> TSWVXGISample {
        TSWVXGISample(
            storage: storage.evaluate(
                position: position.value,
                normal: normal.value,
                sample: sample,
                screenCoordinate: (screenCoordinate).map { $0.value },
            )
        )
    }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWVXGIPassTextureNode)
@MainActor
public class TSWVXGIPassTextureNode: NSObject {
    var storage: ThreeHelpers.VXGIPassTextureNode
    init(storage: ThreeHelpers.VXGIPassTextureNode) {
        self.storage = storage
        super.init()
    }
    @objc public var node: TSWVXGINode { TSWVXGINode(storage: storage.node) }
    @objc public var isAO: Bool { storage.isAO }
    @objc public var texture: TSWTexture? {
        get { (storage.texture).map { TSWTexture(texture: $0) } }
        set { storage.texture = (newValue).map { $0.texture } }
    }
    @objc(initWithNode:isAO:) public init(node: TSWVXGINode, isAO: Bool) {
        storage = ThreeHelpers.VXGIPassTextureNode(node: node.storage, isAO: isAO)
        super.init()
    }
    @objc(evaluate:normal:sample:screenCoordinate:) public func evaluate(
        _ position: TSWVector3,
        _ normal: TSWVector3,
        sample: CGFloat,
        screenCoordinate: TSWVector2?,
    ) -> CGFloat {
        storage.evaluate(
            position.value,
            normal.value,
            sample: sample,
            screenCoordinate: (screenCoordinate).map { $0.value },
        )
    }
    @objc(evaluateSample:normal:sample:screenCoordinate:) public func evaluateSample(
        _ position: TSWVector3,
        _ normal: TSWVector3,
        sample: CGFloat,
        screenCoordinate: TSWVector2?,
    ) -> TSWVXGISample {
        TSWVXGISample(
            storage: storage.evaluateSample(
                position.value,
                normal.value,
                sample: sample,
                screenCoordinate: (screenCoordinate).map { $0.value },
            )
        )
    }
}

@objc(TSWVXGISample)
@MainActor
public class TSWVXGISample: NSObject {
    var storage: ThreeHelpers.VXGISample
    init(storage: ThreeHelpers.VXGISample) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGISample()
        super.init()
    }
    @objc public var color: TSWVector3 {
        get { TSWVector3(value: storage.color) }
        set { storage.color = newValue.value }
    }
    @objc public var ao: CGFloat {
        get { storage.ao }
        set { storage.ao = newValue }
    }
    @objc public var gi: TSWVector3 {
        get { TSWVector3(value: storage.gi) }
        set { storage.gi = newValue.value }
    }
    @objc(initWithColor:ao:) public init(color: TSWVector3, ao: CGFloat) {
        storage = ThreeHelpers.VXGISample(color: color.value, ao: ao)
        super.init()
    }
}

@objc(TSWVXGISceneCollectionOptions)
@MainActor
public class TSWVXGISceneCollectionOptions: NSObject {
    var storage: ThreeHelpers.VXGISceneCollectionOptions
    init(storage: ThreeHelpers.VXGISceneCollectionOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGISceneCollectionOptions()
        super.init()
    }
    @objc public var bounds: TSWBox3 {
        get { TSWBox3(value: storage.bounds) }
        set { storage.bounds = newValue.value }
    }
    @objc public var layers: TSWLayers {
        get { TSWLayers(value: storage.layers) }
        set { storage.layers = newValue.value }
    }
    @objc public var exclude: [TSWObject3D] {
        get { (storage.exclude).map { TSWObject3D(object: $0) } }
        set { storage.exclude = (newValue).map { $0.object } }
    }
    @objc public var subVoxelSize: CGFloat {
        get { storage.subVoxelSize }
        set { storage.subVoxelSize = newValue }
    }
    @objc public var maxEdge: CGFloat {
        get { storage.maxEdge }
        set { storage.maxEdge = newValue }
    }
    @objc public var minOpacity: CGFloat {
        get { storage.minOpacity }
        set { storage.minOpacity = newValue }
    }
    @objc(initWithBounds:layers:exclude:subVoxelSize:maxEdge:minOpacity:) public init(
        bounds: TSWBox3,
        layers: TSWLayers,
        exclude: [TSWObject3D],
        subVoxelSize: CGFloat,
        maxEdge: CGFloat,
        minOpacity: CGFloat,
    ) {
        storage = ThreeHelpers.VXGISceneCollectionOptions(
            bounds: bounds.value,
            layers: layers.value,
            exclude: (exclude).map { $0.object },
            subVoxelSize: subVoxelSize,
            maxEdge: maxEdge,
            minOpacity: minOpacity,
        )
        super.init()
    }
}

@objc(TSWVXGISolidVoxelOptions)
@MainActor
public class TSWVXGISolidVoxelOptions: NSObject {
    var storage: ThreeHelpers.VXGISolidVoxelOptions
    init(storage: ThreeHelpers.VXGISolidVoxelOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGISolidVoxelOptions()
        super.init()
    }
    @objc public var boundsMin: TSWVector3 {
        get { TSWVector3(value: storage.boundsMin) }
        set { storage.boundsMin = newValue.value }
    }
    @objc public var voxelSize: CGFloat {
        get { storage.voxelSize }
        set { storage.voxelSize = newValue }
    }
    @objc public var gridSize: TSWVector3 {
        get { TSWVector3(value: storage.gridSize) }
        set { storage.gridSize = newValue.value }
    }
    @objc public var layers: TSWLayers {
        get { TSWLayers(value: storage.layers) }
        set { storage.layers = newValue.value }
    }
    @objc public var exclude: [TSWObject3D] {
        get { (storage.exclude).map { TSWObject3D(object: $0) } }
        set { storage.exclude = (newValue).map { $0.object } }
    }
    @objc(initWithBoundsMin:voxelSize:gridSize:layers:exclude:) public init(
        boundsMin: TSWVector3,
        voxelSize: CGFloat,
        gridSize: TSWVector3,
        layers: TSWLayers,
        exclude: [TSWObject3D],
    ) {
        storage = ThreeHelpers.VXGISolidVoxelOptions(
            boundsMin: boundsMin.value,
            voxelSize: voxelSize,
            gridSize: gridSize.value,
            layers: layers.value,
            exclude: (exclude).map { $0.object },
        )
        super.init()
    }
}

@objc(TSWVXGITexture3D)
@MainActor
public class TSWVXGITexture3D: NSObject {
    var storage: ThreeHelpers.VXGITexture3D
    init(storage: ThreeHelpers.VXGITexture3D) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGITexture3D()
        super.init()
    }
    @objc public var name: String {
        get { storage.name }
        set { storage.name = newValue }
    }
    @objc public var width: Int { storage.width }
    @objc public var height: Int { storage.height }
    @objc public var depth: Int { storage.depth }
    @objc public var levelCount: Int { storage.levelCount }
    @objc(load:y:z:level:) public func load(_ x: Int, _ y: Int, _ z: Int, level: Int) -> TSWVector4 {
        TSWVector4(value: storage.load(x, y, z, level: level))
    }
    @objc(sample:level:) public func sample(_ uvw: TSWVector3, level: CGFloat) -> TSWVector4 {
        TSWVector4(value: storage.sample(uvw.value, level: level))
    }
    @objc(sample:) public func sample(_ uvw: TSWVector3) -> TSWVector4 { TSWVector4(value: storage.sample(uvw.value)) }
}

@objc(TSWVXGITriangleCollection)
@MainActor
public class TSWVXGITriangleCollection: NSObject {
    var storage: ThreeHelpers.VXGITriangleCollection
    init(storage: ThreeHelpers.VXGITriangleCollection) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGITriangleCollection()
        super.init()
    }
    @objc public var data: [CGFloat] {
        get { storage.data }
        set { storage.data = newValue }
    }
    @objc public var count: Int {
        get { storage.count }
        set { storage.count = newValue }
    }
    @objc(initWithData:count:) public init(data: [CGFloat], count: NSNumber?) {
        storage = ThreeHelpers.VXGITriangleCollection(data: data, count: (count).map { $0.intValue })
        super.init()
    }
}

@objc(TSWVXGIVolume)
@MainActor
public class TSWVXGIVolume: NSObject {
    var storage: ThreeHelpers.VXGIVolume
    init(storage: ThreeHelpers.VXGIVolume) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.VXGIVolume()
        super.init()
    }
    @objc public var resolution: Int {
        get { storage.resolution }
        set { storage.resolution = newValue }
    }
    @objc public var bounds: TSWBox3 {
        get { TSWBox3(value: storage.bounds) }
        set { storage.bounds = newValue.value }
    }
    @objc public var worldBounds: TSWBox3 { TSWBox3(value: storage.worldBounds) }
    @objc public var layers: TSWLayers {
        get { TSWLayers(value: storage.layers) }
        set { storage.layers = newValue.value }
    }
    @objc public var bounces: Int {
        get { storage.bounces }
        set { storage.bounces = newValue }
    }
    @objc public var minOpacity: CGFloat {
        get { storage.minOpacity }
        set { storage.minOpacity = newValue }
    }
    @objc public var directionalRadiance: Bool {
        get { storage.directionalRadiance }
        set { storage.directionalRadiance = newValue }
    }
    @objc public var maxLights: Int {
        get { storage.maxLights }
        set { storage.maxLights = newValue }
    }
    @objc public var needsUpdate: Bool {
        get { storage.needsUpdate }
        set { storage.needsUpdate = newValue }
    }
    @objc public var lightingNeedsUpdate: Bool {
        get { storage.lightingNeedsUpdate }
        set { storage.lightingNeedsUpdate = newValue }
    }
    @objc public var maxDistance: CGFloat {
        get { storage.maxDistance }
        set { storage.maxDistance = newValue }
    }
    @objc public var stepScale: CGFloat {
        get { storage.stepScale }
        set { storage.stepScale = newValue }
    }
    @objc public var shadowConeAngle: CGFloat {
        get { storage.shadowConeAngle }
        set { storage.shadowConeAngle = newValue }
    }
    @objc public var bounceConeAngle: CGFloat {
        get { storage.bounceConeAngle }
        set { storage.bounceConeAngle = newValue }
    }
    @objc public var boundsMinNode: TSWVector3 {
        get { TSWVector3(value: storage.boundsMinNode) }
        set { storage.boundsMinNode = newValue.value }
    }
    @objc public var volumeSizeNode: TSWVector3 {
        get { TSWVector3(value: storage.volumeSizeNode) }
        set { storage.volumeSizeNode = newValue.value }
    }
    @objc public var voxelSizeNode: CGFloat {
        get { storage.voxelSizeNode }
        set { storage.voxelSizeNode = newValue }
    }
    @objc public var maxLevelNode: CGFloat {
        get { storage.maxLevelNode }
        set { storage.maxLevelNode = newValue }
    }
    @objc public var opacityNode: TSWVXGITexture3D { TSWVXGITexture3D(storage: storage.opacityNode) }
    @objc public var radianceNode: TSWVXGITexture3D { TSWVXGITexture3D(storage: storage.radianceNode) }
    @objc public var directionalNode: TSWVXGITexture3D { TSWVXGITexture3D(storage: storage.directionalNode) }
    @objc public var directionalWidthNode: CGFloat {
        get { storage.directionalWidthNode }
        set { storage.directionalWidthNode = newValue }
    }
    @objc public var traceDistanceNode: CGFloat { storage.traceDistanceNode }
    @objc public var gridSize: TSWVector3 { TSWVector3(value: storage.gridSize) }
    @objc public var levels: Int { storage.levels }
    @objc public var voxelCount: Int { storage.voxelCount }
    @objc public var isAllocated: Bool { storage.isAllocated }
    @objc public var triangleCount: Int { storage.triangleCount }
    @objc public var triangleData: [CGFloat] { storage.triangleData }
    @objc public var occupancy: [UInt32] { storage.occupancy }
    @objc public var triangleIds: [UInt32] { storage.triangleIds }
    @objc public var solidVoxels: [UInt8] { storage.solidVoxels }
    @objc(initWithResolution:) public init(resolution: Int) {
        storage = ThreeHelpers.VXGIVolume(resolution: resolution)
        super.init()
    }
    @objc(initWithResolution2:) public init(_ resolution: Int) {
        storage = ThreeHelpers.VXGIVolume(resolution)
        super.init()
    }
    @objc(update:) public func update(_ scene: TSWScene) { storage.update((scene.object as! Scene)) }
    @objc(updateScene:) public func update2(scene: TSWScene) { storage.update(scene: (scene.object as! Scene)) }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWValue)
@MainActor
public class TSWValue: NSObject {
    var storage: ThreeHelpers.Value
    init(storage: ThreeHelpers.Value) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Value()
        super.init()
    }
    @objc public var domElement: TSWInspectorElement { TSWInspectorElement(storage: storage.domElement) }
    @objc public var isVisible: Bool {
        get { storage.isVisible }
        set { storage.isVisible = newValue }
    }
    @objc(setValue:) @discardableResult public func setValue(_ val: Any?) -> TSWValue {
        storage.setValue(val)
        return self
    }
    @objc(getValue) public func getValue() -> Any? { storage.getValue() }
    @objc(dispatchChange) public func dispatchChange() { storage.dispatchChange() }
    @objc(onChange:) @discardableResult public func onChange(_ callback: @escaping (Any?) -> Void) -> TSWValue {
        storage.onChange((({ (callback: @escaping (Any?) -> Void) in { (a0: Any?) in callback(a0) } }))(callback))
        return self
    }
    @objc(debounce:) @discardableResult public func debounce(_ time: Double) -> TSWValue {
        storage.debounce(time)
        return self
    }
    @objc(show) @discardableResult public func show() -> TSWValue {
        storage.show()
        return self
    }
    @objc(hide) @discardableResult public func hide() -> TSWValue {
        storage.hide()
        return self
    }
}
