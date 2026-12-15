import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWMeshletCullingCapacity)
@MainActor
public class TSWMeshletCullingCapacity: NSObject {
    var storage: ThreeHelpers.MeshletCullingCapacity
    init(storage: ThreeHelpers.MeshletCullingCapacity) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.MeshletCullingCapacity()
        super.init()
    }
    @objc public var batches: Int {
        get { storage.batches }
        set { storage.batches = newValue }
    }
    @objc public var objects: Int {
        get { storage.objects }
        set { storage.objects = newValue }
    }
    @objc public var queue: Int {
        get { storage.queue }
        set { storage.queue = newValue }
    }
    @objc public var clusters: Int {
        get { storage.clusters }
        set { storage.clusters = newValue }
    }
    @objc public var visibility: Int {
        get { storage.visibility }
        set { storage.visibility = newValue }
    }
    @objc public var chunks: Int {
        get { storage.chunks }
        set { storage.chunks = newValue }
    }
    @objc(initWithBatches:objects:queue:clusters:visibility:chunks:) public init(
        batches: Int,
        objects: Int,
        queue: Int,
        clusters: Int,
        visibility: Int,
        chunks: Int,
    ) {
        storage = ThreeHelpers.MeshletCullingCapacity(
            batches: batches,
            objects: objects,
            queue: queue,
            clusters: clusters,
            visibility: visibility,
            chunks: chunks,
        )
        super.init()
    }
}

@objc(TSWMeshletDrawMaterial)
@MainActor
public class TSWMeshletDrawMaterial: NSObject {
    var storage: ThreeHelpers.MeshletDrawMaterial
    init(storage: ThreeHelpers.MeshletDrawMaterial) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.MeshletDrawMaterial()
        super.init()
    }
    @objc public var source: TSWMaterial? {
        get { (storage.source).map { TSWMaterial(material: $0) } }
        set { storage.source = (newValue).map { $0.material } }
    }
    @objc(syncFromSource) public func syncFromSource() { storage.syncFromSource() }
}

@objc(TSWMeshletDrawingPipeline)
@MainActor
public class TSWMeshletDrawingPipeline: NSObject {
    var storage: ThreeHelpers.MeshletDrawingPipeline
    init(storage: ThreeHelpers.MeshletDrawingPipeline) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.MeshletDrawingPipeline()
        super.init()
    }
    @objc public static var MAX_INSTANCES: Int { ThreeHelpers.MeshletDrawingPipeline.MAX_INSTANCES }
    @objc public static var DEFAULT_MAX_BINDING_SIZE: Int {
        ThreeHelpers.MeshletDrawingPipeline.DEFAULT_MAX_BINDING_SIZE
    }
    @objc public static var BATCH_GROWTH: CGFloat { ThreeHelpers.MeshletDrawingPipeline.BATCH_GROWTH }
    @objc public static var QUEUE_ITEMS_PER_OBJECT: Int { ThreeHelpers.MeshletDrawingPipeline.QUEUE_ITEMS_PER_OBJECT }
    @objc public static var QUEUE_MIN_OBJECTS: Int { ThreeHelpers.MeshletDrawingPipeline.QUEUE_MIN_OBJECTS }
    @objc public static var MAX_WORK_ITEMS: Int { ThreeHelpers.MeshletDrawingPipeline.MAX_WORK_ITEMS }
    @objc public var isMeshletDrawingPipeline: Bool { storage.isMeshletDrawingPipeline }
    @objc public var lodThreshold: CGFloat {
        get { storage.lodThreshold }
        set { storage.lodThreshold = newValue }
    }
    @objc public var shadowLodThreshold: CGFloat {
        get { storage.shadowLodThreshold }
        set { storage.shadowLodThreshold = newValue }
    }
    @objc public var minScreenRadius: CGFloat {
        get { storage.minScreenRadius }
        set { storage.minScreenRadius = newValue }
    }
    @objc public var coarseScreenRadius: CGFloat {
        get { storage.coarseScreenRadius }
        set { storage.coarseScreenRadius = newValue }
    }
    @objc public var debug: Bool {
        get { storage.debug }
        set { storage.debug = newValue }
    }
    @objc public var occlusionCulling: Bool {
        get { storage.occlusionCulling }
        set { storage.occlusionCulling = newValue }
    }
    @objc public var depthPrepass: Bool {
        get { storage.depthPrepass }
        set { storage.depthPrepass = newValue }
    }
    @objc public var info: TSWMeshletPipelineInfo {
        get { TSWMeshletPipelineInfo(storage: storage.info) }
        set { storage.info = newValue.storage }
    }
    @objc public var maxInstances: Int { storage.maxInstances }
    @objc(
        initWithLodThreshold:
        shadowLodThreshold:
        minScreenRadius:
        coarseScreenRadius:
        debug:
        occlusionCulling:
        depthPrepass:
    ) public init(
        lodThreshold: CGFloat,
        shadowLodThreshold: CGFloat,
        minScreenRadius: CGFloat,
        coarseScreenRadius: CGFloat,
        debug: Bool,
        occlusionCulling: Bool,
        depthPrepass: Bool,
    ) {
        storage = ThreeHelpers.MeshletDrawingPipeline(
            lodThreshold: lodThreshold,
            shadowLodThreshold: shadowLodThreshold,
            minScreenRadius: minScreenRadius,
            coarseScreenRadius: coarseScreenRadius,
            debug: debug,
            occlusionCulling: occlusionCulling,
            depthPrepass: depthPrepass,
        )
        super.init()
    }
    @objc(dispose) public func dispose() { storage.dispose() }
    @objc(getQueueCapacityObjects:maxChunks:budget:) public static func getQueueCapacity(
        objects: Int,
        maxChunks: Int,
        budget: Int,
    ) -> Int {
        ThreeHelpers.MeshletDrawingPipeline.getQueueCapacity(objects: objects, maxChunks: maxChunks, budget: budget)
    }
    @objc(isSupportedObject:geometry:group:allowEmpty:) public static func isSupportedObject(
        _ object: TSWObject3D,
        geometry: TSWGeometry?,
        group: TSWGeometryGroup?,
        allowEmpty: Bool,
    ) -> Bool {
        ThreeHelpers.MeshletDrawingPipeline.isSupportedObject(
            object.object,
            geometry: (geometry).map { $0.geometry },
            group: (group).map { $0.value },
            allowEmpty: allowEmpty,
        )
    }
}

@objc(TSWMeshletGeometryError)
@MainActor
public class TSWMeshletGeometryError: NSObject {
    var storage: ThreeHelpers.MeshletGeometryError
    init(storage: ThreeHelpers.MeshletGeometryError) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .missingPosition
        super.init()
    }
    @objc public static var missingPosition: TSWMeshletGeometryError {
        TSWMeshletGeometryError(storage: .missingPosition)
    }
    @objc public static var invalidGroup: TSWMeshletGeometryError { TSWMeshletGeometryError(storage: .invalidGroup) }
    @objc public static var invalidIndex: TSWMeshletGeometryError { TSWMeshletGeometryError(storage: .invalidIndex) }
    @objc public var localizedDescription: String { storage.localizedDescription }
    @objc public var failureReason: String? { storage.failureReason }
    @objc public var recoverySuggestion: String? { storage.recoverySuggestion }
    @objc public var helpAnchor: String? { storage.helpAnchor }
    @objc public var errorDescription: String? { storage.errorDescription }
}

