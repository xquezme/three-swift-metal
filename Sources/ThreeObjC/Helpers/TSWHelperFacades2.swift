import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWInspectorBase)
@MainActor
public class TSWInspectorBase: NSObject {
    var storage: ThreeHelpers.InspectorBase
    init(storage: ThreeHelpers.InspectorBase) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorBase()
        super.init()
    }
    @objc public var currentFrame: TSWInspectorFrame? {
        get { (storage.currentFrame).map { TSWInspectorFrame(storage: $0) } }
        set { storage.currentFrame = (newValue).map { $0.storage } }
    }
    @objc public var isRunning: Bool {
        get { storage.isRunning }
        set { storage.isRunning = newValue }
    }
    @objc public var enabled: Bool {
        get { storage.enabled }
        set { storage.enabled = newValue }
    }
    @objc public var nodeFrame: TSWInspectorNodeFrame {
        get { TSWInspectorNodeFrame(storage: storage.nodeFrame) }
        set { storage.nodeFrame = newValue.storage }
    }
    @objc(setRenderer:) @discardableResult public func setRenderer(
        _ renderer: TSWInspectorRendererSource?
    ) -> TSWInspectorBase {
        storage.setRenderer((renderer).map { $0.storage })
        return self
    }
    @objc(getRenderer) public func getRenderer() -> TSWInspectorRendererSource? {
        (storage.getRenderer()).map { TSWInspectorRendererSource(storage: $0) }
    }
    @objc(begin) public func begin() { storage.begin() }
    @objc(finish) public func finish() { storage.finish() }
    @objc(inspect:) public func inspect(_ node: Any) { storage.inspect(node) }
    @objc(computeAsyncComputeNode:dispatchSize:) public func computeAsync(computeNode: AnyObject, dispatchSize: Any) {
        storage.computeAsync(computeNode: computeNode, dispatchSize: dispatchSize)
    }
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
    @objc(copyTextureToTexture:dstTexture:) public func copyTextureToTexture(
        _ srcTexture: AnyObject?,
        _ dstTexture: AnyObject?,
    ) { storage.copyTextureToTexture(srcTexture, dstTexture) }
    @objc(copyFramebufferToTexture:) public func copyFramebufferToTexture(_ framebufferTexture: AnyObject?) {
        storage.copyFramebufferToTexture(framebufferTexture)
    }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWInspectorCanvasTarget)
@MainActor
public class TSWInspectorCanvasTarget: NSObject {
    var storage: ThreeHelpers.InspectorCanvasTarget
    init(storage: ThreeHelpers.InspectorCanvasTarget) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorCanvasTarget()
        super.init()
    }
    @objc public var domElement: TSWInspectorElement { TSWInspectorElement(storage: storage.domElement) }
    @objc public var width: Double { storage.width }
    @objc public var height: Double { storage.height }
    @objc public var pixelRatio: Double { storage.pixelRatio }
    @objc public var onResize: ((Double, Double) -> Void)? {
        get {
            (storage.onResize).map {
                (({ (callback: @escaping (Double, Double) -> Void) in { (a0: Double, a1: Double) in callback(a0, a1) } }))(
                    $0
                )
            }
        }
        set {
            storage.onResize = (newValue).map {
                (({ (callback: @escaping (Double, Double) -> Void) in { (a0: Double, a1: Double) in callback(a0, a1) } }))(
                    $0
                )
            }
        }
    }
    @objc public var invalidateHandler: (() -> Void)? {
        get { (storage.invalidateHandler).map { (({ (callback: @escaping () -> Void) in { () in callback() } }))($0) } }
        set {
            storage.invalidateHandler = (newValue).map {
                (({ (callback: @escaping () -> Void) in { () in callback() } }))($0)
            }
        }
    }
    @objc public var disposeHandler: (() -> Void)? {
        get { (storage.disposeHandler).map { (({ (callback: @escaping () -> Void) in { () in callback() } }))($0) } }
        set {
            storage.disposeHandler = (newValue).map {
                (({ (callback: @escaping () -> Void) in { () in callback() } }))($0)
            }
        }
    }
    @objc(initWithDomElement:) public init(domElement: TSWInspectorElement) {
        storage = ThreeHelpers.InspectorCanvasTarget(domElement: domElement.storage)
        super.init()
    }
    @objc(setPixelRatio2:) public func setPixelRatio(_ ratio: Double) { storage.setPixelRatio(ratio) }
    @objc(setSize:height:) public func setSize(_ width: Double, _ height: Double) { storage.setSize(width, height) }
    @objc(getDrawingBufferSize) public func getDrawingBufferSize() -> CGSize { storage.getDrawingBufferSize() }
    @objc(invalidate) public func invalidate() { storage.invalidate() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWInspectorClassList)
@MainActor
public class TSWInspectorClassList: NSObject {
    var storage: ThreeHelpers.InspectorClassList
    init(storage: ThreeHelpers.InspectorClassList) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorClassList()
        super.init()
    }
    @objc public var value: String { storage.value }
    @objc(initWithClassName:) public init(_ className: String) {
        storage = ThreeHelpers.InspectorClassList(className)
        super.init()
    }
    @objc(set:) public func set(_ className: String) { storage.set(className) }
    @objc(contains:) public func contains(_ name: String) -> Bool { storage.contains(name) }
    @objc(toggle:force:) public func toggle(_ name: String, _ force: NSNumber?) -> Bool {
        storage.toggle(name, (force).map { $0.boolValue })
    }
    @objc(all) public func all() -> [String] { storage.all() }
}

@objc(TSWInspectorColorValue)
@MainActor
public class TSWInspectorColorValue: NSObject {
    var storage: ThreeHelpers.InspectorColorValue
    init(storage: ThreeHelpers.InspectorColorValue) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .color(Color())
        super.init()
    }
    @objc(initWithColor:) public convenience init(color: TSWColor) { self.init(storage: .color(color.value)) }
    @objc(initWithHex:) public convenience init(hex: Int) { self.init(storage: .hex(hex)) }
    @objc(initWithString:) public convenience init(string: String) { self.init(storage: .string(string)) }
    @objc public var hexString: String { storage.hexString }
    @objc public var hexInt: Int { storage.hexInt }
}

@objc(TSWInspectorCycle)
@MainActor
public class TSWInspectorCycle: NSObject {
    var storage: ThreeHelpers.InspectorCycle
    init(storage: ThreeHelpers.InspectorCycle) {
        self.storage = storage
        super.init()
    }
    @objc public var needsUpdate: Bool {
        get { storage.needsUpdate }
        set { storage.needsUpdate = newValue }
    }
    @objc public var duration: Double {
        get { storage.duration }
        set { storage.duration = newValue }
    }
    @objc public var time: Double {
        get { storage.time }
        set { storage.time = newValue }
    }
    @objc(initWithDuration:) public init(duration: Double) {
        storage = ThreeHelpers.InspectorCycle(duration: duration)
        super.init()
    }
}

@objc(TSWInspectorDisplayCycle)
@MainActor
public class TSWInspectorDisplayCycle: NSObject {
    var storage: ThreeHelpers.InspectorDisplayCycle
    init(storage: ThreeHelpers.InspectorDisplayCycle) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorDisplayCycle()
        super.init()
    }
    @objc public var text: TSWInspectorCycle { TSWInspectorCycle(storage: storage.text) }
    @objc public var graph: TSWInspectorCycle { TSWInspectorCycle(storage: storage.graph) }
    @objc public var toggleGraph: TSWInspectorCycle { TSWInspectorCycle(storage: storage.toggleGraph) }
}

@objc(TSWInspectorElement)
@MainActor
public class TSWInspectorElement: NSObject {
    var storage: ThreeHelpers.InspectorElement
    init(storage: ThreeHelpers.InspectorElement) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorElement()
        super.init()
    }
    @objc public var tagName: String { storage.tagName }
    @objc public var id: String? {
        get { storage.id }
        set { storage.id = newValue }
    }
    @objc public var classList: TSWInspectorClassList { TSWInspectorClassList(storage: storage.classList) }
    @objc public var style: TSWInspectorStyleDeclaration { TSWInspectorStyleDeclaration(storage: storage.style) }
    @objc public var dataset: [String: String] {
        get { storage.dataset }
        set { storage.dataset = newValue }
    }
    @objc public var attributes: [String: String] {
        get { storage.attributes }
        set { storage.attributes = newValue }
    }
    @objc public var textContent: String? {
        get { storage.textContent }
        set { storage.textContent = newValue }
    }
    @objc public var innerHTML: String? {
        get { storage.innerHTML }
        set { storage.innerHTML = newValue }
    }
    @objc public var value: String {
        get { storage.value }
        set { storage.value = newValue }
    }
    @objc public var isChecked: Bool {
        get { storage.isChecked }
        set { storage.isChecked = newValue }
    }
    @objc public var title: String? {
        get { storage.title }
        set { storage.title = newValue }
    }
    @objc public var children: [TSWInspectorElement] { (storage.children).map { TSWInspectorElement(storage: $0) } }
    @objc public var parent: TSWInspectorElement? {
        get { (storage.parent).map { TSWInspectorElement(storage: $0) } }
        set { storage.parent = (newValue).map { $0.storage } }
    }
    @objc public var firstChild: TSWInspectorElement? { (storage.firstChild).map { TSWInspectorElement(storage: $0) } }
    @objc public var childNodes: [TSWInspectorElement] { (storage.childNodes).map { TSWInspectorElement(storage: $0) } }
    @objc public var isHidden: Bool {
        get { storage.isHidden }
        set { storage.isHidden = newValue }
    }
    @objc public var offsetWidth: Double { storage.offsetWidth }
    @objc public var offsetHeight: Double { storage.offsetHeight }
    @objc(initWithTag:className:) public init(tag: String, className: String) {
        storage = ThreeHelpers.InspectorElement(tag: tag, className: className)
        super.init()
    }
    @objc(appendChild:) public func appendChild(_ child: TSWInspectorElement) { storage.appendChild(child.storage) }
    @objc(insertBefore:reference:) public func insertBefore(
        _ child: TSWInspectorElement,
        _ reference: TSWInspectorElement?,
    ) { storage.insertBefore(child.storage, (reference).map { $0.storage }) }
    @objc(prepend:) public func prepend(_ child: TSWInspectorElement) { storage.prepend(child.storage) }
    @objc(removeChild:) public func removeChild(_ child: TSWInspectorElement) { storage.removeChild(child.storage) }
    @objc(remove) public func remove() { storage.remove() }
    @objc(setAttribute:value:) public func setAttribute(_ name: String, _ value: String) {
        storage.setAttribute(name, value)
    }
    @objc(getAttribute:) public func getAttribute(_ name: String) -> String? { storage.getAttribute(name) }
    @objc(querySelector:) public func querySelector(_ selector: String) -> TSWInspectorElement? {
        (storage.querySelector(selector)).map { TSWInspectorElement(storage: $0) }
    }
    @objc(querySelectorAll:) public func querySelectorAll(_ selector: String) -> [TSWInspectorElement] {
        (storage.querySelectorAll(selector)).map { TSWInspectorElement(storage: $0) }
    }
    @objc(dispatchEvent:) public func dispatchEvent(_ event: TSWInspectorEvent) { storage.dispatchEvent(event.storage) }
    @objc(click) public func click() { storage.click() }
}

@objc(TSWInspectorEvent)
@MainActor
public class TSWInspectorEvent: NSObject {
    var storage: ThreeHelpers.InspectorEvent
    init(storage: ThreeHelpers.InspectorEvent) {
        self.storage = storage
        super.init()
    }
    @objc public var type: String { storage.type }
    @objc public var value: Any? {
        get { storage.value }
        set { storage.value = newValue }
    }
    @objc public var target: TSWInspectorElement? {
        get { (storage.target).map { TSWInspectorElement(storage: $0) } }
        set { storage.target = (newValue).map { $0.storage } }
    }
    @objc public var currentTarget: TSWInspectorElement? {
        get { (storage.currentTarget).map { TSWInspectorElement(storage: $0) } }
        set { storage.currentTarget = (newValue).map { $0.storage } }
    }
    @objc public var clientX: Double {
        get { storage.clientX }
        set { storage.clientX = newValue }
    }
    @objc public var clientY: Double {
        get { storage.clientY }
        set { storage.clientY = newValue }
    }
    @objc public var pointerId: Int {
        get { storage.pointerId }
        set { storage.pointerId = newValue }
    }
    @objc public var deltaY: Double {
        get { storage.deltaY }
        set { storage.deltaY = newValue }
    }
    @objc public var pointerType: String {
        get { storage.pointerType }
        set { storage.pointerType = newValue }
    }
    @objc public var bubbles: Bool {
        get { storage.bubbles }
        set { storage.bubbles = newValue }
    }
    @objc public var isStopped: Bool {
        get { storage.isStopped }
        set { storage.isStopped = newValue }
    }
    @objc public var defaultPrevented: Bool {
        get { storage.defaultPrevented }
        set { storage.defaultPrevented = newValue }
    }
    @objc(initWithType:value:) public init(type: String, value: Any?) {
        storage = ThreeHelpers.InspectorEvent(type: type, value: value)
        super.init()
    }
    @objc(stopPropagation) public func stopPropagation() { storage.stopPropagation() }
    @objc(preventDefault) public func preventDefault() { storage.preventDefault() }
}

@objc(TSWInspectorExtension)
@MainActor
public class TSWInspectorExtension: NSObject {
    var storage: ThreeHelpers.InspectorExtension
    init(storage: ThreeHelpers.InspectorExtension) {
        self.storage = storage
        super.init()
    }
    @objc public var name: String { storage.name }
    @objc public var url: String {
        get { storage.url }
        set { storage.url = newValue }
    }
    @objc public var active: Bool {
        get { storage.active }
        set { storage.active = newValue }
    }
    @objc public var loaded: Bool {
        get { storage.loaded }
        set { storage.loaded = newValue }
    }
    @objc public var tab: TSWExtension? {
        get { (storage.tab).map { TSWExtension(storage: $0) } }
        set { storage.tab = (newValue).map { $0.storage } }
    }
    @objc public var ui: TSWParameterEditor? {
        get { (storage.ui).map { TSWParameterEditor(storage: $0) } }
        set { storage.ui = (newValue).map { $0.storage } }
    }
    @objc public var factory: (() -> TSWExtension)? {
        get {
            (storage.factory).map {
                (({ (callback: @escaping () -> ThreeHelpers.Extension) in { () in TSWExtension(storage: callback()) } }))(
                    $0
                )
            }
        }
        set {
            storage.factory = (newValue).map {
                (({ (callback: @escaping () -> TSWExtension) in { () in callback().storage } }))($0)
            }
        }
    }
    @objc(initWithName:url:factory:) public init(name: String, url: String, factory: (() -> TSWExtension)?) {
        storage = ThreeHelpers.InspectorExtension(
            name: name,
            url: url,
            factory: (factory).map {
                (({ (callback: @escaping () -> TSWExtension) in { () in callback().storage } }))($0)
            },
        )
        super.init()
    }
}