@objc(TSWMeshletHZBComputeNode)
@MainActor
public class TSWMeshletHZBComputeNode: NSObject {
    var storage: ThreeHelpers.MeshletHZBComputeNode
    init(storage: ThreeHelpers.MeshletHZBComputeNode) {
        self.storage = storage
        super.init()
    }
    @objc public var name: String { storage.name }
    @objc public var levelIndex: Int { storage.levelIndex }
    @objc public var offset: Int { storage.offset }
    @objc public var width: Int { storage.width }
    @objc public var height: Int { storage.height }
    @objc public var count: Int { storage.count }
    @objc(initWithName:levelIndex:offset:width:height:) public init(
        name: String,
        levelIndex: Int,
        offset: Int,
        width: Int,
        height: Int,
    ) {
        storage = ThreeHelpers.MeshletHZBComputeNode(
            name: name,
            levelIndex: levelIndex,
            offset: offset,
            width: width,
            height: height,
        )
        super.init()
    }
}

@objc(TSWMeshletHZBLevel)
@MainActor
public class TSWMeshletHZBLevel: NSObject {
    var storage: ThreeHelpers.MeshletHZBLevel
    init(storage: ThreeHelpers.MeshletHZBLevel) {
        self.storage = storage
        super.init()
    }
    @objc public var offset: Int {
        get { storage.offset }
        set { storage.offset = newValue }
    }
    @objc public var width: Int {
        get { storage.width }
        set { storage.width = newValue }
    }
    @objc public var height: Int {
        get { storage.height }
        set { storage.height = newValue }
    }
    @objc(initWithOffset:width:height:) public init(offset: Int, width: Int, height: Int) {
        storage = ThreeHelpers.MeshletHZBLevel(offset: offset, width: width, height: height)
        super.init()
    }
}

@objc(TSWMeshletLevel)
@MainActor
public class TSWMeshletLevel: NSObject {
    var storage: ThreeHelpers.MeshletLevel
    init(storage: ThreeHelpers.MeshletLevel) {
        self.storage = storage
        super.init()
    }
    @objc public var triangles: [TSWMeshletTriangle] {
        get { (storage.triangles).map { TSWMeshletTriangle(storage: $0) } }
        set { storage.triangles = (newValue).map { $0.storage } }
    }
    @objc public var clusters: [TSWMeshletCluster] {
        get { (storage.clusters).map { TSWMeshletCluster(storage: $0) } }
        set { storage.clusters = (newValue).map { $0.storage } }
    }
    @objc public var error: CGFloat {
        get { storage.error }
        set { storage.error = newValue }
    }
    @objc public var targetRatio: CGFloat {
        get { storage.targetRatio }
        set { storage.targetRatio = newValue }
    }
    @objc(initWithTriangles:clusters:error:targetRatio:) public init(
        triangles: [TSWMeshletTriangle],
        clusters: [TSWMeshletCluster],
        error: CGFloat,
        targetRatio: CGFloat,
    ) {
        storage = ThreeHelpers.MeshletLevel(
            triangles: (triangles).map { $0.storage },
            clusters: (clusters).map { $0.storage },
            error: error,
            targetRatio: targetRatio,
        )
        super.init()
    }
}

@objc(TSWMeshletOcclusion)
@MainActor
public class TSWMeshletOcclusion: NSObject {
    var storage: ThreeHelpers.MeshletOcclusion
    init(storage: ThreeHelpers.MeshletOcclusion) {
        self.storage = storage
        super.init()
    }
    @objc public static var maxLevels: Int { ThreeHelpers.MeshletOcclusion.maxLevels }
    @objc public var width: Int { storage.width }
    @objc public var height: Int { storage.height }
    @objc public var target: TSWRenderTarget { TSWRenderTarget(value: storage.target) }
    @objc public var scene: TSWScene { TSWScene(scene: storage.scene) }
    @objc public var depthTexture: TSWRenderTargetTexture { TSWRenderTargetTexture(value: storage.depthTexture) }
    @objc public var levels: [TSWMeshletHZBLevel] { (storage.levels).map { TSWMeshletHZBLevel(storage: $0) } }
    @objc public var hzbLevels: [TSWVector4] { (storage.hzbLevels).map { TSWVector4(value: $0) } }
    @objc public var hzbLevelCount: Int { storage.hzbLevelCount }
    @objc public var hzbSize: TSWVector2 { TSWVector2(value: storage.hzbSize) }
    @objc public var hzb: [CGFloat] { storage.hzb }
    @objc public var computeNodes: [TSWMeshletHZBComputeNode] {
        (storage.computeNodes).map { TSWMeshletHZBComputeNode(storage: $0) }
    }
    @objc public var isDisposed: Bool { storage.isDisposed }
    @objc(updateFromDepth:) public func update(fromDepth depth: [CGFloat]) { storage.update(fromDepth: depth) }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWMeshletPipelineError)
@MainActor
public class TSWMeshletPipelineError: NSObject {
    var storage: ThreeHelpers.MeshletPipelineError?
    private let fallbackMessage: String
    init(storage: ThreeHelpers.MeshletPipelineError) {
        self.storage = storage
        fallbackMessage = ""
        super.init()
    }
    public override init() {
        storage = nil
        fallbackMessage = "THREE: error"
        super.init()
    }
    @objc public static var missingPosition: TSWMeshletPipelineError {
        TSWMeshletPipelineError(storage: .missingPosition)
    }
    @objc public static var missingNormal: TSWMeshletPipelineError { TSWMeshletPipelineError(storage: .missingNormal) }
    @objc public static var invalidGroup: TSWMeshletPipelineError { TSWMeshletPipelineError(storage: .invalidGroup) }
    @objc(initWithInvalidIndex:) public convenience init(invalidIndex: Int) {
        self.init(storage: .invalidIndex(invalidIndex))
    }
    @objc(initWithInvalidConfiguration:) public convenience init(invalidConfiguration: String) {
        self.init(storage: .invalidConfiguration(invalidConfiguration))
    }
    @objc(initWithTooManyInstances:) public convenience init(tooManyInstances: Int) {
        self.init(storage: .tooManyInstances(tooManyInstances))
    }
    @objc public var localizedDescription: String { storage?.localizedDescription ?? fallbackMessage }
    @objc public var errorDescription: String? { storage?.localizedDescription ?? fallbackMessage }
    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: localizedDescription])
    }
}

@objc(TSWMeshletPipelineInfo)
@MainActor
public class TSWMeshletPipelineInfo: NSObject {
    var storage: ThreeHelpers.MeshletPipelineInfo
    init(storage: ThreeHelpers.MeshletPipelineInfo) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.MeshletPipelineInfo()
        super.init()
    }
    @objc public var clusters: Int {
        get { storage.clusters }
        set { storage.clusters = newValue }
    }
    @objc public var triangles: Int {
        get { storage.triangles }
        set { storage.triangles = newValue }
    }
    @objc(initWithClusters:triangles:) public init(clusters: Int, triangles: Int) {
        storage = ThreeHelpers.MeshletPipelineInfo(clusters: clusters, triangles: triangles)
        super.init()
    }
}

@objc(TSWMeshletRenderResult)
@MainActor
public class TSWMeshletRenderResult: NSObject {
    var storage: ThreeHelpers.MeshletRenderResult
    init(storage: ThreeHelpers.MeshletRenderResult) {
        self.storage = storage
        super.init()
    }
    @objc public var width: Int { storage.width }
    @objc public var height: Int { storage.height }
    @objc public var pixels: [UInt8] { storage.pixels }
    @objc public var depth: [CGFloat] { storage.depth }
    @objc public var clusterCount: Int { storage.clusterCount }
    @objc public var triangleCount: Int { storage.triangleCount }
    @objc public var softwareTriangleCount: Int { storage.softwareTriangleCount }
    @objc public var hardwareTriangleCount: Int { storage.hardwareTriangleCount }
    @objc public var drawCallCount: Int { storage.drawCallCount }
    @objc public var color: [UInt8] { storage.color }
    @objc(
        initWithWidth:
        height:
        pixels:
        depth:
        clusterCount:
        triangleCount:
        softwareTriangleCount:
        hardwareTriangleCount:
        drawCallCount:
    ) public init(
        width: Int,
        height: Int,
        pixels: [UInt8],
        depth: [CGFloat],
        clusterCount: Int,
        triangleCount: Int,
        softwareTriangleCount: Int,
        hardwareTriangleCount: Int,
        drawCallCount: Int,
    ) {
        storage = ThreeHelpers.MeshletRenderResult(
            width: width,
            height: height,
            pixels: pixels,
            depth: depth,
            clusterCount: clusterCount,
            triangleCount: triangleCount,
            softwareTriangleCount: softwareTriangleCount,
            hardwareTriangleCount: hardwareTriangleCount,
            drawCallCount: drawCallCount,
        )
        super.init()
    }
    @objc(colorAtX:y:) public func colorAt(x: Int, y: Int) -> TSWColor? {
        (storage.colorAt(x: x, y: y)).map { TSWColor(value: $0) }
    }
    @objc(depthAtX:y:) public func depthAt(x: Int, y: Int) -> NSNumber? {
        (storage.depthAt(x: x, y: y)).map { NSNumber(value: $0) }
    }
}

@objc(TSWMeshletTriangle)
@MainActor
public class TSWMeshletTriangle: NSObject {
    var storage: ThreeHelpers.MeshletTriangle
    init(storage: ThreeHelpers.MeshletTriangle) {
        self.storage = storage
        super.init()
    }
    @objc public var a: UInt32 {
        get { storage.a }
        set { storage.a = newValue }
    }
    @objc public var b: UInt32 {
        get { storage.b }
        set { storage.b = newValue }
    }
    @objc public var c: UInt32 {
        get { storage.c }
        set { storage.c = newValue }
    }
    @objc(initWithA:b:c:) public init(_ a: UInt32, _ b: UInt32, _ c: UInt32) {
        storage = ThreeHelpers.MeshletTriangle(a, b, c)
        super.init()
    }
}

@objc(TSWModule)
@MainActor
public class TSWModule: NSObject {
    var storage: ThreeHelpers.Module
    init(storage: ThreeHelpers.Module) {
        self.storage = storage
        super.init()
    }
    @objc public var id: String { storage.id }
    @objc public var name: String { storage.name }
    @objc public var enabled: Bool {
        get { storage.enabled }
        set { storage.enabled = newValue }
    }
    @objc public var onChange: ((TSWModule) -> Void)? {
        get {
            (storage.onChange).map {
                (({ (callback: @escaping (ThreeHelpers.Module) -> Void) in { (a0: TSWModule) in callback(a0.storage) } }))(
                    $0
                )
            }
        }
        set {
            storage.onChange = (newValue).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            }
        }
    }
    @objc public var onRemove: ((String) -> Void)? {
        get {
            (storage.onRemove).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            }
        }
        set {
            storage.onRemove = (newValue).map {
                (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))($0)
            }
        }
    }
    @objc public var dragAndDrop: Bool {
        get { storage.dragAndDrop }
        set { storage.dragAndDrop = newValue }
    }
    @objc public var rawParams: [String: Any] {
        get { storage.rawParams }
        set { storage.rawParams = newValue }
    }
    @objc(initWithId:name:params:) public init(id: String, name: String, params: [String: Any]) {
        storage = ThreeHelpers.Module(id: id, name: name, params: params)
        super.init()
    }
    @objc(apply:) public func apply(_ buffer: [CGFloat]) -> [CGFloat] { storage.apply(buffer) }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(onParamChange) public func onParamChange() { storage.onParamChange() }
    @objc(reset) public func reset() { storage.reset() }
    @objc(updateUI) public func updateUI() { storage.updateUI() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWNRRDLoaderError)
@MainActor
public class TSWNRRDLoaderError: NSObject {
    var storage: ThreeHelpers.NRRDLoaderError?
    private let fallbackMessage: String
    init(storage: ThreeHelpers.NRRDLoaderError) {
        self.storage = storage
        fallbackMessage = ""
        super.init()
    }
    public override init() {
        storage = nil
        fallbackMessage = "THREE: error"
        super.init()
    }
    @objc public static var invalidHeader: TSWNRRDLoaderError { TSWNRRDLoaderError(storage: .invalidHeader) }
    @objc public static var invalidDimensions: TSWNRRDLoaderError { TSWNRRDLoaderError(storage: .invalidDimensions) }
    @objc public static var invalidData: TSWNRRDLoaderError { TSWNRRDLoaderError(storage: .invalidData) }
    @objc(initWithMissingField:) public convenience init(missingField: String) {
        self.init(storage: .missingField(missingField))
    }
    @objc(initWithUnsupportedEncoding:) public convenience init(unsupportedEncoding: String) {
        self.init(storage: .unsupportedEncoding(unsupportedEncoding))
    }
    @objc(initWithUnsupportedType:) public convenience init(unsupportedType: String) {
        self.init(storage: .unsupportedType(unsupportedType))
    }
    @objc public var localizedDescription: String { storage?.localizedDescription ?? fallbackMessage }
    @objc public var errorDescription: String? { storage?.localizedDescription ?? fallbackMessage }
    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: localizedDescription])
    }
}

@objc(TSWObjectStats)
@MainActor
public class TSWObjectStats: NSObject {
    var storage: ThreeHelpers.ObjectStats
    init(storage: ThreeHelpers.ObjectStats) {
        self.storage = storage
        super.init()
    }
    @objc public var uid: String { storage.uid }
    @objc public var cid: String { storage.cid }
    @objc public var name: String {
        get { storage.name }
        set { storage.name = newValue }
    }
    @objc public var timestamp: Double {
        get { storage.timestamp }
        set { storage.timestamp = newValue }
    }
    @objc public var cpu: Double {
        get { storage.cpu }
        set { storage.cpu = newValue }
    }
    @objc public var gpu: Double {
        get { storage.gpu }
        set { storage.gpu = newValue }
    }
    @objc public var fps: Double {
        get { storage.fps }
        set { storage.fps = newValue }
    }
    @objc public var gpuNotAvailable: Bool {
        get { storage.gpuNotAvailable }
        set { storage.gpuNotAvailable = newValue }
    }
    @objc public var parent: TSWInspectorStatsContainer? {
        get { (storage.parent).map { TSWInspectorStatsContainer(storage: $0) } }
        set { storage.parent = (newValue).map { $0.storage } }
    }
    @objc public var isRenderStats: Bool { storage.isRenderStats }
    @objc public var isComputeStats: Bool { storage.isComputeStats }
    @objc(initWithUid:name:) public init(uid: String, name: String) {
        storage = ThreeHelpers.ObjectStats(uid: uid, name: name)
        super.init()
    }
}