@objc(TSWInspectorExtensionDescriptor)
@MainActor
public class TSWInspectorExtensionDescriptor: NSObject {
    var storage: ThreeHelpers.InspectorExtensionDescriptor
    init(storage: ThreeHelpers.InspectorExtensionDescriptor) {
        self.storage = storage
        super.init()
    }
    @objc public var name: String { storage.name }
    @objc public var url: String { storage.url }
    @objc(initWithName:url:) public init(name: String, url: String) {
        storage = ThreeHelpers.InspectorExtensionDescriptor(name: name, url: url)
        super.init()
    }
}

@objc(TSWInspectorFrame)
@MainActor
public class TSWInspectorFrame: NSObject {
    var storage: ThreeHelpers.InspectorFrame
    init(storage: ThreeHelpers.InspectorFrame) {
        self.storage = storage
        super.init()
    }
    @objc public var frameId: Int { storage.frameId }
    @objc public var resolvedCompute: Bool {
        get { storage.resolvedCompute }
        set { storage.resolvedCompute = newValue }
    }
    @objc public var resolvedRender: Bool {
        get { storage.resolvedRender }
        set { storage.resolvedRender = newValue }
    }
    @objc public var deltaTime: Double {
        get { storage.deltaTime }
        set { storage.deltaTime = newValue }
    }
    @objc public var startTime: Double { storage.startTime }
    @objc public var finishTime: Double {
        get { storage.finishTime }
        set { storage.finishTime = newValue }
    }
    @objc public var miscellaneous: Double {
        get { storage.miscellaneous }
        set { storage.miscellaneous = newValue }
    }
    @objc public var renders: [TSWRenderStats] {
        get { (storage.renders).map { TSWRenderStats(storage: $0) } }
        set { storage.renders = (newValue).map { $0.storage } }
    }
    @objc public var computes: [TSWComputeStats] {
        get { (storage.computes).map { TSWComputeStats(storage: $0) } }
        set { storage.computes = (newValue).map { $0.storage } }
    }
    @objc public var cpu: Double {
        get { storage.cpu }
        set { storage.cpu = newValue }
    }
    @objc public var gpu: Double {
        get { storage.gpu }
        set { storage.gpu = newValue }
    }
    @objc public var total: Double {
        get { storage.total }
        set { storage.total = newValue }
    }
    @objc(initWithFrameId:startTime:) public init(frameId: Int, startTime: Double) {
        storage = ThreeHelpers.InspectorFrame(frameId: frameId, startTime: startTime)
        super.init()
    }
}

@objc(TSWInspectorInfoIcon)
@MainActor
public class TSWInspectorInfoIcon: NSObject {
    var storage: ThreeHelpers.InspectorInfoIcon
    init(storage: ThreeHelpers.InspectorInfoIcon) {
        self.storage = storage
        super.init()
    }
    @objc public var tooltipText: String { storage.tooltipText }
    @objc public var isTooltipVisible: Bool { storage.isTooltipVisible }
    @objc public var isClickedOpen: Bool { storage.isClickedOpen }
    @objc public var tooltip: TSWInspectorElement? { (storage.tooltip).map { TSWInspectorElement(storage: $0) } }
    @objc public var tooltipLeft: Double { storage.tooltipLeft }
    @objc public var tooltipTop: Double { storage.tooltipTop }
    @objc public var parentSpan: TSWInspectorValueSpan? {
        get { (storage.parentSpan).map { TSWInspectorValueSpan(storage: $0) } }
        set { storage.parentSpan = (newValue).map { $0.storage } }
    }
    @objc public var viewportWidth: Double {
        get { storage.viewportWidth }
        set { storage.viewportWidth = newValue }
    }
    @objc(initWithTooltipText:) public init(tooltipText: String) {
        storage = ThreeHelpers.InspectorInfoIcon(tooltipText: tooltipText)
        super.init()
    }
    @objc(tooltipHTMLFrom:) public static func tooltipHTML(from text: String) -> String {
        ThreeHelpers.InspectorInfoIcon.tooltipHTML(from: text)
    }
    @objc(showTooltip) public func showTooltip() { storage.showTooltip() }
    @objc(hideTooltip) public func hideTooltip() { storage.hideTooltip() }
    @objc(toggleClicked) public func toggleClicked() { storage.toggleClicked() }
    @objc(handlePointerDownOutside) public func handlePointerDownOutside() { storage.handlePointerDownOutside() }
}

@objc(TSWInspectorMemoryInfo)
@MainActor
public class TSWInspectorMemoryInfo: NSObject {
    var storage: ThreeHelpers.InspectorMemoryInfo
    init(storage: ThreeHelpers.InspectorMemoryInfo) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorMemoryInfo()
        super.init()
    }
    @objc public var total: Double {
        get { storage.total }
        set { storage.total = newValue }
    }
    @objc public var attributes: Int {
        get { storage.attributes }
        set { storage.attributes = newValue }
    }
    @objc public var attributesSize: Double {
        get { storage.attributesSize }
        set { storage.attributesSize = newValue }
    }
    @objc public var geometries: Int {
        get { storage.geometries }
        set { storage.geometries = newValue }
    }
    @objc public var indexAttributes: Int {
        get { storage.indexAttributes }
        set { storage.indexAttributes = newValue }
    }
    @objc public var indexAttributesSize: Double {
        get { storage.indexAttributesSize }
        set { storage.indexAttributesSize = newValue }
    }
    @objc public var indirectStorageAttributes: Int {
        get { storage.indirectStorageAttributes }
        set { storage.indirectStorageAttributes = newValue }
    }
    @objc public var indirectStorageAttributesSize: Double {
        get { storage.indirectStorageAttributesSize }
        set { storage.indirectStorageAttributesSize = newValue }
    }
    @objc public var programs: Int {
        get { storage.programs }
        set { storage.programs = newValue }
    }
    @objc public var programsSize: Double {
        get { storage.programsSize }
        set { storage.programsSize = newValue }
    }
    @objc public var readbackBuffers: Int {
        get { storage.readbackBuffers }
        set { storage.readbackBuffers = newValue }
    }
    @objc public var readbackBuffersSize: Double {
        get { storage.readbackBuffersSize }
        set { storage.readbackBuffersSize = newValue }
    }
    @objc public var renderTargets: Int {
        get { storage.renderTargets }
        set { storage.renderTargets = newValue }
    }
    @objc public var storageAttributes: Int {
        get { storage.storageAttributes }
        set { storage.storageAttributes = newValue }
    }
    @objc public var storageAttributesSize: Double {
        get { storage.storageAttributesSize }
        set { storage.storageAttributesSize = newValue }
    }
    @objc public var textures: Int {
        get { storage.textures }
        set { storage.textures = newValue }
    }
    @objc public var texturesSize: Double {
        get { storage.texturesSize }
        set { storage.texturesSize = newValue }
    }
    @objc public var uniformBuffers: Int {
        get { storage.uniformBuffers }
        set { storage.uniformBuffers = newValue }
    }
    @objc public var uniformBuffersSize: Double {
        get { storage.uniformBuffersSize }
        set { storage.uniformBuffersSize = newValue }
    }
    @objc(
        initWithTotal:
        attributes:
        attributesSize:
        geometries:
        indexAttributes:
        indexAttributesSize:
        indirectStorageAttributes:
        indirectStorageAttributesSize:
        programs:
        programsSize:
        readbackBuffers:
        readbackBuffersSize:
        renderTargets:
        storageAttributes:
        storageAttributesSize:
        textures:
        texturesSize:
        uniformBuffers:
        uniformBuffersSize:
    ) public init(
        total: Double,
        attributes: Int,
        attributesSize: Double,
        geometries: Int,
        indexAttributes: Int,
        indexAttributesSize: Double,
        indirectStorageAttributes: Int,
        indirectStorageAttributesSize: Double,
        programs: Int,
        programsSize: Double,
        readbackBuffers: Int,
        readbackBuffersSize: Double,
        renderTargets: Int,
        storageAttributes: Int,
        storageAttributesSize: Double,
        textures: Int,
        texturesSize: Double,
        uniformBuffers: Int,
        uniformBuffersSize: Double,
    ) {
        storage = ThreeHelpers.InspectorMemoryInfo(
            total: total,
            attributes: attributes,
            attributesSize: attributesSize,
            geometries: geometries,
            indexAttributes: indexAttributes,
            indexAttributesSize: indexAttributesSize,
            indirectStorageAttributes: indirectStorageAttributes,
            indirectStorageAttributesSize: indirectStorageAttributesSize,
            programs: programs,
            programsSize: programsSize,
            readbackBuffers: readbackBuffers,
            readbackBuffersSize: readbackBuffersSize,
            renderTargets: renderTargets,
            storageAttributes: storageAttributes,
            storageAttributesSize: storageAttributesSize,
            textures: textures,
            texturesSize: texturesSize,
            uniformBuffers: uniformBuffers,
            uniformBuffersSize: uniformBuffersSize,
        )
        super.init()
    }
}