@objc(TSWOutputModule)
@MainActor
public class TSWOutputModule: NSObject {
    var storage: ThreeHelpers.OutputModule
    init(storage: ThreeHelpers.OutputModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.OutputModule()
        super.init()
    }
    @objc public var params: TSWOutputParams {
        get { TSWOutputParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:) public init(params: TSWOutputParams, onChange: ((TSWModule) -> Void)?) {
        storage = ThreeHelpers.OutputModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
        )
        super.init()
    }
    @objc(setFileName:) public func setFileName(_ fileName: String) { storage.setFileName(fileName) }
    @objc(applyPixel:g:b:) public func applyPixel(_ r: Double, _ g: Double, _ b: Double) -> TSWRGBColor {
        TSWRGBColor(storage: storage.applyPixel(r, g, b))
    }
    @objc(reset) public func reset() { storage.reset() }
    @objc(toJSON) public func toJSON() -> [String: Any] { storage.toJSON() }
    @objc(fromJSON:) public func fromJSON(_ json: [String: Any]) { storage.fromJSON(json) }
}

@objc(TSWOutputParams)
@MainActor
public class TSWOutputParams: NSObject {
    var storage: ThreeHelpers.OutputParams
    init(storage: ThreeHelpers.OutputParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.OutputParams()
        super.init()
    }
    @objc public var fileName: String {
        get { storage.fileName }
        set { storage.fileName = newValue }
    }
    @objc(initWithFileName:) public init(fileName: String) {
        storage = ThreeHelpers.OutputParams(fileName: fileName)
        super.init()
    }
}

@objc(TSWParameterEditor)
@MainActor
public class TSWParameterEditor: NSObject {
    var storage: ThreeHelpers.ParameterEditor
    init(storage: ThreeHelpers.ParameterEditor) {
        self.storage = storage
        super.init()
    }
    @objc public var control: TSWValue { TSWValue(storage: storage.control) }
    @objc public var label: TSWInspectorValueSpan { TSWInspectorValueSpan(storage: storage.label) }
    @objc public var item: TSWItem { TSWItem(storage: storage.item) }
    @objc public var infoIcon: TSWInspectorInfoIcon? { (storage.infoIcon).map { TSWInspectorInfoIcon(storage: $0) } }
    @objc public var domElement: TSWInspectorElement { TSWInspectorElement(storage: storage.domElement) }
    @objc(name:) @discardableResult public func name(_ name: String) -> TSWParameterEditor {
        storage.name(name)
        return self
    }
    @objc(info:) @discardableResult public func info(_ text: String) -> TSWParameterEditor {
        storage.info(text)
        return self
    }
    @objc(listen) @discardableResult public func listen() -> TSWParameterEditor {
        storage.listen()
        return self
    }
    @objc(stopListening) @discardableResult public func stopListening() -> TSWParameterEditor {
        storage.stopListening()
        return self
    }
    @objc(onChange:) @discardableResult public func onChange(_ callback: @escaping (Any?) -> Void) -> TSWParameterEditor
    {
        storage.onChange((({ (callback: @escaping (Any?) -> Void) in { (a0: Any?) in callback(a0) } }))(callback))
        return self
    }
    @objc(setValue:) @discardableResult public func setValue(_ value: Any?) -> TSWParameterEditor {
        storage.setValue(value)
        return self
    }
    @objc(getValue) public func getValue() -> Any? { storage.getValue() }
}

@objc(TSWParameterRecord)
@MainActor
public class TSWParameterRecord: NSObject {
    var storage: ThreeHelpers.ParameterRecord
    init(storage: ThreeHelpers.ParameterRecord) {
        self.storage = storage
        super.init()
    }
    @objc public var object: AnyObject? { storage.object }
    @objc public var key: String { storage.key }
    @objc public var editor: TSWParameterEditor { TSWParameterEditor(storage: storage.editor) }
    @objc public var subItem: TSWItem { TSWItem(storage: storage.subItem) }
}

@objc(TSWParameters)
@MainActor
public class TSWParameters: NSObject {
    var storage: ThreeHelpers.Parameters
    init(storage: ThreeHelpers.Parameters) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Parameters()
        super.init()
    }
    @objc public var paramList: TSWList { TSWList(storage: storage.paramList) }
    @objc public var groups: [TSWParametersGroup] {
        get { (storage.groups).map { TSWParametersGroup(storage: $0) } }
        set { storage.groups = (newValue).map { $0.storage } }
    }
    @objc(initWithOptions:) public init(options: TSWParametersOptions) {
        storage = ThreeHelpers.Parameters(options: options.storage)
        super.init()
    }
    @objc(createGroup:) public func createGroup(_ name: String) -> TSWParametersGroup {
        TSWParametersGroup(storage: storage.createGroup(name))
    }
}

@objc(TSWParametersGroup)
@MainActor
public class TSWParametersGroup: NSObject {
    var storage: ThreeHelpers.ParametersGroup
    init(storage: ThreeHelpers.ParametersGroup) {
        self.storage = storage
        super.init()
    }
    @objc public var parameters: TSWParameters? {
        get { (storage.parameters).map { TSWParameters(storage: $0) } }
        set { storage.parameters = (newValue).map { $0.storage } }
    }
    @objc public var paramList: TSWItem { TSWItem(storage: storage.paramList) }
    @objc public var objects: [TSWParameterRecord] {
        get { (storage.objects).map { TSWParameterRecord(storage: $0) } }
        set { storage.objects = (newValue).map { $0.storage } }
    }
    @objc(initWithParameters:name:) public init(parameters: TSWParameters?, name: String) {
        storage = ThreeHelpers.ParametersGroup(parameters: (parameters).map { $0.storage }, name: name)
        super.init()
    }
    @objc(close) @discardableResult public func close() -> TSWParametersGroup {
        storage.close()
        return self
    }
    @objc(name:) @discardableResult public func name(_ name: String) -> TSWParametersGroup {
        storage.name(name)
        return self
    }
    @objc(show) @discardableResult public func show() -> TSWParametersGroup {
        storage.show()
        return self
    }
    @objc(hide) @discardableResult public func hide() -> TSWParametersGroup {
        storage.hide()
        return self
    }
    @objc(addFolder:) public func addFolder(_ name: String) -> TSWParametersGroup {
        TSWParametersGroup(storage: storage.addFolder(name))
    }
    @objc(addStringName:get:set:) public func addString(
        name: String?,
        get: @escaping () -> String,
        set: @escaping (String) -> Void,
    ) -> TSWParameterEditor {
        TSWParameterEditor(
            storage: storage.addString(
                name: name,
                get: (({ (callback: @escaping () -> String) in { () in callback() } }))(get),
                set: (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))(set),
            )
        )
    }
    @objc(addBooleanName:get:set:) public func addBoolean(
        name: String?,
        get: @escaping () -> Bool,
        set: @escaping (Bool) -> Void,
    ) -> TSWParameterEditor {
        TSWParameterEditor(
            storage: storage.addBoolean(
                name: name,
                get: (({ (callback: @escaping () -> Bool) in { () in callback() } }))(get),
                set: (({ (callback: @escaping (Bool) -> Void) in { (a0: Bool) in callback(a0) } }))(set),
            )
        )
    }
    @objc(addNumberName:get:set:min:max:step:) public func addNumber(
        name: String?,
        get: @escaping () -> Double,
        set: @escaping (Double) -> Void,
        min: Double,
        max: Double,
        step: Double,
    ) -> TSWParameterEditor {
        TSWParameterEditor(
            storage: storage.addNumber(
                name: name,
                get: (({ (callback: @escaping () -> Double) in { () in callback() } }))(get),
                set: (({ (callback: @escaping (Double) -> Void) in { (a0: Double) in callback(a0) } }))(set),
                min: min,
                max: max,
                step: step,
            )
        )
    }
    @objc(addSliderName:get:set:min:max:step:) public func addSlider(
        name: String?,
        get: @escaping () -> Double,
        set: @escaping (Double) -> Void,
        min: Double,
        max: Double,
        step: Double,
    ) -> TSWParameterEditor {
        TSWParameterEditor(
            storage: storage.addSlider(
                name: name,
                get: (({ (callback: @escaping () -> Double) in { () in callback() } }))(get),
                set: (({ (callback: @escaping (Double) -> Void) in { (a0: Double) in callback(a0) } }))(set),
                min: min,
                max: max,
                step: step,
            )
        )
    }
    @objc(addSelectName:get:set:options:) public func addSelect(
        name: String?,
        get: @escaping () -> String,
        set: @escaping (String) -> Void,
        options: TSWValueSelectOptions,
    ) -> TSWParameterEditor {
        TSWParameterEditor(
            storage: storage.addSelect(
                name: name,
                get: (({ (callback: @escaping () -> String) in { () in callback() } }))(get),
                set: (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))(set),
                options: options.storage,
            )
        )
    }
    @objc(addColorName:get:set:) public func addColor(
        name: String?,
        get: @escaping () -> String,
        set: @escaping (String) -> Void,
    ) -> TSWParameterEditor {
        TSWParameterEditor(
            storage: storage.addColor(
                name: name,
                get: (({ (callback: @escaping () -> String) in { () in callback() } }))(get),
                set: (({ (callback: @escaping (String) -> Void) in { (a0: String) in callback(a0) } }))(set),
            )
        )
    }
    @objc(addColorValueName:get:set:) public func addColorValue(
        name: String?,
        get: @escaping () -> TSWColor,
        set: @escaping (TSWColor) -> Void,
    ) -> TSWParameterEditor {
        TSWParameterEditor(
            storage: storage.addColorValue(
                name: name,
                get: (({ (callback: @escaping () -> TSWColor) in { () in callback().value } }))(get),
                set: (({ (callback: @escaping (TSWColor) -> Void) in { (a0: Color) in callback(TSWColor(value: a0)) } }))(
                    set
                ),
            )
        )
    }
    @objc(addButtonName:action:) public func addButton(
        name: String,
        action: @escaping () -> Void,
    ) -> TSWParameterEditor {
        TSWParameterEditor(
            storage: storage.addButton(
                name: name,
                action: (({ (callback: @escaping () -> Void) in { () in callback() } }))(action),
            )
        )
    }
}

@objc(TSWParametersOptions)
@MainActor
public class TSWParametersOptions: NSObject {
    var storage: ThreeHelpers.ParametersOptions
    init(storage: ThreeHelpers.ParametersOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ParametersOptions()
        super.init()
    }
    @objc public var name: String? {
        get { storage.name }
        set { storage.name = newValue }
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
    @objc(initWithName:allowDetach:builtin:icon:) public init(
        name: String?,
        allowDetach: Bool,
        builtin: Bool,
        icon: String?,
    ) {
        storage = ThreeHelpers.ParametersOptions(name: name, allowDetach: allowDetach, builtin: builtin, icon: icon)
        super.init()
    }
}

@objc(TSWParsedCube)
@MainActor
public class TSWParsedCube: NSObject {
    var storage: ThreeHelpers.ParsedCube
    init(storage: ThreeHelpers.ParsedCube) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ParsedCube()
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
    @objc public var data: [[Double]] {
        get { storage.data }
        set { storage.data = newValue }
    }
    @objc public var dataLines: [[Double]] {
        get { storage.dataLines }
        set { storage.dataLines = newValue }
    }
    @objc(initWithTitle:size:data:) public init(title: String, size: Int, data: [[Double]]) {
        storage = ThreeHelpers.ParsedCube(title: title, size: size, data: data)
        super.init()
    }
}

@objc(TSWPerformance)
@MainActor
public class TSWPerformance: NSObject {
    var storage: ThreeHelpers.Performance
    init(storage: ThreeHelpers.Performance) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Performance()
        super.init()
    }
    @objc public var graph: TSWGraph { TSWGraph(storage: storage.graph) }
    @objc public var frameStats: TSWItem { TSWItem(storage: storage.frameStats) }
    @objc public var graphStats: TSWItem { TSWItem(storage: storage.graphStats) }
    @objc public var miscellaneous: TSWItem { TSWItem(storage: storage.miscellaneous) }
    @objc public var graphFpsCounter: TSWInspectorValueSpan { TSWInspectorValueSpan(storage: storage.graphFpsCounter) }
    @objc(initWithOptions:) public init(options: TSWTabOptions) {
        storage = ThreeHelpers.Performance(options: options.storage)
        super.init()
    }
    @objc(resolveStats:stats:budget:) public func resolveStats(
        _ inspector: TSWInspector,
        _ stats: TSWObjectStats,
        _ budget: Double,
    ) { storage.resolveStats(inspector.storage, stats.storage, budget) }
    @objc(updateGraph:frame:) public func updateGraph(_ inspector: TSWInspector, _ frame: TSWInspectorFrame?) {
        storage.updateGraph(inspector.storage, (frame).map { $0.storage })
    }
    @objc(addNotInUse:item:) public func addNotInUse(_ cid: String, _ item: TSWItem) {
        storage.addNotInUse(cid, item.storage)
    }
    @objc(updateNotInUse:) public func updateNotInUse(_ cid: String) { storage.updateNotInUse(cid) }
    @objc(updateText:frame:) public func updateText(_ inspector: TSWInspector, _ frame: TSWInspectorFrame) {
        storage.updateText(inspector.storage, frame.storage)
    }
}