@objc(TSWInspectorNodeFrame)
@MainActor
public class TSWInspectorNodeFrame: NSObject {
    var storage: ThreeHelpers.InspectorNodeFrame
    init(storage: ThreeHelpers.InspectorNodeFrame) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorNodeFrame()
        super.init()
    }
    @objc public var frameId: Int {
        get { storage.frameId }
        set { storage.frameId = newValue }
    }
    @objc public var deltaTime: Double {
        get { storage.deltaTime }
        set { storage.deltaTime = newValue }
    }
    @objc(initWithFrameId:deltaTime:) public init(frameId: Int, deltaTime: Double) {
        storage = ThreeHelpers.InspectorNodeFrame(frameId: frameId, deltaTime: deltaTime)
        super.init()
    }
}

@objc(TSWInspectorOptions)
@MainActor
public class TSWInspectorOptions: NSObject {
    var storage: ThreeHelpers.InspectorOptions
    init(storage: ThreeHelpers.InspectorOptions) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorOptions()
        super.init()
    }
    @objc public var nonce: String? {
        get { storage.nonce }
        set { storage.nonce = newValue }
    }
    @objc(initWithNonce:) public init(nonce: String?) {
        storage = ThreeHelpers.InspectorOptions(nonce: nonce)
        super.init()
    }
}

@objc(TSWInspectorRendererSource)
@MainActor
public class TSWInspectorRendererSource: NSObject {
    var storage: ThreeHelpers.InspectorRendererSource
    init(storage: ThreeHelpers.InspectorRendererSource) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorRendererSource()
        super.init()
    }
    @objc public var rendererName: String {
        get { storage.rendererName }
        set { storage.rendererName = newValue }
    }
    @objc public var backendName: String {
        get { storage.backendName }
        set { storage.backendName = newValue }
    }
    @objc public var domElement: TSWInspectorElement? {
        get { (storage.domElement).map { TSWInspectorElement(storage: $0) } }
        set { storage.domElement = (newValue).map { $0.storage } }
    }
    @objc public var nodeFrame: TSWInspectorNodeFrame {
        get { TSWInspectorNodeFrame(storage: storage.nodeFrame) }
        set { storage.nodeFrame = newValue.storage }
    }
    @objc public var hasTimestampQueryFeature: Bool {
        get { storage.hasTimestampQueryFeature }
        set { storage.hasTimestampQueryFeature = newValue }
    }
    @objc public var hasTimestamp: Bool {
        get { storage.hasTimestamp }
        set { storage.hasTimestamp = newValue }
    }
    @objc public var trackTimestamp: Bool {
        get { storage.trackTimestamp }
        set { storage.trackTimestamp = newValue }
    }
    @objc public var memoryInfo: TSWInspectorMemoryInfo {
        get { TSWInspectorMemoryInfo(storage: storage.memoryInfo) }
        set { storage.memoryInfo = newValue.storage }
    }
    @objc public var initializedProvider: (() -> Bool)? {
        get {
            (storage.initializedProvider).map { (({ (callback: @escaping () -> Bool) in { () in callback() } }))($0) }
        }
        set {
            storage.initializedProvider = (newValue).map {
                (({ (callback: @escaping () -> Bool) in { () in callback() } }))($0)
            }
        }
    }
    @objc public var timestampFramesProvider: ((TSWInspectorTimestampQuery) -> [Int])? {
        get {
            (storage.timestampFramesProvider).map {
                (({ (callback: @escaping (ThreeHelpers.InspectorTimestampQuery) -> [Int]) in
                    { (a0: TSWInspectorTimestampQuery) in callback(a0.storage) }
                }))($0)
            }
        }
        set {
            storage.timestampFramesProvider = (newValue).map {
                (({ (callback: @escaping (TSWInspectorTimestampQuery) -> [Int]) in
                    { (a0: ThreeHelpers.InspectorTimestampQuery) in callback(TSWInspectorTimestampQuery(storage: a0)) }
                }))($0)
            }
        }
    }
    @objc public var timestampQueryProvider: ((String) -> Bool)? {
        get {
            (storage.timestampQueryProvider).map {
                (({ (callback: @escaping (String) -> Bool) in { (a0: String) in callback(a0) } }))($0)
            }
        }
        set {
            storage.timestampQueryProvider = (newValue).map {
                (({ (callback: @escaping (String) -> Bool) in { (a0: String) in callback(a0) } }))($0)
            }
        }
    }
    @objc public var timestampValueProvider: ((String) -> Double)? {
        get {
            (storage.timestampValueProvider).map {
                (({ (callback: @escaping (String) -> Double) in { (a0: String) in callback(a0) } }))($0)
            }
        }
        set {
            storage.timestampValueProvider = (newValue).map {
                (({ (callback: @escaping (String) -> Double) in { (a0: String) in callback(a0) } }))($0)
            }
        }
    }
    @objc public var renderTargetProvider: (() -> AnyObject?)? {
        get {
            (storage.renderTargetProvider).map {
                (({ (callback: @escaping () -> AnyObject?) in { () in callback() } }))($0)
            }
        }
        set {
            storage.renderTargetProvider = (newValue).map {
                (({ (callback: @escaping () -> AnyObject?) in { () in callback() } }))($0)
            }
        }
    }
    @objc public var overdrawRenderHandler: ((TSWScene, TSWCamera) -> Void)? {
        get {
            (storage.overdrawRenderHandler).map {
                (({ (callback: @escaping (Scene, Camera) -> Void) in
                    { (a0: TSWScene, a1: TSWCamera) in callback((a0.object as! Scene), (a1.object as! Camera)) }
                }))($0)
            }
        }
        set {
            storage.overdrawRenderHandler = (newValue).map {
                (({ (callback: @escaping (TSWScene, TSWCamera) -> Void) in
                    { (a0: Scene, a1: Camera) in callback(TSWScene(scene: a0), TSWCamera(camera: a1)) }
                }))($0)
            }
        }
    }
    @objc(hasInitialized) public func hasInitialized() -> Bool { storage.hasInitialized() }
    @objc(getTimestampFrames:) public func getTimestampFrames(_ query: TSWInspectorTimestampQuery) -> [Int] {
        storage.getTimestampFrames(query.storage)
    }
    @objc(hasTimestampQuery:) public func hasTimestampQuery(_ uid: String) -> Bool { storage.hasTimestampQuery(uid) }
    @objc(getTimestamp:) public func getTimestamp(_ uid: String) -> Double { storage.getTimestamp(uid) }
    @objc(getRenderTarget) public func getRenderTarget() -> AnyObject? { storage.getRenderTarget() }
    @objc(performOverdrawScene:camera:) public func performOverdraw(scene: TSWScene, camera: TSWCamera) {
        storage.performOverdraw(scene: (scene.object as! Scene), camera: (camera.object as! Camera))
    }
}

@objc(TSWInspectorStackTrace)
@MainActor
public class TSWInspectorStackTrace: NSObject {
    var storage: ThreeHelpers.InspectorStackTrace
    init(storage: ThreeHelpers.InspectorStackTrace) {
        self.storage = storage
        super.init()
    }
    @objc public var isStackTrace: Bool { storage.isStackTrace }
    @objc public var frames: [String] { storage.frames }
    @objc(initWithFrames:) public init(frames: [String]) {
        storage = ThreeHelpers.InspectorStackTrace(frames: frames)
        super.init()
    }
    @objc(initWithText:) public init(_ text: String) {
        storage = ThreeHelpers.InspectorStackTrace(text)
        super.init()
    }
    @objc(getError:) public func getError(_ message: String) -> String { storage.getError(message) }
}

@objc(TSWInspectorStatsContainer)
@MainActor
public class TSWInspectorStatsContainer: NSObject {
    var storage: ThreeHelpers.InspectorStatsContainer
    init(storage: ThreeHelpers.InspectorStatsContainer) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorStatsContainer()
        super.init()
    }
    @objc public var children: [TSWObjectStats] {
        get { (storage.children).map { TSWObjectStats(storage: $0) } }
        set { storage.children = (newValue).map { $0.storage } }
    }
}

@objc(TSWInspectorStatsData)
@MainActor
public class TSWInspectorStatsData: NSObject {
    var storage: ThreeHelpers.InspectorStatsData
    init(storage: ThreeHelpers.InspectorStatsData) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorStatsData()
        super.init()
    }
    @objc public var cpu: Double {
        get { storage.cpu }
        set { storage.cpu = newValue }
    }
    @objc public var gpu: Double {
        get { storage.gpu }
        set { storage.gpu = newValue }
    }
    @objc public var total: Double {
        get { storage.total }
        set { storage.total = newValue }
    }
    @objc public var initialized: Bool {
        get { storage.initialized }
        set { storage.initialized = newValue }
    }
    @objc public var stats: [TSWObjectStats] {
        get { (storage.stats).map { TSWObjectStats(storage: $0) } }
        set { storage.stats = (newValue).map { $0.storage } }
    }
    @objc public var item: TSWItem? {
        get { (storage.item).map { TSWItem(storage: $0) } }
        set { storage.item = (newValue).map { $0.storage } }
    }
}

@objc(TSWInspectorStyleDeclaration)
@MainActor
public class TSWInspectorStyleDeclaration: NSObject {
    var storage: ThreeHelpers.InspectorStyleDeclaration
    init(storage: ThreeHelpers.InspectorStyleDeclaration) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorStyleDeclaration()
        super.init()
    }
    @objc public var properties: [String: String] {
        get { storage.properties }
        set { storage.properties = newValue }
    }
    @objc public var display: String {
        get { storage.display }
        set { storage.display = newValue }
    }
    @objc public var width: String {
        get { storage.width }
        set { storage.width = newValue }
    }
    @objc public var height: String {
        get { storage.height }
        set { storage.height = newValue }
    }
    @objc public var minWidth: String {
        get { storage.minWidth }
        set { storage.minWidth = newValue }
    }
    @objc public var minHeight: String {
        get { storage.minHeight }
        set { storage.minHeight = newValue }
    }
    @objc public var maxWidth: String {
        get { storage.maxWidth }
        set { storage.maxWidth = newValue }
    }
    @objc public var maxHeight: String {
        get { storage.maxHeight }
        set { storage.maxHeight = newValue }
    }
    @objc public var left: String {
        get { storage.left }
        set { storage.left = newValue }
    }
    @objc public var top: String {
        get { storage.top }
        set { storage.top = newValue }
    }
    @objc public var right: String {
        get { storage.right }
        set { storage.right = newValue }
    }
    @objc public var bottom: String {
        get { storage.bottom }
        set { storage.bottom = newValue }
    }
    @objc public var padding: String {
        get { storage.padding }
        set { storage.padding = newValue }
    }
    @objc public var cursor: String {
        get { storage.cursor }
        set { storage.cursor = newValue }
    }
    @objc public var opacity: String {
        get { storage.opacity }
        set { storage.opacity = newValue }
    }
    @objc public var transform: String {
        get { storage.transform }
        set { storage.transform = newValue }
    }
    @objc public var transition: String {
        get { storage.transition }
        set { storage.transition = newValue }
    }
    @objc public var outline: String {
        get { storage.outline }
        set { storage.outline = newValue }
    }
    @objc public var pointerEvents: String {
        get { storage.pointerEvents }
        set { storage.pointerEvents = newValue }
    }
    @objc public var backgroundColor: String {
        get { storage.backgroundColor }
        set { storage.backgroundColor = newValue }
    }
    @objc public var flexBasis: String {
        get { storage.flexBasis }
        set { storage.flexBasis = newValue }
    }
    @objc public var flexShrink: String {
        get { storage.flexShrink }
        set { storage.flexShrink = newValue }
    }
    @objc public var gridColumn: String {
        get { storage.gridColumn }
        set { storage.gridColumn = newValue }
    }
    @objc public var zIndex: String {
        get { storage.zIndex }
        set { storage.zIndex = newValue }
    }
    @objc(setProperty:value:) public func setProperty(_ name: String, _ value: String) {
        storage.setProperty(name, value)
    }
    @objc(getPropertyValue:) public func getPropertyValue(_ name: String) -> String { storage.getPropertyValue(name) }
    @objc(removeProperty:) public func removeProperty(_ name: String) { storage.removeProperty(name) }
}

@objc(TSWInspectorTabBase)
@MainActor
public class TSWInspectorTabBase: NSObject {
    var storage: ThreeHelpers.InspectorTabBase
    init(storage: ThreeHelpers.InspectorTabBase) {
        self.storage = storage
        super.init()
    }
    @objc public var tab: TSWTab { TSWTab(storage: storage.tab) }
    @objc public var title: String { storage.title }
    @objc public var id: String { storage.id }
    @objc public var button: TSWInspectorElement { TSWInspectorElement(storage: storage.button) }
    @objc public var content: TSWInspectorElement { TSWInspectorElement(storage: storage.content) }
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
    @objc public var isDetached: Bool {
        get { storage.isDetached }
        set { storage.isDetached = newValue }
    }
    @objc public var builtinButton: TSWInspectorElement? {
        get { (storage.builtinButton).map { TSWInspectorElement(storage: $0) } }
        set { storage.builtinButton = (newValue).map { $0.storage } }
    }
    @objc public var miniContent: TSWInspectorElement? {
        get { (storage.miniContent).map { TSWInspectorElement(storage: $0) } }
        set { storage.miniContent = (newValue).map { $0.storage } }
    }
    @objc public var originalIndex: NSNumber? {
        get { (storage.originalIndex).map { NSNumber(value: $0) } }
        set { storage.originalIndex = (newValue).map { $0.intValue } }
    }
    @objc public var isActive: Bool {
        get { storage.isActive }
        set { storage.isActive = newValue }
    }
    @objc public var profiler: TSWProfiler? { (storage.profiler).map { TSWProfiler(storage: $0) } }
    @objc public var inspector: AnyObject? { storage.inspector }
    @objc(initWithTitle:options:) public init(_ title: String, options: TSWTabOptions) {
        storage = ThreeHelpers.InspectorTabBase(title, options: options.storage)
        super.init()
    }
    @objc(initializeInspector:) public func initialize(inspector: TSWInspector) {
        storage.initialize(inspector: inspector.storage)
    }
    @objc(updateInspector:) public func update(inspector: TSWInspector) { storage.update(inspector: inspector.storage) }
    @objc(setActive:) public func setActive(_ isActive: Bool) { storage.setActive(isActive) }
    @objc(show) public func show() { storage.show() }
    @objc(hide) public func hide() { storage.hide() }
    @objc(showBuiltin) public func showBuiltin() { storage.showBuiltin() }
    @objc(hideBuiltin) public func hideBuiltin() { storage.hideBuiltin() }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWInspectorTimestampQuery)