@objc(TSWProfiler)
@MainActor
public class TSWProfiler: NSObject {
    var storage: ThreeHelpers.Profiler
    init(storage: ThreeHelpers.Profiler) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Profiler()
        super.init()
    }
    @objc public var inspector: AnyObject? {
        get { storage.inspector }
        set { storage.inspector = newValue }
    }
    @objc public var nonce: String? { storage.nonce }
    @objc public var activeTabId: String? {
        get { storage.activeTabId }
        set { storage.activeTabId = newValue }
    }
    @objc public var isResizing: Bool {
        get { storage.isResizing }
        set { storage.isResizing = newValue }
    }
    @objc public var lastHeightBottom: Double {
        get { storage.lastHeightBottom }
        set { storage.lastHeightBottom = newValue }
    }
    @objc public var lastWidthRight: Double {
        get { storage.lastWidthRight }
        set { storage.lastWidthRight = newValue }
    }
    @objc public var position: String {
        get { storage.position }
        set { storage.position = newValue }
    }
    @objc public var maxZIndex: Int {
        get { storage.maxZIndex }
        set { storage.maxZIndex = newValue }
    }
    @objc public var nextTabOriginalIndex: Int {
        get { storage.nextTabOriginalIndex }
        set { storage.nextTabOriginalIndex = newValue }
    }
    @objc public var horizontalAlign: String {
        get { storage.horizontalAlign }
        set { storage.horizontalAlign = newValue }
    }
    @objc public var verticalAlign: String {
        get { storage.verticalAlign }
        set { storage.verticalAlign = newValue }
    }
    @objc public var viewportWidth: Double {
        get { storage.viewportWidth }
        set { storage.viewportWidth = newValue }
    }
    @objc public var viewportHeight: Double {
        get { storage.viewportHeight }
        set { storage.viewportHeight = newValue }
    }
    @objc public var panelWidth: Double { storage.panelWidth }
    @objc public var panelHeight: Double { storage.panelHeight }
    @objc public var pendingDetachedTabs: [TSWDetachedTabLayout]? {
        get { (storage.pendingDetachedTabs).map { ($0).map { TSWDetachedTabLayout(storage: $0) } } }
        set { storage.pendingDetachedTabs = (newValue).map { ($0).map { $0.storage } } }
    }
    @objc public var isLoadingLayout: Bool { storage.isLoadingLayout }
    @objc public var domElement: TSWInspectorElement { TSWInspectorElement(storage: storage.domElement) }
    @objc public var toggleButton: TSWInspectorElement { TSWInspectorElement(storage: storage.toggleButton) }
    @objc public var miniPanel: TSWInspectorElement { TSWInspectorElement(storage: storage.miniPanel) }
    @objc public var panel: TSWInspectorElement { TSWInspectorElement(storage: storage.panel) }
    @objc public var header: TSWInspectorElement { TSWInspectorElement(storage: storage.header) }
    @objc public var tabsContainer: TSWInspectorElement { TSWInspectorElement(storage: storage.tabsContainer) }
    @objc public var controls: TSWInspectorElement { TSWInspectorElement(storage: storage.controls) }
    @objc public var floatingBtn: TSWInspectorElement { TSWInspectorElement(storage: storage.floatingBtn) }
    @objc public var maximizeBtn: TSWInspectorElement { TSWInspectorElement(storage: storage.maximizeBtn) }
    @objc public var hideBtn: TSWInspectorElement { TSWInspectorElement(storage: storage.hideBtn) }
    @objc public var contentWrapper: TSWInspectorElement { TSWInspectorElement(storage: storage.contentWrapper) }
    @objc public var builtinTabsContainer: TSWInspectorElement {
        TSWInspectorElement(storage: storage.builtinTabsContainer)
    }
    @objc public var toggleGraph: TSWGraph { TSWGraph(storage: storage.toggleGraph) }
    @objc public var isMaximized: Bool { storage.isMaximized }
    @objc public var isMobile: Bool { storage.isMobile }
    @objc public var isSmallScreen: Bool { storage.isSmallScreen }
    @objc(initWithInspector:options:) public init(inspector: AnyObject?, options: TSWProfilerOptions) {
        storage = ThreeHelpers.Profiler(inspector: inspector, options: options.storage)
        super.init()
    }
    @objc(getSize) public func getSize() -> CGSize { storage.getSize() }
    @objc(detectMobile) public func detectMobile() -> Bool { storage.detectMobile() }
    @objc(updateViewportWidth:height:) public func updateViewport(width: Double, height: Double) {
        storage.updateViewport(width: width, height: height)
    }
    @objc(handleOrientationChange) public func handleOrientationChange() { storage.handleOrientationChange() }
    @objc(setupOrientationListener) public func setupOrientationListener() { storage.setupOrientationListener() }
    @objc(setupWindowResizeListener) public func setupWindowResizeListener() { storage.setupWindowResizeListener() }
    @objc(constrainWindowToBounds:) public func constrainWindowToBounds(_ windowPanel: TSWInspectorElement) {
        storage.constrainWindowToBounds(windowPanel.storage)
    }
    @objc(setupShell) public func setupShell() { storage.setupShell() }
    @objc(setupResizing) public func setupResizing() { storage.setupResizing() }
    @objc(toggleMaximize) public func toggleMaximize() { storage.toggleMaximize() }
    @objc(hide) public func hide() { storage.hide() }
    @objc(show:) public func show(_ tab: TSWTab) { storage.show(tab.storage) }
    @objc(addTab:) public func addTab(_ tab: TSWTab) { storage.addTab(tab.storage) }
    @objc(addBuiltinTab:) public func addBuiltinTab(_ tab: TSWTab) { storage.addBuiltinTab(tab.storage) }
    @objc(removeTab:) public func removeTab(_ tab: TSWTab?) { storage.removeTab((tab).map { $0.storage }) }
    @objc(updatePanelSize) public func updatePanelSize() { storage.updatePanelSize() }
    @objc(checkHeaderScroll) public func checkHeaderScroll() { storage.checkHeaderScroll() }
    @objc(setupTabDragAndDrop:) public func setupTabDragAndDrop(_ tab: TSWTab) {
        storage.setupTabDragAndDrop(tab.storage)
    }
    @objc(createPreviewWindowTab:x:y:) public func createPreviewWindow(
        tab: TSWTab,
        x: Double,
        y: Double,
    ) -> TSWInspectorElement {
        TSWInspectorElement(storage: storage.createPreviewWindow(tab: tab.storage, x: x, y: y))
    }
    @objc(detachTab:x:y:) public func detachTab(_ tab: TSWTab, x: Double, y: Double) {
        storage.detachTab(tab.storage, x: x, y: y)
    }
    @objc(bringWindowToFront:) public func bringWindowToFront(_ windowPanel: TSWInspectorElement) {
        storage.bringWindowToFront(windowPanel.storage)
    }
    @objc(setupDetachedWindowDragWindowPanel:header:tab:) public func setupDetachedWindowDrag(
        windowPanel: TSWInspectorElement,
        header: TSWInspectorElement,
        tab: TSWTab,
    ) { storage.setupDetachedWindowDrag(windowPanel: windowPanel.storage, header: header.storage, tab: tab.storage) }
    @objc(setupDetachedWindowResizeWindowPanel:resizerTop:resizerRight:resizerBottom:resizerLeft:resizerCorner:)
    public func setupDetachedWindowResize(
        windowPanel: TSWInspectorElement,
        resizerTop: TSWInspectorElement,
        resizerRight: TSWInspectorElement,
        resizerBottom: TSWInspectorElement,
        resizerLeft: TSWInspectorElement,
        resizerCorner: TSWInspectorElement,
    ) {
        storage.setupDetachedWindowResize(
            windowPanel: windowPanel.storage,
            resizerTop: resizerTop.storage,
            resizerRight: resizerRight.storage,
            resizerBottom: resizerBottom.storage,
            resizerLeft: resizerLeft.storage,
            resizerCorner: resizerCorner.storage,
        )
    }
    @objc(reattachTab:) public func reattachTab(_ tab: TSWTab) { storage.reattachTab(tab.storage) }
    @objc(setActiveTab:) public func setActiveTab(_ id: String) { storage.setActiveTab(id) }
    @objc(togglePanel) public func togglePanel() { storage.togglePanel() }
    @objc(togglePosition) public func togglePosition() { storage.togglePosition() }
    @objc(setPosition2:) public func setPosition(_ targetPosition: String) { storage.setPosition(targetPosition) }
    @objc(saveLayout) public func saveLayout() { storage.saveLayout() }
    @objc(loadLayout) public func loadLayout() { storage.loadLayout() }
    @objc(restoreDetachedTabs) public func restoreDetachedTabs() { storage.restoreDetachedTabs() }
    @objc(setHorizontalAlign2:) @discardableResult public func setHorizontalAlign(_ value: String) -> TSWProfiler {
        storage.setHorizontalAlign(value)
        return self
    }
    @objc(setVerticalAlign2:) @discardableResult public func setVerticalAlign(_ value: String) -> TSWProfiler {
        storage.setVerticalAlign(value)
        return self
    }
    @objc(updateWidgetPosition) public func updateWidgetPosition() { storage.updateWidgetPosition() }
    @objc(isVertical) public func isVertical() -> Bool { storage.isVertical() }
    @objc(notifyLayoutChange) public func notifyLayoutChange() { storage.notifyLayoutChange() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWProfilerEvent)