@MainActor
public class TSWInspectorTimestampQuery: NSObject {
    var storage: ThreeHelpers.InspectorTimestampQuery
    init(storage: ThreeHelpers.InspectorTimestampQuery) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .compute
        super.init()
    }
    @objc public static var compute: TSWInspectorTimestampQuery { TSWInspectorTimestampQuery(storage: .compute) }
    @objc public static var render: TSWInspectorTimestampQuery { TSWInspectorTimestampQuery(storage: .render) }
}

@objc(TSWInspectorValueSpan)
@MainActor
public class TSWInspectorValueSpan: NSObject {
    var storage: ThreeHelpers.InspectorValueSpan
    init(storage: ThreeHelpers.InspectorValueSpan) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.InspectorValueSpan()
        super.init()
    }
    @objc public var text: String? {
        get { storage.text }
        set { storage.text = newValue }
    }
}

@objc(TSWInspectorWindowEvents)
@MainActor
public class TSWInspectorWindowEvents: NSObject {
    public override init() { super.init() }
    @objc(notifyResize) public static func notifyResize() { ThreeHelpers.InspectorWindowEvents.notifyResize() }
}

@objc(TSWInstancedMeshGenerator)
@MainActor
public class TSWInstancedMeshGenerator: NSObject {
    var storage: ThreeHelpers.InstancedMeshGenerator
    init(storage: ThreeHelpers.InstancedMeshGenerator) {
        self.storage = storage
        super.init()
    }
    @objc public var parameters: [String: Any] {
        get { storage.parameters }
        set { storage.parameters = newValue }
    }
    @objc public var geometry: TSWGeometry? {
        get { (storage.geometry).map { TSWGeometry(geometry: $0) } }
        set { storage.geometry = (newValue).map { $0.geometry } }
    }
    @objc public var material: TSWMaterial? {
        get { (storage.material).map { TSWMaterial(material: $0) } }
        set { storage.material = (newValue).map { $0.material } }
    }
    @objc public var mesh: TSWInstancedMesh? {
        get { (storage.mesh).map { tswWrapInstancedMesh($0) } }
        set { storage.mesh = (newValue).map { ($0.object as! InstancedMesh) } }
    }
    @objc(build:) public func build(_ placements: [TSWMatrix4]) -> TSWInstancedMesh {
        tswWrapInstancedMesh(storage.build((placements).map { $0.value }))
    }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWItem)
@MainActor
public class TSWItem: NSObject {
    var storage: ThreeHelpers.Item
    init(storage: ThreeHelpers.Item) {
        self.storage = storage
        super.init()
    }
    @objc public var children: [TSWItem] {
        get { (storage.children).map { TSWItem(storage: $0) } }
        set { storage.children = (newValue).map { $0.storage } }
    }
    @objc public var isOpen: Bool {
        get { storage.isOpen }
        set { storage.isOpen = newValue }
    }
    @objc public var isCollapsible: Bool {
        get { storage.isCollapsible }
        set { storage.isCollapsible = newValue }
    }
    @objc public var childrenContainer: TSWInspectorElement? {
        (storage.childrenContainer).map { TSWInspectorElement(storage: $0) }
    }
    @objc public var parent: AnyObject? {
        get { storage.parent }
        set { storage.parent = newValue }
    }
    @objc public var domElement: TSWInspectorElement { TSWInspectorElement(storage: storage.domElement) }
    @objc public var itemRow: TSWInspectorElement { TSWInspectorElement(storage: storage.itemRow) }
    @objc public var userData: [String: Any] {
        get { storage.userData }
        set { storage.userData = newValue }
    }
    @objc public var isHidden: Bool {
        get { storage.isHidden }
        set { storage.isHidden = newValue }
    }
    @objc(onItemClick:) public func onItemClick(_ event: TSWInspectorEvent?) {
        storage.onItemClick((event).map { $0.storage })
    }
    @objc(add:at:) @discardableResult public func add(_ item: TSWItem, at index: NSNumber?) -> TSWItem {
        storage.add(item.storage, at: (index).map { $0.intValue })
        return self
    }
    @objc(remove:) @discardableResult public func remove(_ item: TSWItem) -> TSWItem {
        storage.remove(item.storage)
        return self
    }
    @objc(updateToggler) public func updateToggler() { storage.updateToggler() }
    @objc(setCollapsible:) @discardableResult public func setCollapsible(_ collapsible: Bool) -> TSWItem {
        storage.setCollapsible(collapsible)
        return self
    }
    @objc(toggle) @discardableResult public func toggle() -> TSWItem {
        storage.toggle()
        return self
    }
    @objc(close) @discardableResult public func close() -> TSWItem {
        storage.close()
        return self
    }
    @objc(show) @discardableResult public func show() -> TSWItem {
        storage.show()
        return self
    }
    @objc(hide) @discardableResult public func hide() -> TSWItem {
        storage.hide()
        return self
    }
    @objc(setValue:value:) @discardableResult public func setValue(_ index: Int, _ value: Any?) -> TSWItem {
        storage.setValue(index, value)
        return self
    }
    @objc(getValue:) public func getValue(_ index: Int) -> Any? { storage.getValue(index) }
}

@objc(TSWLUT3DStyle)
@MainActor
public class TSWLUT3DStyle: NSObject {
    public override init() { super.init() }
    @objc public static var isInitialized: Bool { ThreeHelpers.LUT3DStyle.isInitialized }
    @objc public static var nonce: String? { ThreeHelpers.LUT3DStyle.nonce }
    @objc public static var cssText: String { ThreeHelpers.LUT3DStyle.cssText }
    @objc(initializeNonce:) public static func initialize(nonce: String?) {
        ThreeHelpers.LUT3DStyle.initialize(nonce: nonce)
    }
}

@objc(TSWLightProbeGeneratorError)
@MainActor
public class TSWLightProbeGeneratorError: NSObject {
    var storage: ThreeHelpers.LightProbeGeneratorError
    init(storage: ThreeHelpers.LightProbeGeneratorError) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .invalidCubeTexture
        super.init()
    }
    @objc public static var invalidCubeTexture: TSWLightProbeGeneratorError {
        TSWLightProbeGeneratorError(storage: .invalidCubeTexture)
    }
    @objc public var localizedDescription: String { storage.localizedDescription }
}

@objc(TSWLightProbeGridWebGLError)
@MainActor
public class TSWLightProbeGridWebGLError: NSObject {
    var storage: ThreeHelpers.LightProbeGridWebGLError
    init(storage: ThreeHelpers.LightProbeGridWebGLError) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = .invalidProbeRange
        super.init()
    }
    @objc public static var invalidProbeRange: TSWLightProbeGridWebGLError {
        TSWLightProbeGridWebGLError(storage: .invalidProbeRange)
    }
    @objc public static var invalidPassCount: TSWLightProbeGridWebGLError {
        TSWLightProbeGridWebGLError(storage: .invalidPassCount)
    }
    @objc public static var rangedBounce: TSWLightProbeGridWebGLError {
        TSWLightProbeGridWebGLError(storage: .rangedBounce)
    }
    @objc public static var indirectPassStart: TSWLightProbeGridWebGLError {
        TSWLightProbeGridWebGLError(storage: .indirectPassStart)
    }
    @objc public static var renderFailed: TSWLightProbeGridWebGLError {
        TSWLightProbeGridWebGLError(storage: .renderFailed)
    }
    @objc public var localizedDescription: String { storage.localizedDescription }
}

@objc(TSWList)
@MainActor
public class TSWList: NSObject {
    var storage: ThreeHelpers.List
    init(storage: ThreeHelpers.List) {
        self.storage = storage
        super.init()
    }
    @objc public var headers: [String] { storage.headers }
    @objc public var children: [TSWItem] {
        get { (storage.children).map { TSWItem(storage: $0) } }
        set { storage.children = (newValue).map { $0.storage } }
    }
    @objc public var domElement: TSWInspectorElement { TSWInspectorElement(storage: storage.domElement) }
    @objc public var id: String { storage.id }
    @objc public var headerRow: TSWInspectorElement { TSWInspectorElement(storage: storage.headerRow) }
    @objc public var gridTemplate: String? { storage.gridTemplate }
    @objc public var viewMode: String { storage.viewMode }
    @objc(setGridStyle:) public func setGridStyle(_ gridTemplate: String) { storage.setGridStyle(gridTemplate) }
    @objc(setViewMode2:) public func setViewMode(_ mode: String) { storage.setViewMode(mode) }
    @objc(add:) @discardableResult public func add(_ item: TSWItem) -> TSWList {
        storage.add(item.storage)
        return self
    }
    @objc(remove:) @discardableResult public func remove(_ item: TSWItem) -> TSWList {
        storage.remove(item.storage)
        return self
    }
}

@objc(TSWMemory)
@MainActor
public class TSWMemory: NSObject {
    var storage: ThreeHelpers.Memory
    init(storage: ThreeHelpers.Memory) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.Memory()
        super.init()
    }
    @objc public var graph: TSWGraph { TSWGraph(storage: storage.graph) }
    @objc public var memoryStats: TSWItem { TSWItem(storage: storage.memoryStats) }
    @objc public var attributes: TSWItem { TSWItem(storage: storage.attributes) }
    @objc public var geometries: TSWItem { TSWItem(storage: storage.geometries) }
    @objc public var indexAttributes: TSWItem { TSWItem(storage: storage.indexAttributes) }
    @objc public var indirectStorageAttributes: TSWItem { TSWItem(storage: storage.indirectStorageAttributes) }
    @objc public var programs: TSWItem { TSWItem(storage: storage.programs) }
    @objc public var readbackBuffers: TSWItem { TSWItem(storage: storage.readbackBuffers) }
    @objc public var renderTargets: TSWItem { TSWItem(storage: storage.renderTargets) }
    @objc public var storageAttributes: TSWItem { TSWItem(storage: storage.storageAttributes) }
    @objc public var textures: TSWItem { TSWItem(storage: storage.textures) }
    @objc public var uniformBuffers: TSWItem { TSWItem(storage: storage.uniformBuffers) }
    @objc(initWithOptions:) public init(options: TSWTabOptions) {
        storage = ThreeHelpers.Memory(options: options.storage)
        super.init()
    }
    @objc(updateGraph:) public func updateGraph(_ inspector: TSWInspector) { storage.updateGraph(inspector.storage) }
    @objc(updateText:) public func updateText(_ inspector: TSWInspector) { storage.updateText(inspector.storage) }
}

@objc(TSWMeshletAttributeLayout)
@MainActor
public class TSWMeshletAttributeLayout: NSObject {
    var storage: ThreeHelpers.MeshletAttributeLayout
    init(storage: ThreeHelpers.MeshletAttributeLayout) {
        self.storage = storage
        super.init()
    }
    @objc public var offset: Int {
        get { storage.offset }
        set { storage.offset = newValue }
    }
    @objc public var itemSize: Int {
        get { storage.itemSize }
        set { storage.itemSize = newValue }
    }
    @objc(initWithOffset:itemSize:) public init(offset: Int, itemSize: Int) {
        storage = ThreeHelpers.MeshletAttributeLayout(offset: offset, itemSize: itemSize)
        super.init()
    }
}

@objc(TSWMeshletBatch)
@MainActor
public class TSWMeshletBatch: NSObject {
    var storage: ThreeHelpers.MeshletBatch
    init(storage: ThreeHelpers.MeshletBatch) {
        self.storage = storage
        super.init()
    }
    @objc public var clusters: TSWMeshletGeometryData { TSWMeshletGeometryData(value: storage.clusters) }
    @objc public var material: TSWMaterial { TSWMaterial(material: storage.material) }
    @objc public var materialVersion: Int { storage.materialVersion }
    @objc public var receiveShadow: Bool { storage.receiveShadow }
    @objc public var debug: Bool { storage.debug }
    @objc public var culling: TSWMeshletCulling? {
        get { (storage.culling).map { TSWMeshletCulling(storage: $0) } }
        set { storage.culling = (newValue).map { $0.storage } }
    }
    @objc public var occlusion: TSWMeshletOcclusion? {
        get { (storage.occlusion).map { TSWMeshletOcclusion(storage: $0) } }
        set { storage.occlusion = (newValue).map { $0.storage } }
    }
    @objc public var depthPrepass: Bool { storage.depthPrepass }
    @objc public var instanced: Bool { storage.instanced }
    @objc public var instanceColor: Bool { storage.instanceColor }
    @objc public var deformed: Bool { storage.deformed }
    @objc public var gpuTransform: Bool { storage.gpuTransform }
    @objc public var lodCount: Int { storage.lodCount }
    @objc public var queueBudget: Int { storage.queueBudget }
    @objc public var maxChunks: Int { storage.maxChunks }
    @objc public var cone: Bool { storage.cone }
    @objc public var added: Bool { storage.added }
    @objc public var shadow: Bool { storage.shadow }
    @objc public var capacity: Int { storage.capacity }
    @objc public var count: Int { storage.count }
    @objc public var instances: [TSWMeshletBatchInstance] {
        (storage.instances).map { TSWMeshletBatchInstance(storage: $0) }
    }
    @objc public var computeNodes: [String] {
        get { storage.computeNodes }
        set { storage.computeNodes = newValue }
    }
    @objc(initWithClusters:material:receiveShadow:capacity:culling:) public init(
        clusters: TSWMeshletGeometryData,
        material: TSWMaterial,
        receiveShadow: Bool,
        capacity: Int,
        culling: TSWMeshletCulling?,
    ) {
        storage = ThreeHelpers.MeshletBatch(
            clusters: clusters.value,
            material: material.material,
            receiveShadow: receiveShadow,
            capacity: capacity,
            culling: (culling).map { $0.storage },
        )
        super.init()
    }
    @objc(update:pipeline:upload:levels:) public func update(
        _ objects: [TSWObject3D],
        pipeline: TSWMeshletDrawingPipeline?,
        upload: Bool,
        levels: [Int]?,
    ) {
        storage.update(
            (objects).map { $0.object },
            pipeline: (pipeline).map { $0.storage },
            upload: upload,
            levels: levels,
        )
    }
    @objc(dispose) public func dispose() { storage.dispose() }
}