@MainActor
public class TSWProfilerEvent: NSObject {
    var storage: ThreeHelpers.ProfilerEvent
    init(storage: ThreeHelpers.ProfilerEvent) {
        self.storage = storage
        super.init()
    }
    @objc public var type: String { storage.type }
    @objc public var position: String? { storage.position }
    @objc public var isVertical: NSNumber? { (storage.isVertical).map { NSNumber(value: $0) } }
    @objc(initWithType:position:isVertical:) public init(type: String, position: String?, isVertical: NSNumber?) {
        storage = ThreeHelpers.ProfilerEvent(
            type: type,
            position: position,
            isVertical: (isVertical).map { $0.boolValue },
        )
        super.init()
    }
}

@objc(TSWProfilerOptions)
@MainActor
public class TSWProfilerOptions: NSObject {
    var storage: ThreeHelpers.ProfilerOptions
    init(storage: ThreeHelpers.ProfilerOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.ProfilerOptions()
        super.init()
    }
    @objc public var nonce: String? {
        get { storage.nonce }
        set { storage.nonce = newValue }
    }
    @objc(initWithNonce:) public init(nonce: String?) {
        storage = ThreeHelpers.ProfilerOptions(nonce: nonce)
        super.init()
    }
}

@objc(TSWRGBColor)
@MainActor
public class TSWRGBColor: NSObject {
    var storage: ThreeHelpers.RGBColor
    init(storage: ThreeHelpers.RGBColor) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.RGBColor()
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
    @objc(initWithR:g:b:) public init(r: Double, g: Double, b: Double) {
        storage = ThreeHelpers.RGBColor(r: r, g: g, b: b)
        super.init()
    }
}

@objc(TSWRenderStats)
@MainActor
public class TSWRenderStats: NSObject {
    var storage: ThreeHelpers.RenderStats
    init(storage: ThreeHelpers.RenderStats) {
        self.storage = storage
        super.init()
    }
    @objc public var scene: TSWScene? { (storage.scene).map { TSWScene(scene: $0) } }
    @objc public var camera: TSWCamera? { (storage.camera).map { TSWCamera(camera: $0) } }
    @objc public var renderTarget: TSWRenderTarget? { (storage.renderTarget).map { TSWRenderTarget(value: $0) } }
    @objc public var isRenderStats: Bool { storage.isRenderStats }
    @objc(initWithUid:scene:camera:renderTarget:) public init(
        uid: String,
        scene: TSWScene?,
        camera: TSWCamera?,
        renderTarget: TSWRenderTarget?,
    ) {
        storage = ThreeHelpers.RenderStats(
            uid: uid,
            scene: (scene).map { ($0.object as! Scene) },
            camera: (camera).map { ($0.object as! Camera) },
            renderTarget: (renderTarget).map { $0.value },
        )
        super.init()
    }
}

@objc(TSWRendererInspector)
@MainActor
public class TSWRendererInspector: NSObject {
    var storage: ThreeHelpers.RendererInspector
    init(storage: ThreeHelpers.RendererInspector) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.RendererInspector()
        super.init()
    }
    @objc public var currentContext: TSWInspectorStatsContainer? {
        get { (storage.currentContext).map { TSWInspectorStatsContainer(storage: $0) } }
        set { storage.currentContext = (newValue).map { $0.storage } }
    }
    @objc public var currentRender: TSWRenderStats? {
        get { (storage.currentRender).map { TSWRenderStats(storage: $0) } }
        set { storage.currentRender = (newValue).map { $0.storage } }
    }
    @objc public var currentCompute: TSWComputeStats? {
        get { (storage.currentCompute).map { TSWComputeStats(storage: $0) } }
        set { storage.currentCompute = (newValue).map { $0.storage } }
    }
    @objc public var currentNodes: [Any]? {
        get { storage.currentNodes }
        set { storage.currentNodes = newValue }
    }
    @objc public var lastFrame: TSWInspectorFrame? {
        get { (storage.lastFrame).map { TSWInspectorFrame(storage: $0) } }
        set { storage.lastFrame = (newValue).map { $0.storage } }
    }
    @objc public var frames: [TSWInspectorFrame] {
        get { (storage.frames).map { TSWInspectorFrame(storage: $0) } }
        set { storage.frames = (newValue).map { $0.storage } }
    }
    @objc public var maxFrames: Int {
        get { storage.maxFrames }
        set { storage.maxFrames = newValue }
    }
    @objc public var fps: Double {
        get { storage.fps }
        set { storage.fps = newValue }
    }
    @objc public var overdraw: Bool {
        get { storage.overdraw }
        set { storage.overdraw = newValue }
    }
    @objc public var isRendererInspector: Bool { storage.isRendererInspector }
    @objc public var isAvailable: Bool { storage.isAvailable }
    @objc(getParent) public func getParent() -> TSWInspectorStatsContainer? {
        (storage.getParent()).map { TSWInspectorStatsContainer(storage: $0) }
    }
    @objc(begin) public func begin() { storage.begin() }
    @objc(finish) public func finish() { storage.finish() }
    @objc(getPrimaryPass) public func getPrimaryPass() -> TSWRenderStats? {
        (storage.getPrimaryPass()).map { TSWRenderStats(storage: $0) }
    }
    @objc(getFrame) public func getFrame() -> TSWInspectorFrame? {
        (storage.getFrame()).map { TSWInspectorFrame(storage: $0) }
    }
    @objc(getFrameById:) public func getFrameById(_ frameId: Int) -> TSWInspectorFrame? {
        (storage.getFrameById(frameId)).map { TSWInspectorFrame(storage: $0) }
    }
    @objc(updateTabs) public func updateTabs() { storage.updateTabs() }
    @objc(resolveFrame:) public func resolveFrame(_ frame: TSWInspectorFrame) { storage.resolveFrame(frame.storage) }
    @objc(addFrame:) public func addFrame(_ frame: TSWInspectorFrame) { storage.addFrame(frame.storage) }
    @objc(inspect:) public func inspect(_ node: Any) { storage.inspect(node) }
    @objc(beginComputeUid:computeNode:) public func beginCompute(uid: String, computeNode: AnyObject?) {
        storage.beginCompute(uid: uid, computeNode: computeNode)
    }
    @objc(finishComputeUid:) public func finishCompute(uid: String) { storage.finishCompute(uid: uid) }
    @objc(beginRenderUid:scene:camera:renderTarget:) public func beginRender(
        uid: String,
        scene: TSWScene?,
        camera: TSWCamera?,
        renderTarget: TSWRenderTarget?,
    ) {
        storage.beginRender(
            uid: uid,
            scene: (scene).map { ($0.object as! Scene) },
            camera: (camera).map { ($0.object as! Camera) },
            renderTarget: (renderTarget).map { $0.value },
        )
    }
    @objc(finishRenderUid:) public func finishRender(uid: String) { storage.finishRender(uid: uid) }
    @objc(getNodes) public func getNodes() -> [Any]? { storage.getNodes() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWRendererModule)