@objc(TSWMeshletBatchInstance)
@MainActor
public class TSWMeshletBatchInstance: NSObject {
    var storage: ThreeHelpers.MeshletBatchInstance
    init(storage: ThreeHelpers.MeshletBatchInstance) {
        self.storage = storage
        super.init()
    }
    @objc public var objectID: Int { storage.objectID }
    @objc public var instanceIndex: Int { storage.instanceIndex }
    @objc public var matrixWorld: TSWMatrix4 { TSWMatrix4(value: storage.matrixWorld) }
    @objc public var previousMatrixWorld: TSWMatrix4 { TSWMatrix4(value: storage.previousMatrixWorld) }
    @objc public var instanceColor: TSWColor? { (storage.instanceColor).map { TSWColor(value: $0) } }
    @objc public var frustumCulled: Bool { storage.frustumCulled }
    @objc public var requestedLevel: NSNumber? { (storage.requestedLevel).map { NSNumber(value: $0) } }
    @objc(initWithObjectID:instanceIndex:matrixWorld:previousMatrixWorld:instanceColor:frustumCulled:requestedLevel:)
    public init(
        objectID: Int,
        instanceIndex: Int,
        matrixWorld: TSWMatrix4,
        previousMatrixWorld: TSWMatrix4,
        instanceColor: TSWColor?,
        frustumCulled: Bool,
        requestedLevel: NSNumber?,
    ) {
        storage = ThreeHelpers.MeshletBatchInstance(
            objectID: objectID,
            instanceIndex: instanceIndex,
            matrixWorld: matrixWorld.value,
            previousMatrixWorld: previousMatrixWorld.value,
            instanceColor: (instanceColor).map { $0.value },
            frustumCulled: frustumCulled,
            requestedLevel: (requestedLevel).map { $0.intValue },
        )
        super.init()
    }
}

@objc(TSWMeshletCluster)
@MainActor
public class TSWMeshletCluster: NSObject {
    var storage: ThreeHelpers.MeshletCluster
    init(storage: ThreeHelpers.MeshletCluster) {
        self.storage = storage
        super.init()
    }
    @objc public var triangleStart: Int {
        get { storage.triangleStart }
        set { storage.triangleStart = newValue }
    }
    @objc public var triangleCount: Int {
        get { storage.triangleCount }
        set { storage.triangleCount = newValue }
    }
    @objc public var vertexIndices: [UInt32] {
        get { storage.vertexIndices }
        set { storage.vertexIndices = newValue }
    }
    @objc public var center: TSWVector3 {
        get { TSWVector3(value: storage.center) }
        set { storage.center = newValue.value }
    }
    @objc public var radius: CGFloat {
        get { storage.radius }
        set { storage.radius = newValue }
    }
    @objc public var coneAxis: TSWVector3 {
        get { TSWVector3(value: storage.coneAxis) }
        set { storage.coneAxis = newValue.value }
    }
    @objc public var coneCutoff: CGFloat {
        get { storage.coneCutoff }
        set { storage.coneCutoff = newValue }
    }
    @objc public var backfaceRatio: CGFloat {
        get { storage.backfaceRatio }
        set { storage.backfaceRatio = newValue }
    }
    @objc(initWithTriangleStart:triangleCount:vertexIndices:center:radius:coneAxis:coneCutoff:backfaceRatio:)
    public init(
        triangleStart: Int,
        triangleCount: Int,
        vertexIndices: [UInt32],
        center: TSWVector3,
        radius: CGFloat,
        coneAxis: TSWVector3,
        coneCutoff: CGFloat,
        backfaceRatio: CGFloat,
    ) {
        storage = ThreeHelpers.MeshletCluster(
            triangleStart: triangleStart,
            triangleCount: triangleCount,
            vertexIndices: vertexIndices,
            center: center.value,
            radius: radius,
            coneAxis: coneAxis.value,
            coneCutoff: coneCutoff,
            backfaceRatio: backfaceRatio,
        )
        super.init()
    }
}

@objc(TSWMeshletClusterSet)
@MainActor
public class TSWMeshletClusterSet: NSObject {
    var storage: ThreeHelpers.MeshletClusterSet
    init(storage: ThreeHelpers.MeshletClusterSet) {
        self.storage = storage
        super.init()
    }
    @objc public var positions: [TSWVector3] { (storage.positions).map { TSWVector3(value: $0) } }
    @objc public var normals: [TSWVector3] { (storage.normals).map { TSWVector3(value: $0) } }
    @objc public var levels: [TSWMeshletLevel] { (storage.levels).map { TSWMeshletLevel(storage: $0) } }
    @objc public var boundingBox: TSWBox3 { TSWBox3(value: storage.boundingBox) }
    @objc public var boundingSphere: TSWSphere { TSWSphere(value: storage.boundingSphere) }
    @objc public var clusters: [TSWMeshletCluster] { (storage.clusters).map { TSWMeshletCluster(storage: $0) } }
    @objc public var triangleCount: Int { storage.triangleCount }
    @objc public var lodCount: Int { storage.lodCount }
    @objc public var maxChunks: Int { storage.maxChunks }
}

@objc(TSWMeshletClusterizer)
@MainActor
public class TSWMeshletClusterizer: NSObject {
    public override init() { super.init() }
    @objc public static var meshletSize: Int { ThreeHelpers.MeshletClusterizer.meshletSize }
    @objc public static var maxMeshletVertices: Int { ThreeHelpers.MeshletClusterizer.maxMeshletVertices }
    @objc public static var maxLODs: Int { ThreeHelpers.MeshletClusterizer.maxLODs }
    @objc public static var lodRatios: [CGFloat] { ThreeHelpers.MeshletClusterizer.lodRatios }
}

@objc(TSWMeshletCulling)
@MainActor
public class TSWMeshletCulling: NSObject {
    var storage: ThreeHelpers.MeshletCulling
    init(storage: ThreeHelpers.MeshletCulling) {
        self.storage = storage
        super.init()
    }
    public override init() {
        storage = ThreeHelpers.MeshletCulling()
        super.init()
    }
    @objc public var capacity: TSWMeshletCullingCapacity {
        get { TSWMeshletCullingCapacity(storage: storage.capacity) }
        set { storage.capacity = newValue.storage }
    }
    @objc public var shadow: Bool {
        get { storage.shadow }
        set { storage.shadow = newValue }
    }
    @objc public var occlusion: TSWMeshletOcclusion? {
        get { (storage.occlusion).map { TSWMeshletOcclusion(storage: $0) } }
        set { storage.occlusion = (newValue).map { $0.storage } }
    }
    @objc public var batches: [TSWMeshletBatch] { (storage.batches).map { TSWMeshletBatch(storage: $0) } }
    @objc(initWithCapacity:shadow:occlusion:) public init(
        capacity: TSWMeshletCullingCapacity,
        shadow: Bool,
        occlusion: TSWMeshletOcclusion?,
    ) {
        storage = ThreeHelpers.MeshletCulling(
            capacity: capacity.storage,
            shadow: shadow,
            occlusion: (occlusion).map { $0.storage },
        )
        super.init()
    }
    @objc(add:) public func add(_ batch: TSWMeshletBatch) -> Bool { storage.add(batch.storage) }
    @objc(remove:) public func remove(_ batch: TSWMeshletBatch) { storage.remove(batch.storage) }
    @objc(dispose) public func dispose() { storage.dispose() }
}