@MainActor
public class TSWRendererModule: NSObject {
    var storage: ThreeHelpers.RendererModule
    init(storage: ThreeHelpers.RendererModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.RendererModule()
        super.init()
    }
    @objc public var params: TSWRendererParams {
        get { TSWRendererParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc public var defaultToneMapping: Int {
        get { (storage.defaultToneMapping).rawValue }
        set { storage.defaultToneMapping = (ToneMapping(rawValue: newValue) ?? .noToneMapping) }
    }
    @objc public var defaultExposure: Double {
        get { storage.defaultExposure }
        set { storage.defaultExposure = newValue }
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
    @objc(initWithParams:onChange:onRendererChange:) public init(
        params: TSWRendererParams,
        onChange: ((TSWModule) -> Void)?,
        onRendererChange: ((TSWRendererModule) -> Void)?,
    ) {
        storage = ThreeHelpers.RendererModule(
            params: params.storage,
            onChange: (onChange).map {
                (({ (callback: @escaping (TSWModule) -> Void) in
                    { (a0: ThreeHelpers.Module) in callback(TSWModule(storage: a0)) }
                }))($0)
            },
            onRendererChange: (onRendererChange).map {
                (({ (callback: @escaping (TSWRendererModule) -> Void) in
                    { (a0: ThreeHelpers.RendererModule) in callback(TSWRendererModule(storage: a0)) }
                }))($0)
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

@objc(TSWRendererParams)
@MainActor
public class TSWRendererParams: NSObject {
    var storage: ThreeHelpers.RendererParams
    init(storage: ThreeHelpers.RendererParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.RendererParams()
        super.init()
    }
    @objc public var toneMapping: Int {
        get { (storage.toneMapping).rawValue }
        set { storage.toneMapping = (ToneMapping(rawValue: newValue) ?? .noToneMapping) }
    }
    @objc public var exposure: Double {
        get { storage.exposure }
        set { storage.exposure = newValue }
    }
    @objc(initWithToneMapping:exposure:) public init(toneMapping: Int, exposure: Double) {
        storage = ThreeHelpers.RendererParams(
            toneMapping: (ToneMapping(rawValue: toneMapping) ?? .noToneMapping),
            exposure: exposure,
        )
        super.init()
    }
}

@objc(TSWSatVibranceModule)
@MainActor
public class TSWSatVibranceModule: NSObject {
    var storage: ThreeHelpers.SatVibranceModule
    init(storage: ThreeHelpers.SatVibranceModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.SatVibranceModule()
        super.init()
    }
    @objc public var params: TSWSatVibranceParams {
        get { TSWSatVibranceParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWSatVibranceParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.SatVibranceModule(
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
        storage = ThreeHelpers.SatVibranceModule(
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

@objc(TSWSatVibranceParams)
@MainActor
public class TSWSatVibranceParams: NSObject {
    var storage: ThreeHelpers.SatVibranceParams
    init(storage: ThreeHelpers.SatVibranceParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.SatVibranceParams()
        super.init()
    }
    @objc public var saturation: Double {
        get { storage.saturation }
        set { storage.saturation = newValue }
    }
    @objc public var vibrance: Double {
        get { storage.vibrance }
        set { storage.vibrance = newValue }
    }
    @objc(initWithSaturation:vibrance:) public init(saturation: Double, vibrance: Double) {
        storage = ThreeHelpers.SatVibranceParams(saturation: saturation, vibrance: vibrance)
        super.init()
    }
}

@objc(TSWSaturationModule)
@MainActor
public class TSWSaturationModule: NSObject {
    var storage: ThreeHelpers.SaturationModule
    init(storage: ThreeHelpers.SaturationModule) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.SaturationModule()
        super.init()
    }
    @objc public var params: TSWSaturationParams {
        get { TSWSaturationParams(storage: storage.params) }
        set { storage.params = newValue.storage }
    }
    @objc(initWithParams:onChange:onRemove:id:) public init(
        params: TSWSaturationParams,
        onChange: ((TSWModule) -> Void)?,
        onRemove: ((String) -> Void)?,
        id: String,
    ) {
        storage = ThreeHelpers.SaturationModule(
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
        storage = ThreeHelpers.SaturationModule(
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

@objc(TSWSaturationParams)
@MainActor
public class TSWSaturationParams: NSObject {
    var storage: ThreeHelpers.SaturationParams
    init(storage: ThreeHelpers.SaturationParams) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.SaturationParams()
        super.init()
    }
    @objc public var saturation: Double {
        get { storage.saturation }
        set { storage.saturation = newValue }
    }
    @objc(initWithSaturation:) public init(saturation: Double) {
        storage = ThreeHelpers.SaturationParams(saturation: saturation)
        super.init()
    }
}

@objc(TSWSceneOptimizerError)
@MainActor
public class TSWSceneOptimizerError: NSObject {
    var storage: ThreeHelpers.SceneOptimizerError?
    private let fallbackMessage: String
    init(storage: ThreeHelpers.SceneOptimizerError) {
        self.storage = storage
        fallbackMessage = ""
        super.init()
    }
    public override init() {
        storage = nil
        fallbackMessage = "THREE: error"
        super.init()
    }
    @objc(initWithNotImplemented:) public convenience init(notImplemented: String) {
        self.init(storage: .notImplemented(notImplemented))
    }
    @objc public var localizedDescription: String { storage?.localizedDescription ?? fallbackMessage }
    @objc public var errorDescription: String? { storage?.localizedDescription ?? fallbackMessage }
    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: localizedDescription])
    }
}

@objc(TSWSettings)
@MainActor
public class TSWSettings: NSObject {
    var storage: ThreeHelpers.Settings
    init(storage: ThreeHelpers.Settings) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Settings()
        super.init()
    }
    @objc public static var builtInExtensions: [TSWInspectorExtensionDescriptor] {
        (ThreeHelpers.Settings.builtInExtensions).map { TSWInspectorExtensionDescriptor(storage: $0) }
    }
    @objc public static var reloadHandler: (() -> Void)? {
        get {
            (ThreeHelpers.Settings.reloadHandler).map {
                (({ (callback: @escaping () -> Void) in { () in callback() } }))($0)
            }
        }
        set {
            ThreeHelpers.Settings.reloadHandler = (newValue).map {
                (({ (callback: @escaping () -> Void) in { () in callback() } }))($0)
            }
        }
    }
    @objc(initializeInspector:) public func initialize(inspector: TSWInspector) {
        storage.initialize(inspector: inspector.storage)
    }
    @objc(registerExtensionName:url:factory:) public func registerExtension(
        name: String,
        url: String,
        factory: @escaping () -> TSWExtension,
    ) {
        storage.registerExtension(
            name: name,
            url: url,
            factory: (({ (callback: @escaping () -> TSWExtension) in { () in callback().storage } }))(factory),
        )
    }
    @objc(setActiveExtension:value:) @discardableResult public func setActiveExtension(
        _ name: String,
        _ value: Bool,
    ) -> TSWSettings {
        storage.setActiveExtension(name, value)
        return self
    }
}

@objc(TSWSimplifyModifierError)
@MainActor
public class TSWSimplifyModifierError: NSObject {
    var storage: ThreeHelpers.SimplifyModifierError
    init(storage: ThreeHelpers.SimplifyModifierError) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .missingPosition
        super.init()
    }
    @objc public static var missingPosition: TSWSimplifyModifierError {
        TSWSimplifyModifierError(storage: .missingPosition)
    }
    @objc public static var invalidCount: TSWSimplifyModifierError { TSWSimplifyModifierError(storage: .invalidCount) }
    @objc public var localizedDescription: String { storage.localizedDescription }
    @objc public var failureReason: String? { storage.failureReason }
    @objc public var recoverySuggestion: String? { storage.recoverySuggestion }
    @objc public var helpAnchor: String? { storage.helpAnchor }
    @objc public var errorDescription: String? { storage.errorDescription }
}
