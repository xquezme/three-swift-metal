import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeNodes
import ThreeObjects

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

// MARK: - Options and helpers

/// Options for the inspector.
@ThreeMemberwiseInit
public struct InspectorOptions: Sendable, Equatable {
    /// The content security policy nonce.
    @ThreeInit(default: nil)
    public var nonce: String?
}

/// A captured stack trace attached to a console message.
public struct InspectorStackTrace: Sendable {
    /// Whether the value is a stack trace.
    public let isStackTrace = true
    /// The captured stack frames.
    public let frames: [String]

    /// Creates a stack trace from frame descriptions.
    public init(frames: [String] = []) {
        self.frames = frames
    }

    /// Creates a stack trace from raw stack text.
    public init(_ text: String = "") {
        let lines = text.split(separator: "\n").map { String($0) }
        self.frames = lines
    }

    /// Returns the error text for a message.
    public func getError(_ message: String) -> String {
        if frames.isEmpty { return "Error: \(message)" }
        return (["Error: \(message)"] + frames).joined(separator: "\n")
    }
}

/// Window resize notifications that inspector tabs observe.
@MainActor
public enum InspectorWindowEvents {
    private static var handlers: [UUID: (Event) -> Void] = [:]

    /// Registers a resize handler and returns its token.
    public static func addListener(_ handler: @escaping (Event) -> Void) -> UUID {
        let token = UUID()
        handlers[token] = handler
        return token
    }

    /// Removes a resize handler by token.
    public static func removeListener(_ token: UUID) {
        handlers.removeValue(forKey: token)
    }

    /// Notifies every registered handler that the window resized.
    public static func notifyResize() {
        for handler in handlers.values {
            handler(Event("resize"))
        }
    }
}

@MainActor
private func inspectorNow() -> Double {
    ProcessInfo.processInfo.systemUptime * 1000.0
}

private func inspectorCallID(from uid: String) -> String {
    if let range = uid.range(of: #":f\d+$"#, options: .regularExpression) {
        return String(uid[..<range.lowerBound])
    }
    return uid
}

private func formatNumber(_ value: Double) -> String {
    if value.isFinite, value == value.rounded() {
        return String(Int(value))
    }
    var text = String(format: "%.4f", value)
    while text.hasSuffix("0") {
        text.removeLast()
    }
    if text.hasSuffix(".") {
        text.removeLast()
    }
    return text
}

@MainActor
private func setTextContent(_ element: InspectorElement, _ text: String) {
    if element.textContent != text {
        element.textContent = text
    }
}

@MainActor
private func setItemCellText(_ item: Item, _ index: Int, _ text: String) {
    if index < item.data.count, let span = item.data[index] as? InspectorValueSpan {
        setText(span, text)
        item.setValue(index, span)
    } else {
        item.setValue(index, text)
    }
}

private func inspectorFormatFixed(_ value: Double, _ digits: Int = 2) -> String {
    String(format: "%.\(digits)f", value)
}

private func inspectorValuesEqual(_ lhs: Any?, _ rhs: Any?) -> Bool {
    if lhs == nil, rhs == nil { return true }
    guard let lhs, let rhs else { return false }
    if let a = lhs as? Double, let b = rhs as? Double { return a == b }
    if let a = lhs as? CGFloat, let b = rhs as? CGFloat { return a == b }
    if let a = lhs as? Int, let b = rhs as? Int { return a == b }
    if let a = lhs as? Bool, let b = rhs as? Bool { return a == b }
    if let a = lhs as? String, let b = rhs as? String { return a == b }
    return String(describing: lhs) == String(describing: rhs)
}

private func inspectorDevicePixelRatio() -> Double {
    #if os(macOS)
        return Double(NSScreen.main?.backingScaleFactor ?? 1)
    #elseif os(iOS)
        return Double(UIScreen.main.scale)
    #else
        return 1
    #endif
}

private func inspectorParsePixels(_ value: String?) -> Double? {
    guard let value else { return nil }
    let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasSuffix("px") {
        return Double(trimmed.dropLast(2))
    }
    return Double(trimmed)
}

private func inspectorCopyToClipboard(_ text: String) {
    #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    #elseif os(iOS)
        UIPasteboard.general.string = text
    #endif
}

private func parameterLabel(_ keyPath: AnyKeyPath) -> String {
    let description = String(describing: keyPath)
    if let dot = description.lastIndex(of: ".") {
        return String(description[description.index(after: dot)...])
    }
    return description.replacingOccurrences(of: "\\", with: "")
}

// MARK: - Renderer observation model

/// The node frame values observed from a renderer.
@ThreeMemberwiseInit
public struct InspectorNodeFrame: Sendable, Equatable {
    /// The frame identifier.
    @ThreeInit(default: 0)
    public var frameId: Int
    /// The elapsed time in seconds.
    @ThreeInit(default: 0)
    public var deltaTime: Double
}

/// A timestamp query category.
public enum InspectorTimestampQuery: String, Sendable {
    /// Compute pass timestamps.
    case compute
    /// Render pass timestamps.
    case render
}

/// Memory counters reported by a renderer.
@ThreeMemberwiseInit
public struct InspectorMemoryInfo: Sendable, Equatable {
    /// The total allocated bytes.
    @ThreeInit(default: 0)
    public var total: Double
    /// The number of buffer attributes.
    @ThreeInit(default: 0)
    public var attributes: Int
    /// The bytes used by buffer attributes.
    @ThreeInit(default: 0)
    public var attributesSize: Double
    /// The number of geometries.
    @ThreeInit(default: 0)
    public var geometries: Int
    /// The number of index attributes.
    @ThreeInit(default: 0)
    public var indexAttributes: Int
    /// The bytes used by index attributes.
    @ThreeInit(default: 0)
    public var indexAttributesSize: Double
    /// The number of indirect storage attributes.
    @ThreeInit(default: 0)
    public var indirectStorageAttributes: Int
    /// The bytes used by indirect storage attributes.
    @ThreeInit(default: 0)
    public var indirectStorageAttributesSize: Double
    /// The number of programs.
    @ThreeInit(default: 0)
    public var programs: Int
    /// The bytes used by programs.
    @ThreeInit(default: 0)
    public var programsSize: Double
    /// The number of readback buffers.
    @ThreeInit(default: 0)
    public var readbackBuffers: Int
    /// The bytes used by readback buffers.
    @ThreeInit(default: 0)
    public var readbackBuffersSize: Double
    /// The number of render targets.
    @ThreeInit(default: 0)
    public var renderTargets: Int
    /// The number of storage attributes.
    @ThreeInit(default: 0)
    public var storageAttributes: Int
    /// The bytes used by storage attributes.
    @ThreeInit(default: 0)
    public var storageAttributesSize: Double
    /// The number of textures.
    @ThreeInit(default: 0)
    public var textures: Int
    /// The bytes used by textures.
    @ThreeInit(default: 0)
    public var texturesSize: Double
    /// The number of uniform buffers.
    @ThreeInit(default: 0)
    public var uniformBuffers: Int
    /// The bytes used by uniform buffers.
    @ThreeInit(default: 0)
    public var uniformBuffersSize: Double
}

/// The renderer operations that the inspector observes.
///
/// The inspector does not own rendering. It reads counters, timing, and
/// timestamp data through this model and calls the overdraw hook when needed.
@MainActor
public final class InspectorRendererSource {
    /// The renderer name shown in the console sign-in line.
    public var rendererName: String = "THREE.WebGPURenderer"
    /// The backend name shown in the console sign-in line.
    public var backendName: String = "Metal"
    /// The renderer canvas model. The inspector attaches beside its parent.
    public var domElement: InspectorElement?
    /// The current node frame.
    public var nodeFrame: InspectorNodeFrame = InspectorNodeFrame()
    /// Whether timestamp queries are supported.
    public var hasTimestampQueryFeature: Bool = false
    /// Whether the backend provides resolved timestamps.
    public var hasTimestamp: Bool = false
    /// Whether the backend records timestamps.
    public var trackTimestamp: Bool = false
    /// The current memory counters.
    public var memoryInfo: InspectorMemoryInfo = InspectorMemoryInfo()
    /// Returns whether the renderer is initialized.
    public var initializedProvider: (() -> Bool)?
    /// Initializes the renderer.
    public var initializeHandler: (() async -> Void)?
    /// Waits until the next animation frame.
    public var nextFrameHandler: (() async -> Void)?
    /// Resolves timestamp queries for a category.
    public var resolveTimestampsHandler: ((InspectorTimestampQuery) async -> Void)?
    /// Returns the frame identifiers with timestamps for a category.
    public var timestampFramesProvider: ((InspectorTimestampQuery) -> [Int])?
    /// Returns whether a timestamp query exists for an identifier.
    public var timestampQueryProvider: ((String) -> Bool)?
    /// Returns a timestamp value in milliseconds for an identifier.
    public var timestampValueProvider: ((String) -> Double)?
    /// Returns the active render target, or nil for the screen.
    public var renderTargetProvider: (() -> AnyObject?)?
    /// Renders one overdraw pass for a scene and camera.
    public var overdrawRenderHandler: ((Scene, Camera) -> Void)?

    /// Creates a renderer observation model.
    public init() {}

    /// Returns whether the renderer is initialized.
    public func hasInitialized() -> Bool {
        initializedProvider?() ?? true
    }

    /// Initializes the renderer.
    public func initialize() async {
        if let initializeHandler {
            await initializeHandler()
        }
    }

    /// Waits until the next frame.
    public func awaitNextFrame() async {
        if let nextFrameHandler {
            await nextFrameHandler()
        } else {
            await Task.yield()
        }
    }

    /// Resolves timestamp queries for a category.
    public func resolveTimestampsAsync(_ query: InspectorTimestampQuery) async {
        if let resolveTimestampsHandler {
            await resolveTimestampsHandler(query)
        }
    }

    /// Returns the frame identifiers with timestamps for a category.
    public func getTimestampFrames(_ query: InspectorTimestampQuery) -> [Int] {
        timestampFramesProvider?(query) ?? []
    }

    /// Returns whether a timestamp query exists for an identifier.
    public func hasTimestampQuery(_ uid: String) -> Bool {
        timestampQueryProvider?(uid) ?? false
    }

    /// Returns a timestamp value in milliseconds for an identifier.
    public func getTimestamp(_ uid: String) -> Double {
        timestampValueProvider?(uid) ?? 0
    }

    /// Returns the active render target, or nil for the screen.
    public func getRenderTarget() -> AnyObject? {
        renderTargetProvider?()
    }

    /// Renders one overdraw pass for a scene and camera.
    public func performOverdraw(scene: Scene, camera: Camera) {
        overdrawRenderHandler?(scene, camera)
    }
}

// MARK: - Stats models

/// A node that holds child statistics.
@MainActor
public class InspectorStatsContainer {
    /// The child statistics.
    public var children: [ObjectStats] = []

    /// Creates an empty container.
    public init() {}
}

/// Timing statistics for one render or compute call.
///
/// ```js
/// const stats = new ObjectStats( 'node:f1', 'Node' );
/// ```
///
/// ```swift
/// let stats = ObjectStats(uid: "node:f1", name: "Node")
/// ```
@MainActor
public class ObjectStats: InspectorStatsContainer {
    /// The unique call identifier.
    public let uid: String
    /// The call identifier without the frame suffix.
    public let cid: String
    /// The display name.
    public var name: String
    /// The start timestamp in milliseconds.
    public var timestamp: Double = 0
    /// The CPU time in milliseconds.
    public var cpu: Double = 0
    /// The GPU time in milliseconds.
    public var gpu: Double = 0
    /// The frames per second.
    public var fps: Double = 0
    /// Whether the GPU time is unavailable.
    public var gpuNotAvailable: Bool = false
    /// The parent container.
    public weak var parent: InspectorStatsContainer?

    /// Creates statistics for a call.
    public init(uid: String, name: String) {
        self.uid = uid
        self.cid = inspectorCallID(from: uid)
        self.name = name
        super.init()
    }

    /// Whether these statistics describe a render call.
    public var isRenderStats: Bool { false }

    /// Whether these statistics describe a compute call.
    public var isComputeStats: Bool { false }
}

/// Statistics for one scene render.
///
/// ```js
/// const stats = new RenderStats( 'scene:f1', scene, camera, null );
/// ```
///
/// ```swift
/// let stats = RenderStats(uid: "scene:f1", scene: scene, camera: camera, renderTarget: nil)
/// ```
@MainActor
public final class RenderStats: ObjectStats {
    /// The rendered scene.
    public let scene: Scene?
    /// The active camera.
    public let camera: Camera?
    /// The render target, or nil for the screen.
    public let renderTarget: RenderTarget?

    /// Creates render statistics.
    public init(uid: String, scene: Scene?, camera: Camera?, renderTarget: RenderTarget?) {
        self.scene = scene
        self.camera = camera
        self.renderTarget = renderTarget
        let sceneName = scene?.name ?? ""
        let resolvedName: String
        if !sceneName.isEmpty {
            resolvedName = sceneName
        } else if scene != nil {
            resolvedName = "Scene"
        } else {
            resolvedName = ""
        }
        super.init(uid: uid, name: resolvedName)
    }

    /// Whether these statistics describe a render call.
    public override var isRenderStats: Bool { true }
}

/// Statistics for one compute dispatch.
///
/// ```js
/// const stats = new ComputeStats( 'compute:f1', computeNode );
/// ```
///
/// ```swift
/// let stats = ComputeStats(uid: "compute:f1", computeNode: computeNode)
/// ```
@MainActor
public final class ComputeStats: ObjectStats {
    /// The inspected compute node.
    public let computeNode: AnyObject?

    /// Creates compute statistics.
    public init(uid: String, computeNode: AnyObject? = nil) {
        self.computeNode = computeNode
        let nodeName: String
        if let node = computeNode as? Node, !node.name.isEmpty {
            nodeName = node.name
        } else {
            nodeName = "Compute"
        }
        super.init(uid: uid, name: nodeName)
    }

    /// Whether these statistics describe a compute call.
    public override var isComputeStats: Bool { true }
}

/// Aggregated timing data for a call identifier.
@MainActor
public final class InspectorStatsData {
    /// The average CPU time in milliseconds.
    public var cpu: Double = 0
    /// The average GPU time in milliseconds.
    public var gpu: Double = 0
    /// The average total time in milliseconds.
    public var total: Double = 0
    /// Whether initial values were stored.
    public var initialized: Bool = false
    /// The recent samples.
    public var stats: [ObjectStats] = []
    /// The statistics item used by the performance tab.
    public var item: Item?

    /// Creates empty statistics data.
    public init() {}
}

/// One frame recorded by the renderer inspector.
///
/// ```js
/// const frame = { frameId: 1, children: [], renders: [], computes: [] };
/// ```
///
/// ```swift
/// let frame = InspectorFrame(frameId: 1, startTime: 0)
/// ```
@MainActor
public final class InspectorFrame: InspectorStatsContainer {
    /// The frame identifier.
    public let frameId: Int
    /// Whether compute timestamps are resolved.
    public var resolvedCompute: Bool = false
    /// Whether render timestamps are resolved.
    public var resolvedRender: Bool = false
    /// The time since the previous rendered frame in milliseconds.
    public var deltaTime: Double = 0
    /// The start timestamp in milliseconds.
    public let startTime: Double
    /// The finish timestamp in milliseconds.
    public var finishTime: Double = 0
    /// The time not spent in recorded calls in milliseconds.
    public var miscellaneous: Double = 0
    /// The top-level render calls.
    public var renders: [RenderStats] = []
    /// The top-level compute calls.
    public var computes: [ComputeStats] = []
    /// The total CPU time in milliseconds.
    public var cpu: Double = 0
    /// The total GPU time in milliseconds.
    public var gpu: Double = 0
    /// The total time in milliseconds.
    public var total: Double = 0

    /// Creates a frame.
    public init(frameId: Int, startTime: Double) {
        self.frameId = frameId
        self.startTime = startTime
        super.init()
    }
}

/// A timed display refresh cycle.
@MainActor
public final class InspectorCycle {
    /// Whether the display must refresh.
    public var needsUpdate: Bool = false
    /// The cycle duration in seconds.
    public var duration: Double
    /// The accumulated time in seconds.
    public var time: Double = 0

    /// Creates a cycle.
    public init(duration: Double) {
        self.duration = duration
    }
}

/// The refresh cycles for the inspector overlays.
@MainActor
public struct InspectorDisplayCycle {
    /// The text refresh cycle.
    public let text: InspectorCycle
    /// The graph refresh cycle.
    public let graph: InspectorCycle
    /// The toggle graph refresh cycle.
    public let toggleGraph: InspectorCycle

    /// Creates the default display cycles.
    public init() {
        self.text = InspectorCycle(duration: 0.25)
        self.graph = InspectorCycle(duration: 0.02)
        self.toggleGraph = InspectorCycle(duration: 0.02)
    }
}

// MARK: - InspectorBase

/// Base class for inspectors that receive renderer frame callbacks.
///
/// ```js
/// class InspectorBase extends EventDispatcher {}
/// ```
///
/// ```swift
/// let inspector = InspectorBase()
/// inspector.setRenderer(renderer)
/// ```
@MainActor
open class InspectorBase: EventDispatcher {
    /// The current frame being processed.
    public var currentFrame: InspectorFrame?
    /// Whether the inspector is running.
    public var isRunning: Bool = false
    /// Whether the inspector accepts callbacks.
    public var enabled: Bool = true
    private var storedRenderer: InspectorRendererSource?
    private var fallbackNodeFrame = InspectorNodeFrame()

    /// The node frame for the current renderer.
    public var nodeFrame: InspectorNodeFrame {
        get {
            storedRenderer?.nodeFrame ?? fallbackNodeFrame
        }
        set {
            if let storedRenderer {
                storedRenderer.nodeFrame = newValue
            } else {
                fallbackNodeFrame = newValue
            }
        }
    }

    /// Creates an inspector base.
    public override init() {
        super.init()
    }

    /// Sets the renderer for this inspector.
    @discardableResult
    open func setRenderer(_ renderer: InspectorRendererSource?) -> Self {
        storedRenderer = renderer
        return self
    }

    /// Returns the renderer associated with this inspector.
    open func getRenderer() -> InspectorRendererSource? {
        storedRenderer
    }

    /// Called when a frame begins.
    open func begin() {
        isRunning = true
    }

    /// Called when a frame ends.
    open func finish() {
        isRunning = false
    }

    /// Inspects a node for the current frame.
    open func inspect(_ node: Any) {}

    /// Called when a compute operation is performed.
    open func computeAsync(computeNode: AnyObject, dispatchSize: Any) {}

    /// Called when a compute operation begins.
    open func beginCompute(uid: String, computeNode: AnyObject? = nil) {}

    /// Called when a compute operation ends.
    open func finishCompute(uid: String = "") {}

    /// Called when a render operation begins.
    open func beginRender(uid: String, scene: Scene?, camera: Camera?, renderTarget: RenderTarget?) {}

    /// Called when a render operation ends.
    open func finishRender(uid: String = "") {}

    /// Called when a texture is copied.
    open func copyTextureToTexture(_ srcTexture: AnyObject?, _ dstTexture: AnyObject?) {}

    /// Called when a framebuffer is copied.
    open func copyFramebufferToTexture(_ framebufferTexture: AnyObject?) {}

    /// Releases inspector resources.
    open func dispose() {
        if isRunning {
            finish()
        }
        dispatchEvent(Event("dispose"))
    }
}

// MARK: - RendererInspector

@MainActor
private func inspectorIsRenderedFrame(_ frame: InspectorFrame) -> Bool {
    !frame.renders.isEmpty || !frame.computes.isEmpty
}

/// Inspects renderer frames, calls, timestamps, and memory data.
///
/// ```js
/// const inspector = new RendererInspector();
/// inspector.begin();
/// inspector.beginRender( 'scene:f1', scene, camera, null );
/// inspector.finishRender();
/// inspector.finish();
/// ```
///
/// ```swift
/// let inspector = RendererInspector()
/// inspector.begin()
/// inspector.beginRender(uid: "scene:f1", scene: scene, camera: camera, renderTarget: nil)
/// inspector.finishRender()
/// inspector.finish()
/// ```
@MainActor
open class RendererInspector: InspectorBase {
    /// The current statistics container.
    public var currentContext: InspectorStatsContainer?
    /// The current render call.
    public var currentRender: RenderStats?
    /// The current compute call.
    public var currentCompute: ComputeStats?
    /// The nodes inspected in the current frame.
    public var currentNodes: [Any]?
    /// The last finished frame.
    public var lastFrame: InspectorFrame?
    /// The stored frames.
    public var frames: [InspectorFrame] = []
    /// The frames keyed by frame identifier.
    public var framesLib: [Int: InspectorFrame] = [:]
    /// The maximum number of stored frames.
    public var maxFrames: Int = 512
    /// The measured frames per second.
    public var fps: Double = 0
    /// Whether the overdraw mode is enabled.
    public var overdraw: Bool = false
    /// The flag that identifies renderer inspectors.
    public let isRendererInspector: Bool = true
    private var lastFinishTime: Double = 0
    private var lastRenderedFinishTime: Double = 0
    private var lastUsedFrameId: Int?
    private var resolveTimestampTask: Task<Void, Never>?
    private var renderingOverdraw: Bool = false

    /// Creates a renderer inspector.
    public override init() {
        super.init()
    }

    /// Returns the current context or frame.
    public func getParent() -> InspectorStatsContainer? {
        currentContext ?? getFrame()
    }

    /// Begins a new frame.
    open override func begin() {
        super.begin()
        let frameId = allocateFrameId()
        let frame = InspectorFrame(frameId: frameId, startTime: inspectorNow())
        currentFrame = frame
        currentContext = frame
        currentRender = nil
        currentCompute = nil
        currentNodes = []
    }

    private func allocateFrameId() -> Int {
        let current = nodeFrame.frameId
        var next = current
        if let lastUsedFrameId, next <= lastUsedFrameId {
            next = lastUsedFrameId + 1
        }
        lastUsedFrameId = next
        if current != next {
            var updated = nodeFrame
            updated.frameId = next
            nodeFrame = updated
        }
        return next
    }

    /// Finishes the current frame.
    open override func finish() {
        super.finish()
        let now = inspectorNow()
        guard let frame = currentFrame else { return }
        frame.finishTime = now
        if inspectorIsRenderedFrame(frame) {
            frame.deltaTime = now - (lastRenderedFinishTime > 0 ? lastRenderedFinishTime : now)
            lastRenderedFinishTime = now
        } else {
            frame.deltaTime = now - (lastFinishTime > 0 ? lastFinishTime : now)
        }
        addFrame(frame)
        fps = getFPS()
        lastFrame = frame
        currentFrame = nil
        currentContext = nil
        currentRender = nil
        currentCompute = nil
        currentNodes = nil
        lastFinishTime = now
        var updated = nodeFrame
        updated.deltaTime = frame.deltaTime / 1000.0
        nodeFrame = updated
    }

    /// Renders the overdraw pass for the primary scene render.
    private func renderOverdraw() {
        guard let primaryPass = getPrimaryPass() else { return }
        guard let renderer = getRenderer() else { return }
        guard let scene = primaryPass.scene, let camera = primaryPass.camera else { return }
        renderingOverdraw = true
        renderer.performOverdraw(scene: scene, camera: camera)
        renderingOverdraw = false
    }

    /// Returns the measured frames per second.
    private func getFPS() -> Double {
        var frameSum = 0
        var timeSum = 0.0
        for frame in frames.reversed() {
            if !inspectorIsRenderedFrame(frame) { continue }
            frameSum += 1
            timeSum += frame.deltaTime
            if timeSum >= 1000 { break }
        }
        return timeSum > 0 ? Double(frameSum) * 1000.0 / timeSum : 0
    }

    /// Returns the primary scene render of the frame.
    public func getPrimaryPass() -> RenderStats? {
        guard let frame = getFrame() else { return nil }
        return frame.renders.first { $0.scene != nil }
    }

    /// Returns the current frame, or the last finished frame.
    public func getFrame() -> InspectorFrame? {
        currentFrame ?? lastFrame
    }

    /// Returns a stored frame by identifier.
    public func getFrameById(_ frameId: Int) -> InspectorFrame? {
        framesLib[frameId]
    }

    /// Updates inspector tabs.
    open func updateTabs() {}

    /// Resolves the timing data for a frame.
    open func resolveFrame(_ frame: InspectorFrame) {}

    /// Resolves pending timestamp queries.
    public func resolveTimestamp() async {
        if let task = resolveTimestampTask {
            await task.value
            return
        }
        let task = Task { [weak self] in
            await self?.performResolveTimestamp()
            self?.resolveTimestampTask = nil
        }
        resolveTimestampTask = task
        await task.value
    }

    private func performResolveTimestamp() async {
        guard !Task.isCancelled else { return }
        guard let renderer = getRenderer() else { return }
        await renderer.awaitNextFrame()
        guard !Task.isCancelled else { return }
        if renderer.hasTimestamp {
            await renderer.resolveTimestampsAsync(.compute)
            await renderer.resolveTimestampsAsync(.render)
            guard renderer === getRenderer() else { return }
            let computeFrames = renderer.getTimestampFrames(.compute)
            let renderFrames = renderer.getTimestampFrames(.render)
            var seen = Set<Int>()
            var frameIds: [Int] = []
            for frameId in computeFrames + renderFrames where seen.insert(frameId).inserted {
                frameIds.append(frameId)
            }
            for frameId in frameIds {
                guard let frame = getFrameById(frameId) else { continue }
                if !frame.resolvedCompute {
                    if !frame.computes.isEmpty {
                        if computeFrames.contains(frameId) {
                            for stats in frame.computes {
                                if renderer.hasTimestampQuery(stats.uid) {
                                    stats.gpu = renderer.getTimestamp(stats.uid)
                                } else {
                                    stats.gpu = 0
                                    stats.gpuNotAvailable = true
                                }
                            }
                            frame.resolvedCompute = true
                        }
                    } else {
                        frame.resolvedCompute = true
                    }
                }
                if !frame.resolvedRender {
                    if !frame.renders.isEmpty {
                        if renderFrames.contains(frameId) {
                            for stats in frame.renders {
                                if renderer.hasTimestampQuery(stats.uid) {
                                    stats.gpu = renderer.getTimestamp(stats.uid)
                                } else {
                                    stats.gpu = 0
                                    stats.gpuNotAvailable = true
                                }
                            }
                            frame.resolvedRender = true
                        }
                    } else {
                        frame.resolvedRender = true
                    }
                }
                if frame.resolvedCompute, frame.resolvedRender {
                    resolveFrame(frame)
                }
            }
        } else {
            for frame in frames {
                if frame.resolvedCompute, frame.resolvedRender { continue }
                guard getFrameById(frame.frameId - 1) != nil else { continue }
                if !frame.resolvedCompute {
                    for stats in frame.computes {
                        stats.gpu = 0
                        stats.gpuNotAvailable = true
                    }
                    frame.resolvedCompute = true
                }
                if !frame.resolvedRender {
                    for stats in frame.renders {
                        stats.gpu = 0
                        stats.gpuNotAvailable = true
                    }
                    frame.resolvedRender = true
                }
                if frame.resolvedCompute, frame.resolvedRender {
                    resolveFrame(frame)
                }
            }
        }
    }

    /// Whether a renderer is associated with this inspector.
    public var isAvailable: Bool {
        getRenderer() != nil
    }

    /// Adds a frame to the history.
    public func addFrame(_ frame: InspectorFrame) {
        if frames.count >= maxFrames {
            let removedFrame = frames.removeFirst()
            framesLib.removeValue(forKey: removedFrame.frameId)
        }
        frames.append(frame)
        framesLib[frame.frameId] = frame
        if isAvailable {
            updateTabs()
            Task { [weak self] in
                await self?.resolveTimestamp()
            }
        }
    }

    /// Records an inspected node for the current frame.
    open override func inspect(_ node: Any) {
        guard enabled else { return }
        if currentNodes != nil {
            currentNodes?.append(node)
        } else {
            ThreeCore.warnOnce(
                "RendererInspector: Unable to inspect node outside of frame scope. Use \"renderer.setAnimationLoop()\"."
            )
        }
    }

    /// Begins a compute call.
    open override func beginCompute(uid: String, computeNode: AnyObject? = nil) {
        guard let frame = getFrame() else { return }
        let stats = ComputeStats(uid: uid, computeNode: computeNode)
        stats.timestamp = inspectorNow()
        stats.parent = getParent()
        frame.computes.append(stats)
        stats.parent?.children.append(stats)
        currentCompute = stats
        currentContext = stats
    }

    /// Finishes the current compute call.
    open override func finishCompute(uid: String = "") {
        guard getFrame() != nil else { return }
        guard let stats = currentCompute else { return }
        stats.cpu = inspectorNow() - stats.timestamp
        currentContext = stats.parent
        if let parent = stats.parent as? ComputeStats {
            currentCompute = parent
        } else {
            currentCompute = nil
        }
    }

    /// Begins a render call.
    open override func beginRender(uid: String, scene: Scene?, camera: Camera?, renderTarget: RenderTarget?) {
        guard let frame = getFrame() else { return }
        let stats = RenderStats(uid: uid, scene: scene, camera: camera, renderTarget: renderTarget)
        stats.timestamp = inspectorNow()
        stats.parent = getParent()
        frame.renders.append(stats)
        stats.parent?.children.append(stats)
        currentRender = stats
        currentContext = stats
    }

    /// Finishes the current render call.
    open override func finishRender(uid: String = "") {
        guard let frame = getFrame() else { return }
        guard let stats = currentRender else { return }
        stats.cpu = inspectorNow() - stats.timestamp
        currentContext = stats.parent
        if let parent = stats.parent as? RenderStats {
            currentRender = parent
        } else {
            currentRender = nil
        }
        if overdraw, !renderingOverdraw, stats.parent === frame, getRenderer()?.getRenderTarget() == nil {
            renderOverdraw()
        }
    }

    /// Returns the inspected nodes.
    public func getNodes() -> [Any]? {
        currentNodes
    }

    /// Releases inspector resources.
    open override func dispose() {
        resolveTimestampTask?.cancel()
        resolveTimestampTask = nil
        super.dispose()
    }
}

// MARK: - Tab controller base

/// A tab wrapper that receives inspector lifecycle calls.
@MainActor
public protocol InspectorTabController: AnyObject {
    /// The tab model.
    var tab: Tab { get }
    /// Initializes the controller once for an inspector.
    func initialize(inspector: Inspector)
    /// Updates the controller for the current frame.
    func update(inspector: Inspector)
    /// Sets the active state.
    func setActive(_ isActive: Bool)
    /// Releases tab resources.
    func dispose()
}

/// The shared base class for tabs that wrap an inspector tab model.
@MainActor
open class InspectorTabBase: EventDispatcher, InspectorTabController {
    /// The tab model.
    public let tab: Tab

    /// Creates a tab controller.
    public init(_ title: String, options: TabOptions = TabOptions()) {
        self.tab = Tab(title, options: options)
        super.init()
    }

    /// The tab title.
    public var title: String { tab.title }
    /// The tab identifier.
    public var id: String { tab.id }
    /// The tab button element.
    public var button: InspectorElement { tab.button }
    /// The tab content element.
    public var content: InspectorElement { tab.content }
    /// Whether the tab is visible.
    public var isVisible: Bool {
        get { tab.isVisible }
        set { tab.isVisible = newValue }
    }
    /// Whether the tab can detach into a separate window.
    public var allowDetach: Bool {
        get { tab.allowDetach }
        set { tab.allowDetach = newValue }
    }
    /// Whether the tab appears in the profiler toggle button.
    public var builtin: Bool {
        get { tab.builtin }
        set { tab.builtin = newValue }
    }
    /// The builtin icon markup.
    public var icon: String? {
        get { tab.icon }
        set { tab.icon = newValue }
    }
    /// Whether the tab is detached.
    public var isDetached: Bool {
        get { tab.isDetached }
        set { tab.isDetached = newValue }
    }
    /// The detached window when the tab is detached.
    public var detachedWindow: Profiler.DetachedWindow? {
        get { tab.detachedWindow }
        set { tab.detachedWindow = newValue }
    }
    /// The builtin button element.
    public var builtinButton: InspectorElement? {
        get { tab.builtinButton }
        set { tab.builtinButton = newValue }
    }
    /// The mini panel content element.
    public var miniContent: InspectorElement? {
        get { tab.miniContent }
        set { tab.miniContent = newValue }
    }
    /// The original tab order index.
    public var originalIndex: Int? {
        get { tab.originalIndex }
        set { tab.originalIndex = newValue }
    }
    /// Whether the tab is active.
    open var isActive: Bool {
        get { tab.isActive }
        set { tab.isActive = newValue }
    }
    /// The profiler that contains this tab.
    public var profiler: Profiler? { tab.profiler }
    /// The inspector that owns this tab.
    public var inspector: AnyObject? { tab.profiler?.inspector }

    /// Initializes the controller once for an inspector.
    open func initialize(inspector: Inspector) {}

    /// Updates the controller for the current frame.
    open func update(inspector: Inspector) {}

    /// Sets the active state.
    open func setActive(_ isActive: Bool) {
        tab.setActive(isActive)
    }

    /// Shows the tab.
    open func show() {
        tab.show()
    }

    /// Hides the tab.
    open func hide() {
        tab.hide()
    }

    /// Shows the builtin button and mini panel content.
    open func showBuiltin() {
        tab.showBuiltin()
    }

    /// Hides the builtin button and mini panel content.
    open func hideBuiltin() {
        tab.hideBuiltin()
    }

    /// Releases tab resources.
    open func dispose() {
        tab.dispose()
    }
}

// MARK: - Performance tab

/// The Performance tab with call timing rows and graphs.
@MainActor
public final class Performance: InspectorTabBase {
    /// The FPS, CPU, and GPU graph.
    public let graph: Graph
    /// The frame summary row.
    public let frameStats: Item
    /// The graph summary row.
    public let graphStats: Item
    /// The miscellaneous and idle row.
    public let miscellaneous: Item
    /// The graph FPS counter span.
    public let graphFpsCounter: InspectorValueSpan
    private let perfList: List
    private struct NotInUseEntry {
        let item: Item
        let time: Double
    }
    private var notInUse: [String: NotInUseEntry] = [:]
    private var frameItems: [String: Item] = [:]
    private var currentItem: Item?

    /// Creates the Performance tab.
    public init(options: TabOptions = TabOptions()) {
        self.perfList = List("Name", "CPU", "GPU", "Total")
        self.graph = Graph()
        self.graphFpsCounter = createValueSpan()
        self.graphStats = Item("Graph Stats", createValueSpan(), createValueSpan(), createValueSpan())
        self.frameStats = Item("Frame Stats", createValueSpan(), createValueSpan(), createValueSpan())
        self.miscellaneous = Item("Miscellaneous & Idle", createValueSpan(), createValueSpan(), createValueSpan())
        super.init("Performance", options: options)
        perfList.setGridStyle("minmax(200px, 2fr) 80px 80px 80px")
        perfList.domElement.style.minWidth = "600px"
        let scrollWrapper = InspectorElement(tag: "div", className: "list-scroll-wrapper")
        scrollWrapper.appendChild(perfList.domElement)
        content.appendChild(scrollWrapper)
        let graphContainer = InspectorElement(tag: "div", className: "graph-container")
        graph.addLine(id: "fps", color: "var( --color-fps )")
        graph.addLine(id: "cpu", color: "var( --color-yellow )")
        graph.addLine(id: "gpu", color: "var( --color-green )")
        graphContainer.appendChild(graph.domElement)
        // Replace the placeholder FPS span with the graph counter.
        graphStats.setValue(3, graphFpsCounter)
        perfList.add(graphStats)
        let graphItem = Item(graphContainer)
        graphItem.itemRow.children.first?.style.gridColumn = "1 / -1"
        graphStats.add(graphItem)
        perfList.add(frameStats)
        miscellaneous.domElement.firstChild?.style.backgroundColor = "#00ff0b1a"
        miscellaneous.domElement.firstChild?.classList.add("no-hover")
        frameStats.add(miscellaneous)
    }

    /// Resolves stats rows for a call tree.
    public func resolveStats(_ inspector: Inspector, _ stats: ObjectStats, _ budget: Double = .infinity) {
        let data = inspector.getStatsData(stats.cid)
        var item: Item
        if let existing = data.item {
            item = existing
            item.userData["name"] = stats.name
            if notInUse[stats.cid] != nil {
                item.domElement.firstChild?.classList.remove("alert")
                notInUse.removeValue(forKey: stats.cid)
            }
            let statsIndex = stats.parent?.children.firstIndex { $0 === stats } ?? 0
            let currentIndex = (item.parent as? Item)?.children.firstIndex { $0 === item }
            if item.parent == nil || currentIndex != statsIndex {
                currentItem?.add(item, at: statsIndex)
            }
        } else {
            item = Item(createValueSpan(), createValueSpan(), createValueSpan(), createValueSpan())
            if !stats.name.isEmpty {
                if stats.isComputeStats, !stats.name.hasSuffix(" [ Compute ]") {
                    stats.name = "\(stats.name) [ Compute ]"
                }
            } else {
                stats.name = "Unnamed \(stats.cid)"
            }
            item.userData["name"] = stats.name
            currentItem?.add(item)
            data.item = item
        }
        var name = item.userData["name"] as? String ?? stats.name
        if stats.isComputeStats, !name.hasSuffix(" [ Compute ]") {
            name += " [ Compute ]"
        }
        let displayGPU = stats.gpuNotAvailable ? 0 : min(data.gpu, budget)
        let displayTotal = data.cpu + displayGPU
        setItemCellText(item, 0, name)
        setItemCellText(item, 1, inspectorFormatFixed(data.cpu))
        setItemCellText(item, 2, stats.gpuNotAvailable ? "-" : inspectorFormatFixed(displayGPU))
        setItemCellText(item, 3, inspectorFormatFixed(displayTotal))
        let previousItem = currentItem
        currentItem = item
        let childBudget = stats.gpuNotAvailable ? budget : displayGPU
        for child in stats.children {
            resolveStats(inspector, child, childBudget)
        }
        currentItem = previousItem
        frameItems[stats.cid] = item
    }

    /// Adds the frame graph points.
    public func updateGraph(_ inspector: Inspector, _ frame: InspectorFrame?) {
        let fps = inspector.fps
        graph.addPoint(lineId: "fps", value: fps)
        if let frame {
            let cpuValue = min((frame.cpu * fps) / 1000.0, 1.0) * fps
            let gpuValue = min((frame.gpu * fps) / 1000.0, 1.0) * fps
            graph.addPoint(lineId: "cpu", value: cpuValue)
            graph.addPoint(lineId: "gpu", value: gpuValue)
        }
        graph.update()
    }

    /// Marks a row as not in use for five seconds.
    public func addNotInUse(_ cid: String, _ item: Item) {
        item.domElement.firstChild?.classList.add("alert")
        notInUse[cid] = NotInUseEntry(item: item, time: inspectorNow())
        updateNotInUse(cid)
    }

    /// Updates a not-in-use countdown row.
    public func updateNotInUse(_ cid: String) {
        guard let entry = notInUse[cid] else { return }
        let current = inspectorNow()
        let remaining = 5.0 - floor((current - entry.time) / 1000.0)
        if remaining >= 0 {
            let counter = String(repeating: "*", count: max(0, Int(remaining)))
            let name = entry.item.userData["name"] as? String ?? ""
            setItemCellText(entry.item, 0, "\(name) (not in use) \(counter)")
        } else {
            entry.item.domElement.firstChild?.classList.remove("alert")
            if let parentItem = entry.item.parent as? Item {
                parentItem.remove(entry.item)
            } else if let parentList = entry.item.parent as? List {
                parentList.remove(entry.item)
            }
            notInUse.removeValue(forKey: cid)
        }
    }

    /// Updates the frame timing rows and graphs.
    public func updateText(_ inspector: Inspector, _ frame: InspectorFrame) {
        let oldFrameItems = frameItems
        frameItems.removeAll()
        let hasTimestamp = inspector.getRenderer()?.hasTimestamp ?? false
        let gpuBudget = hasTimestamp ? min(frame.gpu, frame.deltaTime) : 0
        let totalDisplay = frame.cpu + gpuBudget
        currentItem = frameStats
        for child in frame.children {
            resolveStats(inspector, child, gpuBudget)
        }
        for (cid, item) in oldFrameItems where frameItems[cid] == nil {
            addNotInUse(cid, item)
        }
        for cid in Array(notInUse.keys) {
            updateNotInUse(cid)
        }
        let fpsText = "\(inspectorFormatFixed(inspector.fps, 0)) FPS"
        setText(graphFpsCounter, fpsText)
        setItemCellText(graphStats, 3, fpsText)
        setItemCellText(frameStats, 1, inspectorFormatFixed(frame.cpu))
        setItemCellText(frameStats, 2, hasTimestamp ? inspectorFormatFixed(gpuBudget) : "-")
        setItemCellText(frameStats, 3, inspectorFormatFixed(totalDisplay))
        setItemCellText(miscellaneous, 1, inspectorFormatFixed(frame.miscellaneous))
        setItemCellText(miscellaneous, 2, "-")
        setItemCellText(miscellaneous, 3, inspectorFormatFixed(frame.miscellaneous))
        currentItem = nil
    }
}

// MARK: - Memory tab

/// The Memory tab with renderer resource counters and a graph.
@MainActor
public final class Memory: InspectorTabBase {
    /// The total memory graph.
    public let graph: Graph
    /// The renderer info row.
    public let memoryStats: Item
    /// The buffer attributes row.
    public let attributes: Item
    /// The geometries row.
    public let geometries: Item
    /// The index attributes row.
    public let indexAttributes: Item
    /// The indirect storage attributes row.
    public let indirectStorageAttributes: Item
    /// The programs row.
    public let programs: Item
    /// The readback buffers row.
    public let readbackBuffers: Item
    /// The render targets row.
    public let renderTargets: Item
    /// The storage attributes row.
    public let storageAttributes: Item
    /// The textures row.
    public let textures: Item
    /// The uniform buffers row.
    public let uniformBuffers: Item

    /// Creates the Memory tab.
    public init(options: TabOptions = TabOptions()) {
        self.graph = Graph()
        self.memoryStats = Item("Renderer Info", "", createValueSpan())
        self.attributes = Item("Attributes", createValueSpan(), createValueSpan())
        self.geometries = Item("Geometries", createValueSpan(), "N/A")
        self.indexAttributes = Item("Index Attributes", createValueSpan(), createValueSpan())
        self.indirectStorageAttributes = Item("Indirect Storage Attributes", createValueSpan(), createValueSpan())
        self.programs = Item("Programs", createValueSpan(), createValueSpan())
        self.readbackBuffers = Item("Readback Buffers", createValueSpan(), createValueSpan())
        self.renderTargets = Item("Render Targets", createValueSpan(), "N/A")
        self.storageAttributes = Item("Storage Attributes", createValueSpan(), createValueSpan())
        self.textures = Item("Textures", createValueSpan(), createValueSpan())
        self.uniformBuffers = Item("Uniform Buffers", createValueSpan(), createValueSpan())
        super.init("Memory", options: options)
        let memoryList = List("Name", "Count", "Size")
        memoryList.setGridStyle("minmax(200px, 2fr) 60px 100px")
        memoryList.domElement.style.minWidth = "300px"
        let scrollWrapper = InspectorElement(tag: "div", className: "list-scroll-wrapper")
        scrollWrapper.appendChild(memoryList.domElement)
        content.appendChild(scrollWrapper)
        let graphContainer = InspectorElement(tag: "div", className: "graph-container")
        graph.addLine(id: "total", color: "var( --color-yellow )")
        graphContainer.appendChild(graph.domElement)
        let graphStats = Item("Graph Stats", "", "")
        memoryList.add(graphStats)
        let graphItem = Item(graphContainer)
        graphItem.itemRow.children.first?.style.gridColumn = "1 / -1"
        graphStats.add(graphItem)
        memoryStats.domElement.firstChild?.classList.add("no-hover")
        memoryList.add(memoryStats)
        memoryStats.add(attributes)
        memoryStats.add(geometries)
        memoryStats.add(indexAttributes)
        memoryStats.add(indirectStorageAttributes)
        memoryStats.add(programs)
        memoryStats.add(readbackBuffers)
        memoryStats.add(renderTargets)
        memoryStats.add(storageAttributes)
        memoryStats.add(textures)
        memoryStats.add(uniformBuffers)
    }

    /// Adds the current memory total to the graph.
    public func updateGraph(_ inspector: Inspector) {
        guard let memory = inspector.getRenderer()?.memoryInfo else { return }
        graph.addPoint(lineId: "total", value: memory.total)
        if graph.limit == 0 {
            graph.limit = 1
        }
        graph.update()
    }

    /// Updates the memory rows.
    public func updateText(_ inspector: Inspector) {
        guard let memory = inspector.getRenderer()?.memoryInfo else { return }
        setItemCellText(memoryStats, 2, formatBytes(memory.total))
        setItemCellText(attributes, 1, String(memory.attributes))
        setItemCellText(attributes, 2, formatBytes(memory.attributesSize))
        setItemCellText(geometries, 1, String(memory.geometries))
        setItemCellText(indexAttributes, 1, String(memory.indexAttributes))
        setItemCellText(indexAttributes, 2, formatBytes(memory.indexAttributesSize))
        setItemCellText(indirectStorageAttributes, 1, String(memory.indirectStorageAttributes))
        setItemCellText(indirectStorageAttributes, 2, formatBytes(memory.indirectStorageAttributesSize))
        setItemCellText(programs, 1, String(memory.programs))
        setItemCellText(programs, 2, formatBytes(memory.programsSize))
        setItemCellText(readbackBuffers, 1, String(memory.readbackBuffers))
        setItemCellText(readbackBuffers, 2, formatBytes(memory.readbackBuffersSize))
        setItemCellText(renderTargets, 1, String(memory.renderTargets))
        setItemCellText(storageAttributes, 1, String(memory.storageAttributes))
        setItemCellText(storageAttributes, 2, formatBytes(memory.storageAttributesSize))
        setItemCellText(textures, 1, String(memory.textures))
        setItemCellText(textures, 2, formatBytes(memory.texturesSize))
        setItemCellText(uniformBuffers, 1, String(memory.uniformBuffers))
        setItemCellText(uniformBuffers, 2, formatBytes(memory.uniformBuffersSize))
    }
}

// MARK: - Console tab

/// The Console tab with filters, badges, and message deduplication.
@MainActor
public final class Console: InspectorTabBase {
    private final class LastMessage {
        let type: String
        let text: String
        var count: Int
        let element: InspectorElement
        let countBadge: InspectorElement

        init(type: String, text: String, count: Int, element: InspectorElement, countBadge: InspectorElement) {
            self.type = type
            self.text = text
            self.count = count
            self.element = element
            self.countBadge = countBadge
        }
    }

    /// The active message filters.
    public var filters: [String: Bool] = ["info": true, "warn": true, "error": true]
    /// The lowercase filter text.
    public var filterText: String = ""
    /// The unread error count.
    public var unreadErrors: Int = 0
    /// The unread warning count.
    public var unreadWarns: Int = 0
    /// The tab badge container.
    public let tabBadgeContainer: InspectorElement
    /// The tab error badge.
    public let tabErrorBadge: InspectorElement
    /// The tab warning badge.
    public let tabWarnBadge: InspectorElement
    /// The log container element.
    public let logContainer: InspectorElement
    /// The filter input.
    public let filterInput: InspectorElement
    private var toggleErrorBadge: InspectorElement?
    private var toggleWarnBadge: InspectorElement?
    private var toggleBadgeContainer: InspectorElement?
    private var lastMessage: LastMessage?

    /// Creates the Console tab.
    public init(options: TabOptions = TabOptions()) {
        self.tabBadgeContainer = InspectorElement(tag: "span", className: "tab-badge-container")
        self.tabErrorBadge = InspectorElement(tag: "span", className: "tab-badge error")
        self.tabWarnBadge = InspectorElement(tag: "span", className: "tab-badge warn")
        self.logContainer = InspectorElement(tag: "div", className: "console-log")
        self.filterInput = InspectorElement(tag: "input", className: "console-filter-input")
        super.init("Console", options: options)
        tabErrorBadge.style.display = "none"
        tabWarnBadge.style.display = "none"
        tabBadgeContainer.appendChild(tabErrorBadge)
        tabBadgeContainer.appendChild(tabWarnBadge)
        button.appendChild(tabBadgeContainer)
        buildHeader()
        content.appendChild(logContainer)
    }

    private func buildHeader() {
        let header = InspectorElement(tag: "div", className: "toolbar")
        filterInput.setAttribute("type", "text")
        filterInput.setAttribute("placeholder", "Filter...")
        filterInput.addEventListener("input") { [weak self] _ in
            guard let self else { return }
            self.filterText = self.filterInput.value.lowercased()
            self.applyFilters()
        }
        let copyButton = InspectorElement(tag: "button", className: "console-copy-button")
        copyButton.title = "Copy all"
        copyButton.innerHTML =
            #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="9" y="9" width="13" height="13" rx="2" ry="2"></rect><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"></path></svg>"#
        copyButton.addEventListener("click") { [weak self, weak copyButton] _ in
            guard let self, let copyButton else { return }
            self.copyAll(copyButton)
        }
        let buttonsGroup = InspectorElement(tag: "div", className: "console-buttons-group")
        for type in ["info", "warn", "error"] {
            let label = InspectorElement(tag: "label", className: "custom-checkbox")
            let colorName: String
            switch type {
            case "warn": colorName = "var(--color-yellow)"
            case "error": colorName = "var(--color-red)"
            default: colorName = "var(--text-primary)"
            }
            label.style.setProperty("color", colorName)
            let checkbox = InspectorElement(tag: "input", className: "")
            checkbox.setAttribute("type", "checkbox")
            checkbox.isChecked = filters[type] ?? true
            checkbox.dataset["type"] = type
            checkbox.addEventListener("change") { [weak self, weak checkbox] _ in
                guard let self, let checkbox else { return }
                let targetType = checkbox.dataset["type"] ?? ""
                if self.filters[targetType] != nil {
                    self.filters[targetType] = checkbox.isChecked
                    self.applyFilters()
                }
            }
            let checkmark = InspectorElement(tag: "span", className: "checkmark")
            let labelText = InspectorElement(tag: "span", className: "checkbox-text")
            labelText.textContent = type.prefix(1).uppercased() + type.dropFirst()
            label.appendChild(checkbox)
            label.appendChild(checkmark)
            label.appendChild(labelText)
            buttonsGroup.appendChild(label)
        }
        buttonsGroup.appendChild(copyButton)
        header.appendChild(filterInput)
        header.appendChild(buttonsGroup)
        content.appendChild(header)
    }

    /// Applies the type and text filters.
    public func applyFilters() {
        for message in logContainer.querySelectorAll(".log-message") {
            let type = message.dataset["type"] ?? ""
            let text = (message.dataset["rawText"] ?? "").lowercased()
            let showByType = filters[type] ?? false
            let showByText = text.contains(filterText)
            message.classList.toggle("hidden", !(showByType && showByText))
        }
    }

    /// Copies visible messages to the clipboard.
    public func copyAll(_ button: InspectorElement) {
        let messages = logContainer.querySelectorAll(".log-message").filter { !$0.classList.contains("hidden") }
        let text = messages.map { $0.dataset["rawText"] ?? "" }.joined(separator: "\n")
        inspectorCopyToClipboard(text)
        button.classList.add("copied")
        Task { [weak button] in
            try? await Task.sleep(nanoseconds: 350_000_000)
            button?.classList.remove("copied")
        }
    }

    /// Returns the icon for a message type.
    public func getIcon(_ type: String, _ subType: String) -> String? {
        if subType == "tip" { return "💭" }
        if subType == "tsl" { return "✨" }
        if subType == "webgpurenderer" { return "🎨" }
        if type == "warn" { return "⚠️" }
        if type == "error" { return "🔴" }
        if type == "info" { return "ℹ️" }
        return nil
    }

    private func extractPrefix(_ text: String) -> (short: String, remainder: String)? {
        guard let colon = text.firstIndex(of: ":") else { return nil }
        let prefix = String(text[..<colon])
        guard !prefix.isEmpty else { return nil }
        guard prefix.allSatisfy({ $0.isLetter || $0.isNumber || $0 == "_" || $0 == "." }) else { return nil }
        let afterColon = text.index(after: colon)
        guard afterColon < text.endIndex, text[afterColon].isWhitespace else { return nil }
        let contentStart = text.index(after: afterColon)
        let parts = prefix.split(separator: ".").map(String.init)
        let short = (parts.count > 1 ? parts.last ?? prefix : prefix) + ":"
        return (short, String(text[contentStart...]))
    }

    private func formatMessage(_ type: String, _ text: String) -> [InspectorElement] {
        var elements: [InspectorElement] = []
        var content = text
        if let prefix = extractPrefix(text) {
            let prefixSpan = InspectorElement(tag: "span", className: "log-prefix")
            prefixSpan.textContent = prefix.short
            elements.append(prefixSpan)
            content = prefix.remainder
        }
        var tokens: [String] = []
        var buffer = ""
        var quote: Character?
        var quoted = ""
        for character in content {
            if let activeQuote = quote {
                quoted.append(character)
                if character == activeQuote {
                    tokens.append(quoted)
                    quoted = ""
                    quote = nil
                }
            } else if character == "\"" || character == "'" || character == "`" {
                if !buffer.isEmpty {
                    tokens.append(buffer)
                    buffer = ""
                }
                quote = character
                quoted = String(character)
            } else {
                buffer.append(character)
            }
        }
        if !quoted.isEmpty {
            tokens.append(buffer + quoted)
            buffer = ""
        }
        if !buffer.isEmpty {
            tokens.append(buffer)
        }
        let parts = tokens.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        for (index, part) in parts.enumerated() {
            let isCode =
                part.count >= 2 && (part.first == "\"" || part.first == "'" || part.first == "`")
                && part.last == part.first
            let element = InspectorElement(tag: "span", className: isCode ? "log-code" : "")
            var value = isCode ? String(part.dropFirst().dropLast()) : part
            if !isCode {
                if index > 0 { value = " " + value }
                if index < parts.count - 1 { value += " " }
            }
            element.textContent = value
            elements.append(element)
        }
        return elements
    }

    /// Sets the active state and clears unread messages when active.
    public override func setActive(_ isActive: Bool) {
        super.setActive(isActive)
        if isActive {
            clearUnread()
        }
    }

    /// Updates unread counts when the console becomes active.
    public override func update(inspector: Inspector) {
        if tab.isActive, unreadErrors > 0 || unreadWarns > 0 {
            clearUnread()
        }
    }

    /// Clears the unread error and warning counts.
    public func clearUnread() {
        unreadErrors = 0
        unreadWarns = 0
        updateBadges()
    }

    private func ensureToggleBadges() {
        guard let profiler else { return }
        if let existingContainer = profiler.toggleButton.querySelector(".console-badge-container"),
            let errorBadge = profiler.toggleButton.querySelectorAll(".console-badge").first(where: {
                $0.classList.contains("error")
            }),
            let warnBadge = profiler.toggleButton.querySelectorAll(".console-badge").first(where: {
                $0.classList.contains("warn")
            })
        {
            toggleBadgeContainer = existingContainer
            toggleErrorBadge = errorBadge
            toggleWarnBadge = warnBadge
            return
        }
        if toggleBadgeContainer == nil {
            let container = InspectorElement(tag: "span", className: "console-badge-container")
            let errorBadge = InspectorElement(tag: "span", className: "console-badge error")
            errorBadge.style.display = "none"
            errorBadge.textContent = "0"
            let warnBadge = InspectorElement(tag: "span", className: "console-badge warn")
            warnBadge.style.display = "none"
            warnBadge.textContent = "0"
            container.appendChild(errorBadge)
            container.appendChild(warnBadge)
            profiler.toggleButton.appendChild(container)
            toggleBadgeContainer = container
            toggleErrorBadge = errorBadge
            toggleWarnBadge = warnBadge
        }
    }

    /// Updates the unread badges.
    public func updateBadges() {
        ensureToggleBadges()
        let errorText = unreadErrors > 99 ? "+99" : String(unreadErrors)
        let warnText = unreadWarns > 99 ? "+99" : String(unreadWarns)
        if let toggleErrorBadge {
            toggleErrorBadge.textContent = errorText
            toggleErrorBadge.style.display = unreadErrors > 0 ? "" : "none"
        }
        if let toggleWarnBadge {
            toggleWarnBadge.textContent = warnText
            toggleWarnBadge.style.display = unreadWarns > 0 ? "" : "none"
        }
        tabErrorBadge.textContent = errorText
        tabErrorBadge.style.display = unreadErrors > 0 ? "" : "none"
        tabWarnBadge.textContent = warnText
        tabWarnBadge.style.display = unreadWarns > 0 ? "" : "none"
    }

    /// Adds a message to the log.
    public func addMessage(_ type: String, _ text: String) {
        if let last = lastMessage, last.type == type, last.text == text {
            last.count += 1
            last.countBadge.textContent = String(last.count)
            last.countBadge.style.display = ""
        } else {
            let message = InspectorElement(tag: "div", className: "log-message \(type)")
            message.dataset["type"] = type
            message.dataset["rawText"] = text
            let countBadge = InspectorElement(tag: "span", className: "log-count-badge")
            countBadge.style.display = "none"
            message.appendChild(countBadge)
            var icon: String?
            if let prefix = extractPrefix(text) {
                let subtype = prefix.short.trimmingCharacters(in: CharacterSet(charactersIn: ":")).lowercased()
                icon = getIcon(type, subtype)
            }
            if let icon {
                let iconSpan = InspectorElement(tag: "span", className: "log-icon")
                iconSpan.textContent = icon
                message.appendChild(iconSpan)
            }
            let body = InspectorElement(tag: "span", className: "log-body")
            for part in formatMessage(type, text) {
                body.appendChild(part)
            }
            message.appendChild(body)
            let showByType = filters[type] ?? true
            let showByText = text.lowercased().contains(filterText)
            message.classList.toggle("hidden", !(showByType && showByText))
            logContainer.appendChild(message)
            if logContainer.children.count > 200 {
                if let first = logContainer.firstChild {
                    logContainer.removeChild(first)
                    if lastMessage?.element === first {
                        lastMessage = nil
                    }
                }
            }
            lastMessage = LastMessage(type: type, text: text, count: 1, element: message, countBadge: countBadge)
        }
        if !tab.isActive {
            if type == "error" {
                unreadErrors += 1
                updateBadges()
            } else if type == "warn" {
                unreadWarns += 1
                updateBadges()
            }
        }
    }
}

// MARK: - Parameters

/// Options for the Parameters tab.
@ThreeMemberwiseInit
public struct ParametersOptions: Sendable, Equatable {
    /// The optional tab title.
    @ThreeInit(default: nil)
    public var name: String?
    /// Whether the tab can detach.
    @ThreeInit(default: true)
    public var allowDetach: Bool
    /// Whether the tab is a builtin tab.
    @ThreeInit(default: false)
    public var builtin: Bool
    /// The builtin icon markup.
    @ThreeInit(default: nil)
    public var icon: String?
}

/// A bound parameter editor returned by a parameters group.
@MainActor
public final class ParameterEditor {
    /// The control.
    public let control: Value
    /// The label span.
    public let label: InspectorValueSpan
    /// The list row.
    public let item: Item
    private let getter: (() -> Any?)?
    private var listenTask: Task<Void, Never>?
    /// The info icon attached to the editor.
    public private(set) var infoIcon: InspectorInfoIcon?

    init(control: Value, label: InspectorValueSpan, item: Item, getter: (() -> Any?)?) {
        self.control = control
        self.label = label
        self.item = item
        self.getter = getter
    }

    /// The editor root element.
    public var domElement: InspectorElement { control.domElement }

    /// Sets the parameter label.
    @discardableResult
    public func name(_ name: String) -> Self {
        if let button = control as? ValueButton {
            button.text = name
            return self
        }
        setText(label, name)
        item.setValue(0, label)
        item.itemRow.children.first?.title = name
        return self
    }

    /// Adds an info icon to the parameter.
    @discardableResult
    public func info(_ text: String) -> Self {
        if let button = control as? ValueButton {
            if let buttonNode = button.domElement.firstChild {
                infoIcon = ThreeHelpers.info(buttonNode, text)
            }
        } else {
            infoIcon = ThreeHelpers.info(label, text)
        }
        return self
    }

    /// Keeps the control synchronized with the bound property.
    @discardableResult
    public func listen() -> Self {
        listenTask?.cancel()
        guard let getter else { return self }
        listenTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let propertyValue = getter()
                if !inspectorValuesEqual(self.getValue(), propertyValue) {
                    _ = self.control.setValue(propertyValue)
                }
                try? await Task.sleep(nanoseconds: 16_000_000)
            }
        }
        return self
    }

    /// Stops synchronizing the control with the bound property.
    @discardableResult
    public func stopListening() -> Self {
        listenTask?.cancel()
        listenTask = nil
        return self
    }

    /// Registers the debounced change callback.
    @discardableResult
    public func onChange(_ callback: @escaping (Any?) -> Void) -> Self {
        control.onChange(callback)
        return self
    }

    /// Sets the control value and dispatches a change event.
    @discardableResult
    public func setValue(_ value: Any?) -> Self {
        _ = control.setValue(value)
        return self
    }

    /// Returns the control value.
    public func getValue() -> Any? {
        control.getValue()
    }
}

/// One registered parameter row.
@MainActor
public struct ParameterRecord {
    /// The bound object.
    public let object: AnyObject?
    /// The property key or label.
    public let key: String
    /// The editor.
    public let editor: ParameterEditor
    /// The row item.
    public let subItem: Item
}

/// A collapsible group of parameters.
///
/// ```js
/// const group = parameters.createGroup( 'Transform' );
/// group.add( object, 'visible' ).name( 'Visible' );
/// ```
///
/// ```swift
/// let group = parameters.createGroup("Transform")
/// group.addBoolean(object, \.visible).name("Visible")
/// ```
@MainActor
public final class ParametersGroup {
    /// The owning parameters tab.
    public weak var parameters: Parameters?
    /// The group item.
    public let paramList: Item
    /// The registered parameter records.
    public var objects: [ParameterRecord] = []

    /// Creates a parameters group.
    public init(parameters: Parameters?, name: String) {
        self.parameters = parameters
        self.paramList = Item(name)
        _ = paramList.setCollapsible(true)
    }

    /// Closes the group.
    @discardableResult
    public func close() -> Self {
        paramList.close()
        return self
    }

    /// Renames the group.
    @discardableResult
    public func name(_ name: String) -> Self {
        paramList.setValue(0, name)
        return self
    }

    /// Shows the group.
    @discardableResult
    public func show() -> Self {
        paramList.show()
        return self
    }

    /// Hides the group.
    @discardableResult
    public func hide() -> Self {
        paramList.hide()
        return self
    }

    /// Adds a nested folder.
    public func addFolder(_ name: String) -> ParametersGroup {
        let group = ParametersGroup(parameters: parameters, name: name)
        paramList.add(group.paramList)
        return group
    }

    private func makeEditor(
        name: String,
        control: Value,
        boundObject: AnyObject?,
        key: String,
        getter: (() -> Any?)?,
        isButton: Bool = false,
    ) -> ParameterEditor {
        let label = createValueSpan()
        setText(label, name)
        let item: Item
        if isButton {
            item = Item(control.domElement)
            item.itemRow.children.first?.style.gridColumn = "1 / -1"
        } else {
            item = Item(label, control.domElement)
        }
        item.itemRow.classList.add("actionable")
        paramList.add(item)
        control.addEventListener("show") { [weak item] _ in
            item?.show()
        }
        control.addEventListener("hide") { [weak item] _ in
            item?.hide()
        }
        let editor = ParameterEditor(control: control, label: label, item: item, getter: getter)
        objects.append(ParameterRecord(object: boundObject, key: key, editor: editor, subItem: item))
        return editor
    }

    /// Adds a string parameter.
    @discardableResult
    public func addString(
        name: String? = nil,
        get: @escaping () -> String,
        set: @escaping (String) -> Void,
    ) -> ParameterEditor {
        let label = name ?? "String"
        let control = ValueString(value: get())
        let editor = makeEditor(name: label, control: control, boundObject: nil, key: label, getter: { get() })
        control.addEventListener("change") { [weak control] value in
            if let string = value as? String {
                set(string)
            } else if let control {
                set(control.getValue())
            }
        }
        return editor
    }

    /// Adds a boolean parameter.
    @discardableResult
    public func addBoolean(
        name: String? = nil,
        get: @escaping () -> Bool,
        set: @escaping (Bool) -> Void,
    ) -> ParameterEditor {
        let label = name ?? "Boolean"
        let control = ValueCheckbox(value: get())
        let editor = makeEditor(name: label, control: control, boundObject: nil, key: label, getter: { get() })
        control.addEventListener("change") { value in
            if let boolValue = value as? Bool {
                set(boolValue)
            } else {
                set(control.getValue())
            }
        }
        control.label.addEventListener("click") { [weak control] _ in
            guard let control else { return }
            control.checkbox.isChecked.toggle()
            control.checkbox.dispatchEvent(InspectorEvent(type: "change"))
        }
        editor.item.itemRow.addEventListener("click") { [weak control, weak editor] event in
            guard let control, let editor else { return }
            var node: InspectorElement? = event.target
            while let element = node {
                if element === control.label || element === editor.domElement { return }
                node = element.parent
            }
            control.checkbox.isChecked.toggle()
            control.checkbox.dispatchEvent(InspectorEvent(type: "change"))
        }
        return editor
    }

    /// Adds a numeric input parameter.
    @discardableResult
    public func addNumber(
        name: String? = nil,
        get: @escaping () -> Double,
        set: @escaping (Double) -> Void,
        min: Double = -.infinity,
        max: Double = .infinity,
        step: Double = 0.1,
    ) -> ParameterEditor {
        let label = name ?? "Number"
        let control = ValueNumber(options: ValueNumberOptions(value: get(), step: step, min: min, max: max))
        let editor = makeEditor(name: label, control: control, boundObject: nil, key: label, getter: { get() })
        control.addEventListener("change") { value in
            if let number = value as? Double {
                set(number)
            } else {
                set(control.getValue())
            }
        }
        return editor
    }

    /// Adds a slider parameter.
    @discardableResult
    public func addSlider(
        name: String? = nil,
        get: @escaping () -> Double,
        set: @escaping (Double) -> Void,
        min: Double = 0,
        max: Double = 1,
        step: Double = 0.01,
    ) -> ParameterEditor {
        let label = name ?? "Slider"
        let control = ValueSlider(options: ValueSliderOptions(value: get(), min: min, max: max, step: step))
        let editor = makeEditor(name: label, control: control, boundObject: nil, key: label, getter: { get() })
        control.addEventListener("change") { value in
            if let number = value as? Double {
                set(number)
            } else {
                set(control.getValue())
            }
        }
        return editor
    }

    /// Adds a select parameter.
    @discardableResult
    public func addSelect(
        name: String? = nil,
        get: @escaping () -> String,
        set: @escaping (String) -> Void,
        options: ValueSelectOptions,
    ) -> ParameterEditor {
        let label = name ?? "Select"
        let control = ValueSelect(options: ValueSelectConfiguration(options: options, value: get()))
        let editor = makeEditor(name: label, control: control, boundObject: nil, key: label, getter: { get() })
        control.addEventListener("change") { value in
            if let string = value as? String {
                set(string)
            } else {
                let selected: String? = control.getValue()
                if let selected {
                    set(selected)
                }
            }
        }
        return editor
    }

    /// Adds a color parameter stored as a CSS hex string.
    @discardableResult
    public func addColor(
        name: String? = nil,
        get: @escaping () -> String,
        set: @escaping (String) -> Void,
    ) -> ParameterEditor {
        let label = name ?? "Color"
        let control = ValueColor(value: get())
        let editor = makeEditor(name: label, control: control, boundObject: nil, key: label, getter: { get() })
        control.addEventListener("change") { _ in
            set(String(format: "#%06x", control.getValue()))
        }
        return editor
    }

    /// Adds a color parameter stored as a `Color` value.
    @discardableResult
    public func addColorValue(
        name: String? = nil,
        get: @escaping () -> Color,
        set: @escaping (Color) -> Void,
    ) -> ParameterEditor {
        let label = name ?? "Color"
        let control = ValueColor(value: get())
        let editor = makeEditor(name: label, control: control, boundObject: nil, key: label, getter: { get() })
        control.addEventListener("change") { _ in
            set(control.getColor())
        }
        return editor
    }

    /// Adds a button.
    @discardableResult
    public func addButton(name: String, action: @escaping () -> Void) -> ParameterEditor {
        let control = ValueButton(text: name, value: action)
        return makeEditor(name: name, control: control, boundObject: nil, key: name, getter: nil, isButton: true)
    }

    /// Adds a string parameter bound to a writable key path.
    @discardableResult
    public func addString<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, String>) -> ParameterEditor
    {
        addString(
            name: parameterLabel(keyPath),
            get: { object[keyPath: keyPath] },
            set: { object[keyPath: keyPath] = $0 },
        )
    }

    /// Adds a boolean parameter bound to a writable key path.
    @discardableResult
    public func addBoolean<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, Bool>) -> ParameterEditor {
        addBoolean(
            name: parameterLabel(keyPath),
            get: { object[keyPath: keyPath] },
            set: { object[keyPath: keyPath] = $0 },
        )
    }

    /// Adds a numeric parameter bound to a writable key path.
    @discardableResult
    public func addNumber<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, Double>,
        min: Double = -.infinity,
        max: Double = .infinity,
        step: Double = 0.1,
    ) -> ParameterEditor {
        addNumber(
            name: parameterLabel(keyPath),
            get: { object[keyPath: keyPath] },
            set: { object[keyPath: keyPath] = $0 },
            min: min,
            max: max,
            step: step,
        )
    }

    /// Adds a numeric parameter bound to a writable `CGFloat` key path.
    @discardableResult
    public func addNumber<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, CGFloat>,
        min: Double = -.infinity,
        max: Double = .infinity,
        step: Double = 0.1,
    ) -> ParameterEditor {
        addNumber(
            name: parameterLabel(keyPath),
            get: { Double(object[keyPath: keyPath]) },
            set: { object[keyPath: keyPath] = CGFloat($0) },
            min: min,
            max: max,
            step: step,
        )
    }

    /// Adds a slider parameter bound to a writable key path.
    @discardableResult
    public func addSlider<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, Double>,
        min: Double = 0,
        max: Double = 1,
        step: Double = 0.01,
    ) -> ParameterEditor {
        addSlider(
            name: parameterLabel(keyPath),
            get: { object[keyPath: keyPath] },
            set: { object[keyPath: keyPath] = $0 },
            min: min,
            max: max,
            step: step,
        )
    }

    /// Adds a slider parameter bound to a writable `CGFloat` key path.
    @discardableResult
    public func addSlider<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, CGFloat>,
        min: Double = 0,
        max: Double = 1,
        step: Double = 0.01,
    ) -> ParameterEditor {
        addSlider(
            name: parameterLabel(keyPath),
            get: { Double(object[keyPath: keyPath]) },
            set: { object[keyPath: keyPath] = CGFloat($0) },
            min: min,
            max: max,
            step: step,
        )
    }

    /// Adds a select parameter bound to a writable key path.
    @discardableResult
    public func addSelect<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, String>,
        options: ValueSelectOptions,
    ) -> ParameterEditor {
        addSelect(
            name: parameterLabel(keyPath),
            get: { object[keyPath: keyPath] },
            set: { object[keyPath: keyPath] = $0 },
            options: options,
        )
    }

    /// Adds a color parameter bound to a writable string key path.
    @discardableResult
    public func addColor<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, String>) -> ParameterEditor {
        addColor(
            name: parameterLabel(keyPath),
            get: { object[keyPath: keyPath] },
            set: { object[keyPath: keyPath] = $0 },
        )
    }

    /// Adds a color parameter bound to a writable `Color` key path.
    @discardableResult
    public func addColor<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, Color>) -> ParameterEditor {
        addColorValue(
            name: parameterLabel(keyPath),
            get: { object[keyPath: keyPath] },
            set: { object[keyPath: keyPath] = $0 },
        )
    }

    /// Adds a button bound to a writable function key path.
    @discardableResult
    public func addButton<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, () -> Void>,
        title: String? = nil,
    ) -> ParameterEditor {
        let label = title ?? parameterLabel(keyPath)
        return addButton(name: label) {
            object[keyPath: keyPath]()
        }
    }

    /// Adds a string parameter bound to a writable key path.
    @discardableResult
    public func add<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, String>) -> ParameterEditor {
        addString(object, keyPath)
    }

    /// Adds a boolean parameter bound to a writable key path.
    @discardableResult
    public func add<T: AnyObject>(_ object: T, _ keyPath: ReferenceWritableKeyPath<T, Bool>) -> ParameterEditor {
        addBoolean(object, keyPath)
    }

    /// Adds a numeric parameter bound to a writable key path.
    @discardableResult
    public func add<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, Double>,
        min: Double = -.infinity,
        max: Double = .infinity,
    ) -> ParameterEditor {
        addNumber(object, keyPath, min: min, max: max)
    }

    /// Adds a numeric parameter bound to a writable `CGFloat` key path.
    @discardableResult
    public func add<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, CGFloat>,
        min: Double = -.infinity,
        max: Double = .infinity,
    ) -> ParameterEditor {
        addNumber(object, keyPath, min: min, max: max)
    }

    /// Adds a select parameter bound to a writable key path.
    @discardableResult
    public func add<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, String>,
        options: ValueSelectOptions,
    ) -> ParameterEditor {
        addSelect(object, keyPath, options: options)
    }

    /// Adds a color parameter bound to a writable string key path.
    @discardableResult
    public func add<T: AnyObject>(
        _ object: T,
        _ keyPath: ReferenceWritableKeyPath<T, String>,
        isColor: Bool,
    ) -> ParameterEditor {
        addColor(object, keyPath)
    }
}

/// The Parameters tab with inspector parameter groups.
///
/// ```js
/// const parameters = new Parameters( { builtin: true } );
/// const group = parameters.createGroup( 'Renderer' );
/// group.add( renderer, 'toneMapping' ).name( 'Tone Mapping' );
/// ```
///
/// ```swift
/// let parameters = Parameters(options: ParametersOptions(builtin: true))
/// let group = parameters.createGroup("Renderer")
/// group.addNumber(renderer, \.toneMappingExposure).name("Exposure")
/// ```
@MainActor
open class Parameters: InspectorTabBase {
    /// The parameter list.
    public let paramList: List
    /// The parameter groups.
    public var groups: [ParametersGroup] = []

    /// Creates the Parameters tab.
    public init(options: ParametersOptions = ParametersOptions()) {
        self.paramList = List("Property", "Value")
        super.init(
            options.name ?? "Parameters",
            options: TabOptions(allowDetach: options.allowDetach, builtin: options.builtin, icon: options.icon),
        )
        paramList.domElement.classList.add("parameters")
        paramList.setGridStyle("minmax(0, .5fr) minmax(0, 1fr)")
        paramList.domElement.style.minWidth = "300px"
        let scrollWrapper = InspectorElement(tag: "div", className: "list-scroll-wrapper")
        scrollWrapper.appendChild(paramList.domElement)
        content.appendChild(scrollWrapper)
    }

    /// Creates a group and adds it to the list.
    public func createGroup(_ name: String) -> ParametersGroup {
        let group = ParametersGroup(parameters: self, name: name)
        paramList.add(group.paramList)
        groups.append(group)
        return group
    }
}

// MARK: - Settings tab

/// An extension description shown in the Settings tab.
@ThreeMemberwiseInit
public struct InspectorExtensionDescriptor: Sendable, Equatable {
    /// The extension name.
    public let name: String
    /// The extension source URL.
    public let url: String
}

/// A registered extension entry.
@MainActor
public final class InspectorExtension {
    /// The extension name.
    public let name: String
    /// The extension source URL.
    public var url: String
    /// Whether the extension is active.
    public var active: Bool
    /// Whether the extension is loaded.
    public var loaded: Bool
    /// The extension tab.
    public var tab: Extension?
    /// The settings checkbox editor.
    public var ui: ParameterEditor?
    /// The extension factory.
    public var factory: (() -> Extension)?

    /// Creates an extension entry.
    public init(name: String, url: String, factory: (() -> Extension)? = nil) {
        self.name = name
        self.url = url
        self.active = false
        self.loaded = false
        self.factory = factory
    }
}

struct InspectorSettingsState: Sendable, Equatable {
    var forceWebGL: Bool
    var captureStackTrace: Bool
    var activeExtensions: [String: [String: String]]
    var storage: String

    var dictionary: [String: Any] {
        [
            "forceWebGL": forceWebGL,
            "captureStackTrace": captureStackTrace,
            "activeExtensions": activeExtensions,
            "storage": storage,
        ]
    }
}

@MainActor
private final class SettingsOverdrawBinding {
    weak var inspector: Inspector?
    private var stored: Bool = false

    var overdraw: Bool {
        get { inspector?.overdraw ?? stored }
        set {
            stored = newValue
            inspector?.overdraw = newValue
        }
    }
}

/// The Settings tab with renderer options, overdraw, storage, and extensions.
///
/// ```js
/// const settings = new Settings();
/// settings.setActiveExtension( 'Color Grading', true );
/// ```
///
/// ```swift
/// let settings = Settings()
/// settings.setActiveExtension("Color Grading", true)
/// ```
@MainActor
public final class Settings: Parameters {
    /// The built-in extension descriptors.
    public static let builtInExtensions: [InspectorExtensionDescriptor] = [
        InspectorExtensionDescriptor(name: "Color Grading", url: "../extensions/color-grading/ColorGrading.js"),
        InspectorExtensionDescriptor(name: "TSL Graph", url: "../extensions/tsl-graph/TSLGraphEditor.js"),
    ]
    /// A handler that runs when a setting requires an application reload.
    public static var reloadHandler: (() -> Void)?

    /// The extension entries keyed by name.
    public var extensions: [String: InspectorExtension] = [:]
    private static var sharedState: InspectorSettingsState?
    private var isInitialized: Bool = false
    private var customDescriptors: [InspectorExtensionDescriptor] = []
    private var extensionFactories: [String: () -> Extension] = [:]
    private var extensionsGroup: ParametersGroup?
    private var storageGroup: ParametersGroup?
    private let overdrawBinding = SettingsOverdrawBinding()

    private static func loadState() -> InspectorSettingsState {
        if let sharedState {
            return sharedState
        }
        let stored = getItem("settings")
        let forceWebGL = stored["forceWebGL"] as? Bool ?? false
        let captureStackTrace = stored["captureStackTrace"] as? Bool ?? false
        let activeExtensions = stored["activeExtensions"] as? [String: [String: String]] ?? [:]
        let storage = stored["storage"] as? String ?? "url"
        let state = InspectorSettingsState(
            forceWebGL: forceWebGL,
            captureStackTrace: captureStackTrace,
            activeExtensions: activeExtensions,
            storage: storage,
        )
        sharedState = state
        return state
    }

    private static func mutateState(_ body: (inout InspectorSettingsState) -> Void) {
        var state = loadState()
        body(&state)
        sharedState = state
    }

    private static func saveState() {
        let state = loadState()
        setItem("settings", state.dictionary)
    }

    private static func forceWebGL(_ enable: Bool) {
        if enable {
            ThreeCore.warnOnce("THREE.Inspector: The Metal renderer does not provide a WebGL backend.")
        }
    }

    /// Creates the Settings tab.
    public init() {
        super.init(options: ParametersOptions(name: "Settings"))
        let overdrawBinding = self.overdrawBinding
        let rendererGroup = createGroup("Renderer")
        let forceEditor = rendererGroup.addBoolean(
            name: "Force WebGL",
            get: { Settings.loadState().forceWebGL },
            set: { enable in
                Settings.mutateState { $0.forceWebGL = enable }
                Settings.forceWebGL(enable)
                Settings.saveState()
                Settings.reloadHandler?()
            },
        )
        _ = forceEditor.name("Force WebGL")
        let stackEditor = rendererGroup.addBoolean(
            name: "Capture Stack Trace",
            get: { Settings.loadState().captureStackTrace },
            set: { enable in
                Settings.mutateState { $0.captureStackTrace = enable }
                Settings.saveState()
                Settings.reloadHandler?()
            },
        )
        _ = stackEditor.name("Capture Stack Trace")
        let modesGroup = createGroup("Render Modes")
        _ = modesGroup.addBoolean(
            name: "Overdraw",
            get: { overdrawBinding.overdraw },
            set: { enable in
                overdrawBinding.overdraw = enable
            },
        ).name("Overdraw").info("Shows how many times each pixel is shaded.")
    }

    /// Initializes the extensions and storage groups.
    public override func initialize(inspector: Inspector) {
        guard !isInitialized else { return }
        isInitialized = true
        overdrawBinding.inspector = inspector
        let extensionsGroup = createGroup("Extensions")
        self.extensionsGroup = extensionsGroup
        let storageGroup = createGroup("Storage")
        self.storageGroup = storageGroup
        _ = storageGroup.addSelect(
            name: "Save Settings",
            get: { Settings.loadState().storage },
            set: { value in
                Settings.mutateState { $0.storage = value }
                Settings.saveState()
            },
            options: .map(["URL Session": "url", "Keep across Origin": "origin"]),
        ).name("Save Settings").info("Chooses how the Inspector saves preferences.")
        _ = storageGroup.addButton(name: "Clear Settings") {
            UserDefaults.standard.removeObject(forKey: "threejs-inspector")
            Settings.sharedState = nil
            Settings.reloadHandler?()
        }.name("Clear Settings")
        for descriptor in allDescriptors() {
            configureExtension(descriptor, in: extensionsGroup)
        }
    }

    private func allDescriptors() -> [InspectorExtensionDescriptor] {
        var result = Settings.builtInExtensions
        for custom in customDescriptors {
            if let index = result.firstIndex(where: { $0.name == custom.name }) {
                result[index] = custom
            } else {
                result.append(custom)
            }
        }
        return result
    }

    private func configureExtension(_ descriptor: InspectorExtensionDescriptor, in group: ParametersGroup) {
        let extensionEntry =
            extensions[descriptor.name] ?? InspectorExtension(name: descriptor.name, url: descriptor.url)
        extensionEntry.url = descriptor.url
        if let factory = extensionFactories[descriptor.name] {
            extensionEntry.factory = factory
        }
        extensions[descriptor.name] = extensionEntry
        let editor = group.addBoolean(
            name: extensionEntry.name,
            get: { [weak extensionEntry] in extensionEntry?.active ?? false },
            set: { [weak self, weak extensionEntry] value in
                guard let self, let extensionEntry else { return }
                _ = self.setActiveExtension(extensionEntry.name, value)
                let isActive = value && extensionEntry.active
                Settings.mutateState { state in
                    if isActive {
                        state.activeExtensions[extensionEntry.name] = [
                            "name": extensionEntry.name, "url": extensionEntry.url,
                        ]
                    } else {
                        state.activeExtensions.removeValue(forKey: extensionEntry.name)
                    }
                }
                self.updateExtensionUI(extensionEntry)
                Settings.saveState()
            },
        )
        extensionEntry.ui = editor
        if Settings.loadState().activeExtensions[extensionEntry.name] != nil {
            _ = editor.control.setValue(true)
        }
    }

    /// Registers an extension factory that the Settings tab can load.
    public func registerExtension(name: String, url: String, factory: @escaping () -> Extension) {
        extensionFactories[name] = factory
        let descriptor = InspectorExtensionDescriptor(name: name, url: url)
        if let index = customDescriptors.firstIndex(where: { $0.name == name }) {
            customDescriptors[index] = descriptor
        } else {
            customDescriptors.append(descriptor)
        }
        if isInitialized {
            if let existing = extensions[name] {
                existing.url = url
                existing.factory = factory
                updateExtensionUI(existing)
            } else if let extensionsGroup {
                configureExtension(descriptor, in: extensionsGroup)
            }
        }
    }

    private func updateExtensionUI(_ extensionEntry: InspectorExtension) {
        guard let editor = extensionEntry.ui else { return }
        let forceActive = extensionEntry.active && Settings.loadState().activeExtensions[extensionEntry.name] == nil
        if forceActive {
            if let checkbox = editor.control as? ValueCheckbox {
                checkbox.checkbox.isChecked = true
            }
            editor.domElement.style.setProperty("--accent-color", "var(--color-green)")
        } else {
            editor.domElement.style.removeProperty("--accent-color")
            if !extensionEntry.active, let checkbox = editor.control as? ValueCheckbox {
                checkbox.checkbox.isChecked = false
            }
        }
    }

    /// Activates or deactivates an extension.
    @discardableResult
    public func setActiveExtension(_ name: String, _ value: Bool) -> Self {
        guard let extensionEntry = extensions[name] else { return self }
        if value {
            loadExtension(extensionEntry)
        } else {
            unloadExtension(extensionEntry)
        }
        updateExtensionUI(extensionEntry)
        return self
    }

    private func loadExtension(_ extensionEntry: InspectorExtension) {
        guard !extensionEntry.active else { return }
        guard let inspector = inspector as? Inspector else { return }
        extensionEntry.active = true
        guard let factory = extensionEntry.factory else {
            extensionEntry.active = false
            extensionEntry.loaded = false
            extensionEntry.tab = nil
            ThreeCore.warnOnce("THREE.Inspector: Extension \(extensionEntry.name) has no registered factory.")
            return
        }
        let extensionTab = factory()
        inspector.addTab(extensionTab)
        extensionEntry.loaded = true
        extensionEntry.tab = extensionTab
        dispatchEvent(Event("extensionadded", details: ["name": extensionEntry.name, "tab": extensionTab]))
    }

    private func unloadExtension(_ extensionEntry: InspectorExtension) {
        guard extensionEntry.active else { return }
        if let inspector = inspector as? Inspector, let tab = extensionEntry.tab {
            inspector.removeTab(tab)
        }
        extensionEntry.active = false
        extensionEntry.loaded = false
        extensionEntry.tab = nil
        dispatchEvent(Event("extensionremoved", details: ["name": extensionEntry.name]))
    }
}

// MARK: - Viewer tab

/// A canvas target model used by the Viewer tab.
///
/// ```js
/// const canvasTarget = new CanvasTarget( canvas );
/// canvasTarget.setSize( 140, 140 );
/// ```
///
/// ```swift
/// let canvasTarget = InspectorCanvasTarget()
/// canvasTarget.setSize(140, 140)
/// ```
@MainActor
public final class InspectorCanvasTarget {
    /// The canvas element.
    public let domElement: InspectorElement
    /// The canvas width in points.
    public private(set) var width: Double = 0
    /// The canvas height in points.
    public private(set) var height: Double = 0
    /// The pixel ratio.
    public private(set) var pixelRatio: Double = 1
    /// A callback invoked when the size changes.
    public var onResize: ((Double, Double) -> Void)?
    /// A callback invoked when cached backend resources must be released.
    public var invalidateHandler: (() -> Void)?
    /// A callback invoked on dispose.
    public var disposeHandler: (() -> Void)?

    /// Creates a canvas target.
    public init(domElement: InspectorElement = InspectorElement(tag: "canvas", className: "")) {
        self.domElement = domElement
    }

    /// Sets the pixel ratio.
    public func setPixelRatio(_ ratio: Double) {
        pixelRatio = ratio
    }

    /// Sets the canvas size.
    public func setSize(_ width: Double, _ height: Double) {
        self.width = width
        self.height = height
        domElement.setAttribute("width", formatNumber(width * pixelRatio))
        domElement.setAttribute("height", formatNumber(height * pixelRatio))
        domElement.style.width = "\(formatNumber(width))px"
        domElement.style.height = "\(formatNumber(height))px"
        onResize?(width, height)
    }

    /// Returns the drawing buffer size.
    public func getDrawingBufferSize() -> CGSize {
        CGSize(width: width * pixelRatio, height: height * pixelRatio)
    }

    /// Releases cached backend resources for the target.
    public func invalidate() {
        invalidateHandler?()
    }

    /// Releases the target.
    public func dispose() {
        disposeHandler?()
        invalidateHandler = nil
        onResize = nil
        disposeHandler = nil
    }
}

/// The display data for one viewer node.
@MainActor
public final class ViewerCanvasData {
    /// The node identifier.
    public let id: String
    /// The node display name.
    public let name: String
    /// The folder path.
    public let path: String
    /// The inspected node.
    public let node: AnyObject?
    /// The canvas element.
    public var domElement: InspectorElement { canvasTarget.domElement }
    /// The canvas target.
    public let canvasTarget: InspectorCanvasTarget
    /// The wrapper element.
    public var wrapperElement: InspectorElement?
    /// The split button.
    public var splitBtn: InspectorElement?
    /// The fullscreen button.
    public var fullscreenBtn: InspectorElement?
    /// The view button.
    public var viewBtn: InspectorElement?

    /// Creates viewer canvas data.
    public init(id: String, name: String, path: String, node: AnyObject?, canvasTarget: InspectorCanvasTarget) {
        self.id = id
        self.name = name
        self.path = path
        self.node = node
        self.canvasTarget = canvasTarget
    }
}

private let viewerSplitIcon =
    #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="1" x2="12" y2="23"></line><polyline points="5 8 1 12 5 16"></polyline><polyline points="19 8 23 12 19 16"></polyline></svg>"#
private let viewerFullscreenIcon =
    #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M8 3H5a2 2 0 0 0-2 2v3m18 0V5a2 2 0 0 0-2-2h-3m0 18h3a2 2 0 0 0 2-2v-3M3 16v3a2 2 0 0 0 2 2h3"/></svg>"#
private let viewerBackIcon =
    #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><line x1="18" y1="6" x2="6" y2="18"></line><line x1="6" y1="6" x2="18" y2="18"></line></svg>"#
private let viewerBackArrowIcon =
    #"<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><line x1="19" y1="12" x2="5" y2="12"></line><polyline points="12 19 5 12 12 5"></polyline></svg>"#

/// The Viewer tab with node thumbnails, fullscreen view, and split mode.
///
/// ```js
/// const viewer = new Viewer();
/// viewer.showNodeView( nodeId );
/// ```
///
/// ```swift
/// let viewer = Viewer()
/// viewer.showNodeView(nodeId)
/// ```
@MainActor
public final class Viewer: InspectorTabBase {
    /// The node list.
    public let nodeList: List
    /// The fullscreen container.
    public let fullViewerContainer: InspectorElement
    /// The scroll wrapper.
    public let scrollWrapper: InspectorElement
    /// The view select.
    public let select: InspectorElement
    /// The back button.
    public let backBtn: InspectorElement
    /// The user-defined nodes root item.
    public let nodes: Item
    /// The items keyed by node identifier.
    public var itemLibrary: [String: Item] = [:]
    /// The folders keyed by path.
    public var folderLibrary: [String: Item] = [:]
    /// The canvas data keyed by node identity.
    public var canvasNodes: [ObjectIdentifier: ViewerCanvasData] = [:]
    /// The canvas data for the current frame.
    public var currentDataList: [ViewerCanvasData] = []
    /// The active fullscreen node identifier.
    public var activeFullNodeId: String?
    /// Whether the saved view must be restored.
    public var pendingRestoreView: Bool = true
    /// Whether split mode is active.
    public var splitActive: Bool = false
    /// The split canvas data.
    public var splitCanvasData: ViewerCanvasData?
    /// Whether split mode shows a fullscreen view.
    public var splitFullscreen: Bool = false
    /// The split position in the range 0 to 1.
    public var splitX: Double = 0.5
    /// The split overlay element.
    public var splitOverlay: InspectorElement?
    /// The split divider line.
    public var splitLine: InspectorElement?
    /// The split canvas element.
    public var splitCanvas: InspectorElement?
    /// The split canvas target.
    public var splitCanvasTarget: InspectorCanvasTarget?
    /// Whether a thumbnail drag is active.
    public var isDraggingThumbnail: Bool = false
    /// The active source canvas during a thumbnail drag.
    public var activeSourceCanvas: InspectorElement?
    /// The active pointer identifiers.
    public var activePointerIds: Set<Int> = []
    /// A callback invoked when the split position changes.
    public var onSplitChange: ((Double) -> Void)?
    /// A callback invoked to render the split canvas.
    public var onSplitRender: ((InspectorCanvasTarget, ViewerCanvasData, Double) -> Void)?
    /// A callback invoked to render a node canvas.
    public var onCanvasRender: ((ViewerCanvasData) -> Void)?
    /// Whether a fullscreen button maximized the profiler.
    public var maximizedByFullscreenButton: Bool = false
    private var resizeToken: UUID?
    private var isDraggingSplitLine: Bool = false

    /// Creates the Viewer tab.
    public init(options: TabOptions = TabOptions()) {
        self.nodeList = List("Viewer", "Name")
        self.fullViewerContainer = InspectorElement(tag: "div", className: "full-viewer-container")
        self.scrollWrapper = InspectorElement(tag: "div", className: "list-scroll-wrapper")
        self.select = InspectorElement(tag: "select", className: "select")
        self.backBtn = InspectorElement(tag: "button", className: "viewer-back-btn")
        self.nodes = Item("User Defined")
        super.init("Viewer", options: options)
        content.style.setProperty("overflow", "hidden")
        let toolbar = InspectorElement(tag: "div", className: "toolbar")
        backBtn.innerHTML = viewerBackArrowIcon
        backBtn.title = "Back"
        backBtn.style.display = "none"
        toolbar.appendChild(backBtn)
        let label = InspectorElement(tag: "span", className: "")
        label.textContent = "View:"
        toolbar.appendChild(label)
        select.style.width = "200px"
        let defaultOption = InspectorElement(tag: "option", className: "")
        defaultOption.value = "list"
        defaultOption.textContent = "List"
        select.appendChild(defaultOption)
        select.value = "list"
        toolbar.appendChild(select)
        nodeList.setGridStyle("150px minmax(200px, 2fr)")
        nodeList.domElement.style.minWidth = "400px"
        content.appendChild(toolbar)
        scrollWrapper.style.setProperty("flex-grow", "1")
        scrollWrapper.style.setProperty("overflow-y", "auto")
        scrollWrapper.style.minHeight = "0"
        scrollWrapper.appendChild(nodeList.domElement)
        content.appendChild(scrollWrapper)
        fullViewerContainer.style.setProperty("touch-action", "none")
        fullViewerContainer.isHidden = true
        content.appendChild(fullViewerContainer)
        _ = nodes.setCollapsible(true)
        nodeList.add(nodes)
        backBtn.addEventListener("click") { [weak self] _ in
            guard let self else { return }
            if self.splitActive {
                self.stopSplitMode()
            }
            self.select.value = "list"
            self.showListView()
            if self.maximizedByFullscreenButton {
                if let profiler = self.profiler, profiler.panel.classList.contains("maximized") {
                    profiler.toggleMaximize()
                }
                self.maximizedByFullscreenButton = false
            }
            self.saveLastView()
        }
        select.addEventListener("change") { [weak self] _ in
            guard let self else { return }
            let value = self.select.value
            if value == "list" {
                self.showListView()
            } else {
                self.showNodeView(value)
            }
            self.saveLastView()
        }
    }

    /// Returns or creates a folder item.
    public func getFolder(_ name: String) -> Item {
        if let folder = folderLibrary[name] {
            return folder
        }
        let folder = Item(name)
        _ = folder.setCollapsible(true)
        folderLibrary[name] = folder
        nodeList.add(folder)
        return folder
    }

    /// Hides the tab and stops split mode.
    public override func hide() {
        super.hide()
        maximizedByFullscreenButton = false
        isDraggingThumbnail = false
        activeSourceCanvas = nil
        activePointerIds.removeAll()
        if splitActive {
            stopSplitMode()
        }
    }

    /// Adds a node row with a canvas wrapper and view buttons.
    public func addNodeItem(_ canvasData: ViewerCanvasData) -> Item {
        if let existing = itemLibrary[canvasData.id] {
            return existing
        }
        let wrapper = InspectorElement(tag: "div", className: "node-canvas-wrapper")
        wrapper.style.setProperty("position", "relative")
        wrapper.style.setProperty("display", "inline-block")
        wrapper.style.width = "140px"
        wrapper.style.height = "140px"
        wrapper.style.setProperty("touch-action", "none")
        let viewBtn = InspectorElement(tag: "button", className: "node-canvas-detach-btn")
        viewBtn.title = "View full size"
        viewBtn.innerHTML = viewerFullscreenIcon
        viewBtn.addEventListener("click") { [weak self] event in
            guard let self else { return }
            event.stopPropagation()
            if self.splitActive {
                self.stopSplitMode()
            }
            self.select.value = canvasData.id
            self.showNodeView(canvasData.id)
            self.saveLastView()
        }
        let fullscreenBtn = InspectorElement(tag: "button", className: "node-canvas-fullscreen-btn")
        fullscreenBtn.title = "Fullscreen view"
        fullscreenBtn.innerHTML = viewerFullscreenIcon
        fullscreenBtn.addEventListener("click") { [weak self] event in
            guard let self else { return }
            event.stopPropagation()
            if self.splitActive, self.splitCanvasData === canvasData, self.splitFullscreen {
                self.stopSplitMode()
            } else {
                self.splitFullscreen = true
                self.startSplitMode(canvasData)
            }
        }
        let splitBtn = InspectorElement(tag: "button", className: "node-canvas-split-btn")
        splitBtn.title = "Interactive split screen"
        splitBtn.innerHTML = viewerSplitIcon
        splitBtn.addEventListener("click") { [weak self] event in
            guard let self else { return }
            event.stopPropagation()
            if self.splitActive, self.splitCanvasData === canvasData, !self.splitFullscreen {
                self.stopSplitMode()
            } else {
                self.splitFullscreen = false
                self.startSplitMode(canvasData)
            }
        }
        wrapper.appendChild(canvasData.domElement)
        wrapper.appendChild(viewBtn)
        wrapper.appendChild(fullscreenBtn)
        wrapper.appendChild(splitBtn)
        setupEventForwarding(canvasData.domElement)
        canvasData.wrapperElement = wrapper
        canvasData.splitBtn = splitBtn
        canvasData.fullscreenBtn = fullscreenBtn
        canvasData.viewBtn = viewBtn
        let item = Item(wrapper, canvasData.name)
        item.itemRow.children[1].style.setProperty("justify-content", "flex-start")
        itemLibrary[canvasData.id] = item
        return item
    }

    /// Forwards pointer, wheel, and click events from a thumbnail canvas.
    public func setupEventForwarding(_ sourceCanvas: InspectorElement) {
        sourceCanvas.style.setProperty("touch-action", "none")
        sourceCanvas.addEventListener("pointerdown") { [weak self, weak sourceCanvas] event in
            guard let self, let sourceCanvas, let renderer = self.inspector as? Inspector else { return }
            guard let rendererSource = renderer.getRenderer(), let targetCanvas = rendererSource.domElement else {
                return
            }
            self.isDraggingThumbnail = true
            self.activeSourceCanvas = sourceCanvas
            self.activePointerIds.insert(event.pointerId)
            self.forwardEvent(event, sourceCanvas, targetCanvas)
        }
        sourceCanvas.addEventListener("wheel") { [weak self, weak sourceCanvas] event in
            guard let self, let sourceCanvas, let renderer = self.inspector as? Inspector else { return }
            guard let rendererSource = renderer.getRenderer(), let targetCanvas = rendererSource.domElement else {
                return
            }
            event.preventDefault()
            event.stopPropagation()
            self.forwardEvent(event, sourceCanvas, targetCanvas)
        }
        for type in ["click", "dblclick", "contextmenu"] {
            sourceCanvas.addEventListener(type) { [weak self, weak sourceCanvas] event in
                guard let self, let sourceCanvas, let renderer = self.inspector as? Inspector else { return }
                guard let rendererSource = renderer.getRenderer(), let targetCanvas = rendererSource.domElement else {
                    return
                }
                event.stopPropagation()
                if event.type == "contextmenu" {
                    event.preventDefault()
                }
                self.forwardEvent(event, sourceCanvas, targetCanvas)
            }
        }
    }

    /// Projects an event from a source canvas to a target canvas.
    public func forwardEvent(
        _ event: InspectorEvent,
        _ sourceCanvas: InspectorElement,
        _ targetCanvas: InspectorElement,
    ) {
        guard sourceCanvas !== targetCanvas else { return }
        let sourceWidth = max(sourceCanvas.offsetWidth, 1)
        let sourceHeight = max(sourceCanvas.offsetHeight, 1)
        let targetWidth = targetCanvas.offsetWidth > 0 ? targetCanvas.offsetWidth : sourceWidth
        let targetHeight = targetCanvas.offsetHeight > 0 ? targetCanvas.offsetHeight : sourceHeight
        let localX = event.clientX / sourceWidth
        let localY = event.clientY / sourceHeight
        let forwarded = InspectorEvent(type: event.type)
        forwarded.clientX = localX * targetWidth
        forwarded.clientY = localY * targetHeight
        forwarded.pointerId = event.pointerId
        forwarded.deltaY = event.deltaY
        forwarded.pointerType = event.pointerType
        forwarded.bubbles = true
        targetCanvas.dispatchEvent(forwarded)
    }

    /// Initializes the tab for an inspector.
    public override func initialize(inspector: Inspector) {
        super.initialize(inspector: inspector)
        let updateLayoutFromPosition: (ProfilerEvent) -> Void = { [weak self, weak inspector] _ in
            guard let self, let inspector else { return }
            let position = inspector.profiler.position
            let isHorizontal = position == "top" || position == "bottom"
            self.setViewMode(isHorizontal ? "grid" : "list")
        }
        resizeToken = inspector.profiler.addEventListener("resize", updateLayoutFromPosition)
        updateLayoutFromPosition(ProfilerEvent(type: "resize"))
    }

    /// Sets the list view mode.
    public func setViewMode(_ mode: String) {
        if mode == "grid" {
            nodeList.domElement.style.minWidth = "0"
        } else {
            nodeList.domElement.style.minWidth = "400px"
        }
        nodeList.setViewMode(mode)
    }

    /// Shows the list view and returns the active canvas to its wrapper.
    public func showListView() {
        if let activeFullNodeId {
            if let canvasData = canvasNodes.values.first(where: { $0.id == activeFullNodeId }) {
                canvasData.wrapperElement?.appendChild(canvasData.domElement)
                canvasData.domElement.style.width = ""
                canvasData.domElement.style.height = ""
                canvasData.canvasTarget.setSize(140, 140)
                canvasData.canvasTarget.invalidate()
            }
            self.activeFullNodeId = nil
        }
        scrollWrapper.isHidden = false
        fullViewerContainer.isHidden = true
        backBtn.isHidden = true
    }

    /// Shows a node in the fullscreen container.
    public func showNodeView(_ nodeId: String) {
        if let activeFullNodeId, activeFullNodeId != nodeId {
            showListView()
        }
        guard let canvasData = canvasNodes.values.first(where: { $0.id == nodeId }) else { return }
        _ = addNodeItem(canvasData)
        activeFullNodeId = nodeId
        backBtn.isHidden = false
        scrollWrapper.isHidden = true
        fullViewerContainer.isHidden = false
        fullViewerContainer.appendChild(canvasData.domElement)
        canvasData.domElement.style.width = "100%"
        canvasData.domElement.style.height = "100%"
        let width = fullViewerContainer.offsetWidth > 0 ? fullViewerContainer.offsetWidth : content.offsetWidth
        let height =
            fullViewerContainer.offsetHeight > 0 ? fullViewerContainer.offsetHeight : max(0, content.offsetHeight - 38)
        if width > 0, height > 0 {
            canvasData.canvasTarget.setSize(width, height)
            canvasData.canvasTarget.invalidate()
        }
    }

    /// Whether the tab is active or split mode is active.
    public override var isActive: Bool {
        get {
            if splitActive { return true }
            return super.isActive
        }
        set {
            super.isActive = newValue
        }
    }

    /// Starts the split comparison mode.
    public func startSplitMode(_ canvasData: ViewerCanvasData) {
        if let profiler, profiler.panel.classList.contains("visible") {
            profiler.togglePanel()
        }
        splitActive = true
        splitCanvasData = canvasData
        splitX = 0.5
        guard let inspector = inspector as? Inspector, let renderer = inspector.getRenderer() else { return }
        let mainCanvas = renderer.domElement
        let width = mainCanvas?.offsetWidth ?? profiler?.viewportWidth ?? 0
        let height = mainCanvas?.offsetHeight ?? profiler?.viewportHeight ?? 0
        let localLeft = inspectorParsePixels(mainCanvas?.style.left) ?? 0
        let localTop = inspectorParsePixels(mainCanvas?.style.top) ?? 0
        let targetParent = profiler?.domElement
        if splitCanvas == nil {
            let canvas = InspectorElement(tag: "canvas", className: "split-canvas")
            canvas.style.setProperty("position", "absolute")
            canvas.style.setProperty("pointer-events", "none")
            canvas.style.zIndex = "998"
            splitCanvas = canvas
            let target = InspectorCanvasTarget(domElement: canvas)
            target.setPixelRatio(inspectorDevicePixelRatio())
            splitCanvasTarget = target
        }
        if let splitCanvas {
            splitCanvas.style.left = "\(formatNumber(localLeft))px"
            splitCanvas.style.top = "\(formatNumber(localTop))px"
            splitCanvas.style.width = "\(formatNumber(width))px"
            splitCanvas.style.height = "\(formatNumber(height))px"
            splitCanvasTarget?.setSize(width, height)
            splitCanvasTarget?.invalidate()
            if splitCanvas.parent !== targetParent {
                targetParent?.appendChild(splitCanvas)
            }
        }
        if !splitFullscreen {
            if splitOverlay == nil {
                let overlay = InspectorElement(tag: "div", className: "split-screen-overlay three-inspector")
                let line = InspectorElement(tag: "div", className: "split-screen-line")
                overlay.appendChild(line)
                line.addEventListener("pointerdown") { [weak self] event in
                    guard let self else { return }
                    self.isDraggingSplitLine = true
                    line.classList.add("active")
                    event.preventDefault()
                }
                line.addEventListener("pointermove") { [weak self] event in
                    guard let self, self.isDraggingSplitLine else { return }
                    let currentWidth = mainCanvas?.offsetWidth ?? self.profiler?.viewportWidth ?? 0
                    guard currentWidth > 0 else { return }
                    let localX = event.clientX - localLeft
                    let pct = max(0, min(1, localX / currentWidth))
                    self.splitX = pct
                    line.style.left = "\(formatNumber(pct * 100))%"
                    self.onSplitChange?(pct)
                }
                line.addEventListener("pointerup") { [weak self] _ in
                    self?.isDraggingSplitLine = false
                    line.classList.remove("active")
                }
                splitOverlay = overlay
                splitLine = line
            }
            if let splitOverlay, let splitLine {
                splitOverlay.style.left = "\(formatNumber(localLeft))px"
                splitOverlay.style.top = "\(formatNumber(localTop))px"
                splitOverlay.style.width = "\(formatNumber(width))px"
                splitOverlay.style.height = "\(formatNumber(height))px"
                splitLine.style.left = "50%"
                if splitOverlay.parent !== targetParent {
                    targetParent?.appendChild(splitOverlay)
                }
            }
        } else if let splitOverlay, splitOverlay.parent != nil {
            splitOverlay.remove()
        }
        updateSplitButtonsState()
    }

    /// Stops the split comparison mode.
    public func stopSplitMode() {
        splitActive = false
        splitCanvasData = nil
        splitFullscreen = false
        splitOverlay?.remove()
        splitCanvas?.remove()
        updateSplitButtonsState()
    }

    /// Updates the split and fullscreen button states.
    public func updateSplitButtonsState() {
        if splitActive {
            backBtn.isHidden = false
        } else {
            backBtn.isHidden = select.value == "list"
        }
        for canvasData in canvasNodes.values {
            guard let splitBtn = canvasData.splitBtn, let fullscreenBtn = canvasData.fullscreenBtn else { continue }
            let isSelected = splitActive && splitCanvasData === canvasData
            if isSelected {
                if splitFullscreen {
                    fullscreenBtn.classList.add("active")
                    fullscreenBtn.innerHTML = viewerBackIcon
                    fullscreenBtn.title = "Exit Fullscreen"
                    splitBtn.classList.remove("active")
                    splitBtn.innerHTML = viewerSplitIcon
                    splitBtn.title = "Interactive split screen"
                } else {
                    splitBtn.classList.add("active")
                    splitBtn.innerHTML = viewerBackIcon
                    splitBtn.title = "Exit Split Screen"
                    fullscreenBtn.classList.remove("active")
                    fullscreenBtn.innerHTML = viewerFullscreenIcon
                    fullscreenBtn.title = "Fullscreen view"
                }
            } else {
                splitBtn.classList.remove("active")
                splitBtn.innerHTML = viewerSplitIcon
                splitBtn.title = "Interactive split screen"
                fullscreenBtn.classList.remove("active")
                fullscreenBtn.innerHTML = viewerFullscreenIcon
                fullscreenBtn.title = "Fullscreen view"
            }
        }
    }

    /// Returns the canvas data for an inspected node.
    public func getCanvasDataByNode(_ renderer: InspectorRendererSource, _ node: AnyObject) -> ViewerCanvasData {
        let key = ObjectIdentifier(node)
        if let canvasData = canvasNodes[key] {
            return canvasData
        }
        let identifier: String
        let rawName: String
        if let threeNode = node as? Node {
            identifier = String(threeNode.id)
            rawName = threeNode.name.isEmpty ? "(unnamed)" : threeNode.name
        } else {
            identifier = String(UInt(bitPattern: ObjectIdentifier(node)))
            rawName = "(unnamed)"
        }
        let split = splitPath(splitCamelCase(rawName))
        let canvasTarget = InspectorCanvasTarget()
        canvasTarget.setPixelRatio(inspectorDevicePixelRatio())
        canvasTarget.setSize(140, 140)
        let canvasData = ViewerCanvasData(
            id: identifier,
            name: split.name,
            path: split.path,
            node: node,
            canvasTarget: canvasTarget,
        )
        canvasNodes[key] = canvasData
        return canvasData
    }

    /// Updates the node list, fullscreen canvas, and split view.
    public override func update(inspector: Inspector) {
        guard let renderer = inspector.getRenderer() else { return }
        if splitActive {
            let mainCanvas = renderer.domElement
            let width = mainCanvas?.offsetWidth ?? profiler?.viewportWidth ?? 0
            let height = mainCanvas?.offsetHeight ?? profiler?.viewportHeight ?? 0
            if width <= 0 || height <= 0 { return }
            let localLeft = inspectorParsePixels(mainCanvas?.style.left) ?? 0
            let localTop = inspectorParsePixels(mainCanvas?.style.top) ?? 0
            let targetParent = profiler?.domElement
            if let splitCanvas {
                if splitCanvas.parent !== targetParent {
                    targetParent?.appendChild(splitCanvas)
                }
                splitCanvas.style.left = "\(formatNumber(localLeft))px"
                splitCanvas.style.top = "\(formatNumber(localTop))px"
                splitCanvas.style.width = "\(formatNumber(width))px"
                splitCanvas.style.height = "\(formatNumber(height))px"
            }
            if let splitOverlay, !splitFullscreen, splitOverlay.parent !== targetParent {
                targetParent?.appendChild(splitOverlay)
            }
            if let splitOverlay, !splitFullscreen {
                splitOverlay.style.left = "\(formatNumber(localLeft))px"
                splitOverlay.style.top = "\(formatNumber(localTop))px"
                splitOverlay.style.width = "\(formatNumber(width))px"
                splitOverlay.style.height = "\(formatNumber(height))px"
            }
            if let splitCanvasTarget, splitCanvasTarget.width != width || splitCanvasTarget.height != height {
                splitCanvasTarget.setSize(width, height)
                splitCanvasTarget.invalidate()
                onSplitChange?(splitX)
            }
            if let splitCanvasTarget, let splitCanvasData {
                onSplitRender?(splitCanvasTarget, splitCanvasData, splitX)
            }
        }
        let nodeList = inspector.getNodes() ?? []
        if !nodeList.isEmpty, !isVisible {
            show()
        }
        if !isActive { return }
        let canvasDataList = nodeList.compactMap { $0 as AnyObject? }.map { getCanvasDataByNode(renderer, $0) }
        var nodesChanged = canvasDataList.count != currentDataList.count
        if !nodesChanged {
            for index in canvasDataList.indices where canvasDataList[index].id != currentDataList[index].id {
                nodesChanged = true
                break
            }
        }
        if nodesChanged {
            let currentSelectedValue = select.value
            while select.children.count > 1, let last = select.children.last {
                select.removeChild(last)
            }
            for canvasData in canvasDataList {
                let option = InspectorElement(tag: "option", className: "")
                option.value = canvasData.id
                option.textContent =
                    canvasData.path.isEmpty ? canvasData.name : "\(canvasData.path) / \(canvasData.name)"
                select.appendChild(option)
            }
            var restored = false
            if pendingRestoreView {
                let savedView = getItem("viewerLastView")["value"] as? String ?? "list"
                if savedView != "list" {
                    if let option = select.children.first(where: { $0.textContent == savedView }) {
                        select.value = option.value
                        showNodeView(option.value)
                        restored = true
                        pendingRestoreView = false
                    }
                } else {
                    pendingRestoreView = false
                }
            }
            if !restored {
                let hasSelectedValue = select.children.contains { $0.value == currentSelectedValue }
                if hasSelectedValue {
                    select.value = currentSelectedValue
                } else {
                    select.value = "list"
                    showListView()
                }
            }
        }
        if let activeFullNodeId, let canvasData = canvasDataList.first(where: { $0.id == activeFullNodeId }) {
            let width = fullViewerContainer.offsetWidth > 0 ? fullViewerContainer.offsetWidth : content.offsetWidth
            let height =
                fullViewerContainer.offsetHeight > 0
                ? fullViewerContainer.offsetHeight : max(0, content.offsetHeight - 38)
            if width > 0, height > 0, canvasData.canvasTarget.width != width || canvasData.canvasTarget.height != height
            {
                canvasData.canvasTarget.setSize(width, height)
                canvasData.canvasTarget.invalidate()
            }
        }
        let previousDataList = currentDataList
        for canvasData in previousDataList {
            guard itemLibrary[canvasData.id] != nil, !canvasDataList.contains(where: { $0.id == canvasData.id }) else {
                continue
            }
            if let item = itemLibrary[canvasData.id] {
                if let parentItem = item.parent as? Item {
                    let parentName = parentItem.data.first as? String ?? ""
                    parentItem.remove(item)
                    if folderLibrary[parentName] != nil, parentItem.children.isEmpty {
                        if let grandParent = parentItem.parent as? Item {
                            grandParent.remove(parentItem)
                        } else if let parentList = parentItem.parent as? List {
                            parentList.remove(parentItem)
                        }
                        folderLibrary.removeValue(forKey: parentName)
                    }
                } else if let parentList = item.parent as? List {
                    parentList.remove(item)
                }
            }
            itemLibrary.removeValue(forKey: canvasData.id)
        }
        var indexes: [String: Int] = [:]
        for canvasData in canvasDataList {
            let item = addNodeItem(canvasData)
            if !canvasData.path.isEmpty {
                let folder = getFolder(canvasData.path)
                let index = indexes[canvasData.path] ?? 0
                let currentIndex = (item.parent as? Item)?.children.firstIndex { $0 === item }
                if folder.parent == nil || item.parent as? Item !== folder || currentIndex != index {
                    folder.add(item, at: index)
                }
                indexes[canvasData.path] = index + 1
            } else if item.parent == nil {
                nodes.add(item)
            }
            onCanvasRender?(canvasData)
        }
        currentDataList = canvasDataList
    }

    /// Sets the active state.
    public override func setActive(_ isActive: Bool) {
        super.setActive(isActive)
    }

    /// Saves the current view selection.
    public func saveLastView() {
        let selectedValue = select.value
        if selectedValue == "list" {
            setItem("viewerLastView", ["value": "list"])
        } else if let selectedOption = select.children.first(where: { $0.value == selectedValue }),
            let text = selectedOption.textContent
        {
            setItem("viewerLastView", ["value": text])
        }
    }

    /// Releases viewer resources.
    public override func dispose() {
        if splitActive {
            stopSplitMode()
        }
        if let resizeToken, let profiler {
            profiler.removeEventListener("resize", resizeToken)
            self.resizeToken = nil
        }
        splitCanvas?.remove()
        splitCanvas = nil
        splitCanvasTarget?.dispose()
        splitCanvasTarget = nil
        for canvasData in canvasNodes.values {
            canvasData.canvasTarget.dispose()
        }
        canvasNodes.removeAll()
        currentDataList.removeAll()
        itemLibrary.removeAll()
        folderLibrary.removeAll()
        super.dispose()
    }
}

// MARK: - Timeline tab

/// One recorded call in a timeline frame.
@ThreeMemberwiseInit
public struct TimelineCall: Sendable, Codable, Equatable {
    /// The call method name.
    public var method: String
    /// The display name or summary.
    public var name: String
    /// The start time in milliseconds relative to the frame start.
    @ThreeInit(default: 0)
    public var start: Double
    /// The duration in milliseconds.
    @ThreeInit(default: 0)
    public var duration: Double
    /// The GPU time in milliseconds.
    @ThreeInit(default: 0)
    public var gpu: Double

    enum CodingKeys: String, CodingKey {
        case method, name, start, duration, gpu
    }
}

/// One recorded timeline frame.
@ThreeMemberwiseInit
public struct TimelineFrame: Sendable, Codable, Equatable {
    /// The frame identifier.
    public var id: Int
    /// The frames per second.
    @ThreeInit(default: 0)
    public var fps: Double
    /// The triangle count.
    @ThreeInit(default: 0)
    public var triangles: Int
    /// The frame duration in milliseconds.
    @ThreeInit(default: 0)
    public var deltaTime: Double
    /// The recorded calls.
    @ThreeInit(default: [])
    public var calls: [TimelineCall]
}

/// The Timeline tab with recording, a frame graph, and JSON export.
///
/// ```js
/// const timeline = new Timeline();
/// timeline.startRecording();
/// timeline.stopRecording();
/// ```
///
/// ```swift
/// let timeline = Timeline()
/// timeline.startRecording()
/// timeline.stopRecording()
/// ```
@MainActor
public final class Timeline: InspectorTabBase {
    /// The frame graph.
    public let graph: Graph
    /// The record button.
    public let recordButton: InspectorElement
    /// The clear button.
    public let clearButton: InspectorElement
    /// The view mode select.
    public let viewModeSelect: InspectorElement
    /// The refresh and record button.
    public let recordRefreshButton: InspectorElement
    /// The export button.
    public let exportButton: InspectorElement
    /// The frame information label.
    public let frameInfo: InspectorElement
    /// The graph slider element.
    public let graphSlider: InspectorElement
    /// The hover indicator.
    public let hoverIndicator: InspectorElement
    /// The playhead indicator.
    public let playhead: InspectorElement
    /// The timeline content element.
    public let timelineContent: InspectorElement
    /// Whether recording is active.
    public var isRecording: Bool = false
    /// The recorded frames.
    public var frames: [TimelineFrame] = []
    /// The current frame.
    public var currentFrame: TimelineFrame?
    /// Whether the hierarchical view is selected.
    public var isHierarchicalView: Bool = true
    /// The base triangle count.
    public var baseTriangles: Int = 0
    /// The active timeline blocks.
    public var activeBlocks: [String: InspectorElement] = [:]
    /// The selected frame index.
    public var selectedFrameIndex: Int = -1
    /// The fixed screen x position.
    public var fixedScreenX: Double = 0
    /// Whether the latest frame is tracked.
    public var isTrackingLatest: Bool = true
    /// Whether manual scrubbing is active.
    public var isManualScrubbing: Bool = false
    /// The renderer that the tab observes.
    public weak var renderer: InspectorRendererSource?
    private var resizeToken: UUID?
    private var windowResizeToken: UUID?
    private var lastRecordedFrameId: Int?
    private var isDraggingSlider: Bool = false

    /// Creates the Timeline tab.
    public init(options: TabOptions = TabOptions()) {
        self.graph = Graph(maxPoints: 500)
        self.recordButton = InspectorElement(tag: "button", className: "console-copy-button")
        self.clearButton = InspectorElement(tag: "button", className: "console-copy-button")
        self.viewModeSelect = InspectorElement(tag: "select", className: "select")
        self.recordRefreshButton = InspectorElement(tag: "button", className: "console-copy-button")
        self.exportButton = InspectorElement(tag: "button", className: "console-copy-button")
        self.frameInfo = InspectorElement(tag: "span", className: "")
        self.graphSlider = InspectorElement(tag: "div", className: "")
        self.hoverIndicator = InspectorElement(tag: "div", className: "")
        self.playhead = InspectorElement(tag: "div", className: "")
        self.timelineContent = InspectorElement(tag: "div", className: "timeline-content")
        super.init("Timeline", options: options)
        content.style.setProperty("overflow", "hidden")
        graph.addLine(id: "fps", color: "var( --color-fps )")
        graph.addLine(id: "calls", color: "var( --color-call )")
        graph.addLine(id: "triangles", color: "var( --color-red )")
        buildHeader()
        buildUI()
        windowResizeToken = InspectorWindowEvents.addListener { [weak self] _ in
            guard let self, self.tab.isActive, !self.isRecording, !self.frames.isEmpty else { return }
            self.renderSlider()
        }
    }

    /// Initializes the tab for an inspector.
    public override func initialize(inspector: Inspector) {
        super.initialize(inspector: inspector)
        resizeToken = inspector.profiler.addEventListener("resize") { [weak self] _ in
            guard let self, self.tab.isActive, !self.isRecording, !self.frames.isEmpty else { return }
            self.renderSlider()
        }
    }

    /// Updates the active state.
    public override func setActive(_ isActive: Bool) {
        super.setActive(isActive)
        if isActive, !isRecording, !frames.isEmpty {
            renderSlider()
        }
    }

    /// Builds the toolbar.
    public func buildHeader() {
        let header = InspectorElement(tag: "div", className: "toolbar")
        recordButton.className = "console-copy-button"
        recordButton.title = "Record"
        recordButton.innerHTML =
            #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"></circle><circle cx="12" cy="12" r="4" fill="currentColor"></circle></svg>"#
        recordButton.style.padding = "0 10px"
        recordButton.style.setProperty("line-height", "24px")
        recordButton.style.display = "flex"
        recordButton.style.setProperty("align-items", "center")
        recordButton.addEventListener("click") { [weak self] _ in
            self?.toggleRecording()
        }
        clearButton.className = "console-copy-button"
        clearButton.title = "Clear"
        clearButton.innerHTML =
            #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="3 6 5 6 21 6"></polyline><path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2"></path><line x1="10" y1="11" x2="10" y2="17"></line><line x1="14" y1="11" x2="14" y2="17"></line></svg>"#
        clearButton.style.padding = "0 10px"
        clearButton.style.setProperty("line-height", "24px")
        clearButton.style.display = "flex"
        clearButton.style.setProperty("align-items", "center")
        clearButton.addEventListener("click") { [weak self] _ in
            self?.clear()
        }
        viewModeSelect.className = "select"
        viewModeSelect.style.width = "120px"
        viewModeSelect.style.setProperty("margin-right", "10px")
        let hierarchyOption = InspectorElement(tag: "option", className: "")
        hierarchyOption.value = "hierarchy"
        hierarchyOption.textContent = "Hierarchy"
        viewModeSelect.appendChild(hierarchyOption)
        let countsOption = InspectorElement(tag: "option", className: "")
        countsOption.value = "counts"
        countsOption.textContent = "Count"
        viewModeSelect.appendChild(countsOption)
        viewModeSelect.value = isHierarchicalView ? "hierarchy" : "counts"
        viewModeSelect.addEventListener("change") { [weak self] _ in
            guard let self else { return }
            self.isHierarchicalView = self.viewModeSelect.value == "hierarchy"
            if self.selectedFrameIndex >= 0, self.selectedFrameIndex < self.frames.count {
                self.selectFrame(self.selectedFrameIndex)
            }
        }
        recordRefreshButton.className = "console-copy-button"
        recordRefreshButton.title = "Refresh & Record"
        recordRefreshButton.innerHTML =
            #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12a9 9 0 1 1-9-9c2.52 0 4.93 1 6.74 2.74L21 8"></path><path d="M21 3v5h-5"></path><circle cx="12" cy="12" r="3" fill="currentColor"></circle></svg>"#
        recordRefreshButton.style.padding = "0 10px"
        recordRefreshButton.style.setProperty("line-height", "24px")
        recordRefreshButton.style.display = "flex"
        recordRefreshButton.style.setProperty("align-items", "center")
        recordRefreshButton.addEventListener("click") { _ in
            var settings = getItem("timeline")
            settings["recording"] = true
            setItem("timeline", settings)
            Settings.reloadHandler?()
        }
        exportButton.className = "console-copy-button"
        exportButton.title = "Export"
        exportButton.innerHTML =
            #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path><polyline points="7 10 12 15 17 10"></polyline><line x1="12" y1="15" x2="12" y2="3"></line></svg>"#
        exportButton.style.padding = "0 10px"
        exportButton.style.setProperty("line-height", "24px")
        exportButton.style.display = "flex"
        exportButton.style.setProperty("align-items", "center")
        exportButton.addEventListener("click") { [weak self] _ in
            _ = self?.exportData()
        }
        let buttonsGroup = InspectorElement(tag: "div", className: "console-buttons-group")
        buttonsGroup.appendChild(recordButton)
        buttonsGroup.appendChild(recordRefreshButton)
        buttonsGroup.appendChild(exportButton)
        buttonsGroup.appendChild(clearButton)
        let titleElement = InspectorElement(tag: "div", className: "")
        titleElement.style.display = "flex"
        titleElement.style.setProperty("align-items", "center")
        titleElement.style.setProperty("color", "var(--text-primary)")
        titleElement.style.setProperty("align-self", "center")
        frameInfo.style.display = "inline-flex"
        frameInfo.style.setProperty("align-items", "center")
        frameInfo.style.setProperty("margin-left", "5px")
        frameInfo.style.setProperty("font-family", "monospace")
        frameInfo.style.setProperty("color", "var(--text-secondary)")
        frameInfo.style.setProperty("font-size", "12px")
        titleElement.appendChild(viewModeSelect)
        titleElement.appendChild(frameInfo)
        header.appendChild(titleElement)
        header.appendChild(buttonsGroup)
        content.appendChild(header)
    }

    /// Builds the graph slider and timeline track.
    public func buildUI() {
        let container = InspectorElement(tag: "div", className: "")
        container.style.display = "flex"
        container.style.setProperty("flex-direction", "column")
        container.style.setProperty("flex", "1")
        container.style.minHeight = "0"
        container.style.setProperty("margin-top", "10px")
        container.style.width = "100%"
        let graphContainer = InspectorElement(tag: "div", className: "")
        graphContainer.style.height = "60px"
        graphContainer.style.minHeight = "60px"
        graphContainer.style.setProperty("border-bottom", "1px solid var(--border-color)")
        graphContainer.style.backgroundColor = "var(--background-color)"
        graphSlider.style.height = "100%"
        graphSlider.style.setProperty("margin", "0 10px")
        graphSlider.style.setProperty("position", "relative")
        graphSlider.style.cursor = "crosshair"
        graphSlider.style.setProperty("touch-action", "none")
        graphContainer.appendChild(graphSlider)
        graph.domElement.style.width = "0"
        graph.domElement.style.minWidth = "100%"
        graph.domElement.style.height = "100%"
        graphSlider.appendChild(graph.domElement)
        hoverIndicator.style.setProperty("position", "absolute")
        hoverIndicator.style.top = "0"
        hoverIndicator.style.bottom = "0"
        hoverIndicator.style.width = "1px"
        hoverIndicator.style.backgroundColor = "rgba(255, 255, 255, 0.3)"
        hoverIndicator.style.pointerEvents = "none"
        hoverIndicator.style.display = "none"
        hoverIndicator.style.zIndex = "9"
        hoverIndicator.style.transform = "translateX(-50%)"
        graphSlider.appendChild(hoverIndicator)
        playhead.style.setProperty("position", "absolute")
        playhead.style.top = "0"
        playhead.style.bottom = "0"
        playhead.style.width = "2px"
        playhead.style.backgroundColor = "var(--color-red)"
        playhead.style.setProperty("box-shadow", "0 0 4px rgba(255,0,0,0.5)")
        playhead.style.pointerEvents = "none"
        playhead.style.display = "none"
        playhead.style.zIndex = "10"
        playhead.style.transform = "translateX(-50%)"
        graphSlider.appendChild(playhead)
        let playheadHandle = InspectorElement(tag: "div", className: "")
        playheadHandle.style.setProperty("position", "absolute")
        playheadHandle.style.top = "0"
        playheadHandle.style.left = "50%"
        playheadHandle.style.transform = "translate(-50%, 0)"
        playheadHandle.style.width = "0"
        playheadHandle.style.height = "0"
        playheadHandle.style.setProperty("border-left", "6px solid transparent")
        playheadHandle.style.setProperty("border-right", "6px solid transparent")
        playheadHandle.style.setProperty("border-top", "8px solid var(--color-red)")
        playhead.appendChild(playheadHandle)
        graphSlider.setAttribute("tabindex", "0")
        graphSlider.style.outline = "none"
        graphSlider.addEventListener("pointerdown") { [weak self] event in
            guard let self, !self.isRecording else { return }
            self.isDraggingSlider = true
            self.isManualScrubbing = true
            self.updatePlayheadFromEvent(event)
        }
        graphSlider.addEventListener("pointerenter") { [weak self] _ in
            guard let self, !self.frames.isEmpty, !self.isRecording else { return }
            self.hoverIndicator.isHidden = false
        }
        graphSlider.addEventListener("pointerleave") { [weak self] _ in
            self?.hoverIndicator.isHidden = true
        }
        graphSlider.addEventListener("pointermove") { [weak self] event in
            guard let self else { return }
            let width = self.sliderWidth()
            if width > 0 {
                let x = max(0, min(event.clientX, width))
                self.hoverIndicator.style.left = "\(formatNumber(x))px"
            }
            if self.isDraggingSlider {
                self.updatePlayheadFromEvent(event)
            }
        }
        graphSlider.addEventListener("pointerup") { [weak self] _ in
            self?.isDraggingSlider = false
        }
        graphSlider.addEventListener("keydown") { [weak self] event in
            guard let self, !self.isRecording, !self.frames.isEmpty else { return }
            let key = event.value as? String ?? ""
            if key == "ArrowLeft" {
                event.preventDefault()
                let target = self.selectedFrameIndex >= 0 ? self.selectedFrameIndex - 1 : self.frames.count - 1
                self.isTrackingLatest = false
                self.selectFrame(max(0, min(target, self.frames.count - 1)))
            } else if key == "ArrowRight" {
                event.preventDefault()
                let target = self.selectedFrameIndex >= 0 ? self.selectedFrameIndex + 1 : 0
                self.isTrackingLatest = target >= self.frames.count - 1
                self.selectFrame(max(0, min(target, self.frames.count - 1)))
            }
        }
        let trackContainer = InspectorElement(tag: "div", className: "timeline-track-container")
        trackContainer.appendChild(timelineContent)
        container.appendChild(graphContainer)
        container.appendChild(trackContainer)
        content.appendChild(container)
    }

    private func sliderWidth() -> Double {
        let width = graphSlider.offsetWidth
        if width > 0 { return width }
        return profiler?.viewportWidth ?? 0
    }

    private func updatePlayheadFromEvent(_ event: InspectorEvent) {
        guard !isRecording, !frames.isEmpty else { return }
        let width = sliderWidth()
        guard width > 0 else { return }
        let x = max(0, min(event.clientX, width))
        fixedScreenX = x
        let pointCount = graph.lines["calls"]?.points.count ?? 0
        if pointCount == 0 { return }
        let pointStep = width / Double(graph.maxPoints - 1)
        let offset = width - Double(pointCount - 1) * pointStep
        var localFrameIndex = Int(((x - offset) / pointStep).rounded())
        localFrameIndex = max(0, min(localFrameIndex, pointCount - 1))
        isTrackingLatest = localFrameIndex >= pointCount - 2
        var frameIndex = localFrameIndex
        if frames.count > pointCount {
            frameIndex += frames.count - pointCount
        }
        playhead.isHidden = false
        selectFrame(frameIndex)
    }

    /// Sets the renderer and restores a pending recording state.
    public func setRenderer(_ renderer: InspectorRendererSource?) {
        self.renderer = renderer
        var timelineSettings = getItem("timeline")
        if timelineSettings["recording"] as? Bool == true {
            timelineSettings["recording"] = false
            setItem("timeline", timelineSettings)
            toggleRecording()
        }
    }

    /// Toggles recording.
    public func toggleRecording() {
        guard renderer != nil else {
            ThreeCore.warn("Timeline: No renderer defined.")
            return
        }
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }

    /// Starts recording frames.
    public func startRecording() {
        isRecording = true
        recordButton.title = "Stop"
        recordButton.innerHTML =
            #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="18" height="18" rx="2" ry="2"></rect></svg>"#
        recordButton.style.setProperty("color", "var(--color-red)")
        lastRecordedFrameId = (inspector as? Inspector)?.lastFrame?.frameId
        frames = []
        currentFrame = nil
        selectedFrameIndex = -1
        fixedScreenX = 0
        isTrackingLatest = true
        isManualScrubbing = false
        clear()
        frameInfo.textContent = "Recording..."
    }

    /// Stops recording frames.
    public func stopRecording() {
        isRecording = false
        recordButton.title = "Record"
        recordButton.innerHTML =
            #"<svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"></circle><circle cx="12" cy="12" r="4" fill="currentColor"></circle></svg>"#
        recordButton.style.removeProperty("color")
        frameInfo.textContent = ""
        renderSlider()
    }

    /// Records new inspector frames while recording.
    public override func update(inspector: Inspector) {
        guard isRecording, let frame = inspector.lastFrame else { return }
        if lastRecordedFrameId == frame.frameId { return }
        lastRecordedFrameId = frame.frameId
        var calls: [TimelineCall] = []
        func collect(_ container: InspectorStatsContainer) {
            for child in container.children {
                let method: String
                if child is RenderStats {
                    method = "render"
                } else if child is ComputeStats {
                    method = "compute"
                } else {
                    method = "call"
                }
                calls.append(
                    TimelineCall(
                        method: method,
                        name: child.name,
                        start: max(0, child.timestamp - frame.startTime),
                        duration: max(0, child.cpu),
                        gpu: max(0, child.gpu),
                    )
                )
                collect(child)
            }
        }
        collect(frame)
        let timelineFrame = TimelineFrame(
            id: frame.frameId,
            fps: inspector.fps,
            triangles: 0,
            deltaTime: frame.deltaTime,
            calls: calls,
        )
        frames.append(timelineFrame)
        currentFrame = timelineFrame
        graph.addPoint(lineId: "fps", value: inspector.fps)
        graph.addPoint(lineId: "calls", value: Double(calls.count))
        graph.addPoint(lineId: "triangles", value: 0)
        graph.update()
        frameInfo.textContent =
            "\(timelineFrame.id) | \(inspectorFormatFixed(inspector.fps, 1)) FPS | \(calls.count) calls"
    }

    /// Clears all recorded frames and the timeline UI.
    public func clear() {
        frames = []
        clearActiveBlocks()
        while let first = timelineContent.firstChild {
            timelineContent.removeChild(first)
        }
        timelineContent.style.height = "0px"
        playhead.style.display = "none"
        frameInfo.textContent = ""
        baseTriangles = 0
        graph.lines["calls"]?.points = []
        graph.lines["fps"]?.points = []
        graph.lines["triangles"]?.points = []
        graph.resetLimit()
        graph.update()
    }

    /// Exports the recorded frames as pretty-printed JSON.
    @discardableResult
    public func exportData() -> String? {
        guard !frames.isEmpty else { return nil }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted]
        guard let data = try? encoder.encode(frames) else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// Returns the color for a call method.
    public func getColorForMethod(_ method: String) -> String {
        switch method {
        case "render": return Style.colorCall
        case "compute": return Style.colorGreen
        case "fps": return Style.colorFPS
        default: return Style.colorAccent
        }
    }

    /// Returns the block color for a call.
    public func getColorForCall(_ call: TimelineCall) -> String {
        getColorForMethod(call.method)
    }

    /// Rebuilds the graph from the recorded frames and selects a frame.
    public func renderSlider() {
        if frames.isEmpty {
            playhead.style.display = "none"
            frameInfo.textContent = ""
            return
        }
        graph.lines["calls"]?.points = []
        graph.lines["fps"]?.points = []
        graph.lines["triangles"]?.points = []
        graph.resetLimit()
        var framesToRender = frames
        if framesToRender.count > graph.maxPoints {
            framesToRender = Array(framesToRender.suffix(graph.maxPoints))
            frames = framesToRender
        }
        var maxTriangles = 0
        for frame in framesToRender where frame.triangles > maxTriangles {
            maxTriangles = frame.triangles
        }
        for frame in framesToRender {
            let normalized = maxTriangles > 0 ? Double(frame.triangles) / Double(maxTriangles) * 60.0 : 0
            graph.addPoint(lineId: "calls", value: Double(frame.calls.count))
            graph.addPoint(lineId: "fps", value: frame.fps)
            graph.addPoint(lineId: "triangles", value: normalized)
        }
        graph.update()
        playhead.isHidden = false
        var targetFrame = 0
        if selectedFrameIndex >= 0, selectedFrameIndex < frames.count {
            targetFrame = selectedFrameIndex
        } else if !frames.isEmpty {
            targetFrame = frames.count - 1
        }
        selectFrame(targetFrame)
    }

    /// Selects a recorded frame.
    public func selectFrame(_ index: Int) {
        if isRecording { return }
        guard index >= 0, index < frames.count else { return }
        selectedFrameIndex = index
        let frame = frames[index]
        renderTimelineTrack(frame)
        let panelWidth = content.offsetWidth
        let isCompact = panelWidth > 0 && panelWidth < 800
        let frameLabel = isCompact ? "" : "Frame: "
        let fpsSuffix = isCompact ? "" : " FPS"
        let callsSuffix = isCompact ? "" : " calls"
        let trianglesSuffix = isCompact ? "" : " triangles"
        let maxTriangles = max(baseTriangles, frame.triangles)
        let trianglesText =
            isCompact ? String(frame.triangles) : "\(frame.triangles) / \(maxTriangles)\(trianglesSuffix)"
        func group(_ type: String, _ text: String) -> String {
            #"<span class="timeline-info-group"><span class="timeline-info-dot \#(type)"></span>\#(text)</span>"#
        }
        frameInfo.innerHTML =
            frameLabel + String(frame.id) + group("fps", inspectorFormatFixed(frame.fps, 1) + fpsSuffix)
            + group("call", String(frame.calls.count) + callsSuffix) + group("red", trianglesText)
        let width = sliderWidth()
        let pointCount = graph.lines["calls"]?.points.count ?? 0
        if pointCount > 0, width > 0 {
            let pointStep = width / Double(graph.maxPoints - 1)
            var localIndex = index
            if frames.count > pointCount {
                localIndex = index - (frames.count - pointCount)
            }
            let offset = width - Double(pointCount - 1) * pointStep
            var xPos = offset + Double(localIndex) * pointStep
            xPos = max(1, min(xPos, width - 1))
            playhead.style.left = "\(formatNumber(xPos))px"
            playhead.style.display = "block"
        }
    }

    /// Clears the active timeline blocks.
    public func clearActiveBlocks() {
        for block in activeBlocks.values {
            block.remove()
        }
        activeBlocks.removeAll()
    }

    /// Updates the visibility of active blocks.
    public func updateVisibleBlocks() {
        for (method, block) in activeBlocks {
            block.isHidden = !isHierarchicalView && method.isEmpty
        }
    }

    /// Creates a block element for a call.
    public func createBlock(_ call: TimelineCall) -> InspectorElement {
        let block = InspectorElement(tag: "div", className: "timeline-block")
        block.style.display = "flex"
        block.style.setProperty("position", "absolute")
        block.style.backgroundColor = getColorForCall(call)
        block.style.setProperty("cursor", "pointer")
        block.textContent = call.name
        return block
    }

    /// Renders the call track for a frame.
    public func renderTimelineTrack(_ frame: TimelineFrame) {
        clearActiveBlocks()
        while let first = timelineContent.firstChild {
            timelineContent.removeChild(first)
        }
        let total = max(frame.deltaTime, frame.calls.map { $0.start + $0.duration }.max() ?? 0, 1)
        for (index, call) in frame.calls.enumerated() {
            let block = createBlock(call)
            let left = max(0, min(100, call.start / total * 100))
            let width = max(0.5, min(100 - left, call.duration / total * 100))
            block.style.left = "\(formatNumber(left))%"
            block.style.top = "\(Double(index) * 18.0)px"
            block.style.width = "\(formatNumber(width))%"
            block.style.height = "16px"
            timelineContent.appendChild(block)
            activeBlocks[String(index)] = block
        }
        timelineContent.style.height = "\(max(0, Double(frame.calls.count) * 18.0))px"
    }

    /// Releases timeline resources.
    public override func dispose() {
        if let resizeToken, let profiler {
            profiler.removeEventListener("resize", resizeToken)
            self.resizeToken = nil
        }
        if let windowResizeToken {
            InspectorWindowEvents.removeListener(windowResizeToken)
            self.windowResizeToken = nil
        }
        clearActiveBlocks()
        graph.dispose()
        super.dispose()
    }
}

// MARK: - Extension

/// A tab that can serialize its state and reacts to layout changes.
///
/// ```js
/// class MyExtension extends Extension {
///   constructor() { super( 'My Extension' ); }
///   serialize() { return { enabled: true }; }
/// }
/// ```
///
/// ```swift
/// final class MyExtension: Extension {
///     override func serialize() -> [String: Any]? { ["enabled": true] }
/// }
/// ```
@MainActor
open class Extension: InspectorTabBase {
    /// The extension name used as the storage key.
    public let name: String
    /// The flag that identifies extension tabs.
    public var isExtension: Bool = true
    private weak var ownerInspector: Inspector?
    private var layoutListeners: [(String, EventListener)] = []
    private var windowResizeToken: UUID?

    /// Creates an extension tab.
    public override init(_ name: String, options: TabOptions = TabOptions()) {
        self.name = name
        super.init(name, options: options)
    }

    /// Initializes the extension against an inspector.
    public override func initialize(inspector: Inspector) {
        super.initialize(inspector: inspector)
        removeLayoutListeners()
        self.ownerInspector = inspector
        for type in ["orientationchange", "layoutchange", "resize"] {
            let listener = inspector.addEventListener(type) { [weak self] event in
                self?.handleLayout(event)
            }
            layoutListeners.append((type, listener))
        }
        windowResizeToken = InspectorWindowEvents.addListener { [weak self] event in
            self?.handleLayout(event)
        }
        let data = getItem(name)
        if !data.isEmpty {
            deserialize(data)
        }
    }

    private func handleLayout(_ event: Event) {
        onOrientationChange(event)
        onLayoutChange(event)
    }

    private func removeLayoutListeners() {
        if let ownerInspector {
            for (type, listener) in layoutListeners {
                ownerInspector.removeEventListener(type, listener)
            }
        }
        layoutListeners.removeAll()
        if let windowResizeToken {
            InspectorWindowEvents.removeListener(windowResizeToken)
            self.windowResizeToken = nil
        }
    }

    /// Returns the serializable extension state.
    open func serialize() -> [String: Any]? {
        [:]
    }

    /// Restores the extension state.
    open func deserialize(_ data: [String: Any]) {}

    /// Saves the extension state to inspector storage.
    public func save() {
        let data = serialize()
        if let data, !data.isEmpty {
            setItem(name, data)
        } else {
            setItem(name, nil)
        }
    }

    /// Called when the inspector orientation or layout changes.
    open func onOrientationChange(_ event: Event? = nil) {}

    /// Called when the inspector layout changes.
    open func onLayoutChange(_ event: Event? = nil) {}

    /// Releases the extension resources.
    public override func dispose() {
        removeLayoutListeners()
        ownerInspector = nil
        super.dispose()
    }
}

// MARK: - Inspector

/// The full inspector with profiler tabs, console forwarding, and parameters.
///
/// ```js
/// const inspector = new Inspector( { nonce } );
/// inspector.setRenderer( renderer );
/// inspector.setActiveTab( inspector.performance );
/// ```
///
/// ```swift
/// let inspector = Inspector(options: InspectorOptions(nonce: nonce))
/// inspector.setRenderer(renderer)
/// inspector.setActiveTab(performance)
/// ```
@MainActor
public final class Inspector: RendererInspector, ProfilerInspectorHost {
    private static let parametersIcon =
        #"<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path stroke="none" d="M0 0h24v24H0z" fill="none"/><path d="M14 6m-2 0a2 2 0 1 0 4 0a2 2 0 1 0 -4 0" /><path d="M4 6l8 0" /><path d="M16 6l4 0" /><path d="M8 12m-2 0a2 2 0 1 0 4 0a2 2 0 1 0 -4 0" /><path d="M4 12l2 0" /><path d="M10 12l10 0" /><path d="M17 18m-2 0a2 2 0 1 0 4 0a2 2 0 1 0 -4 0" /><path d="M4 18l11 0" /><path d="M19 18l1 0" /></svg>"#

    /// The content security policy nonce.
    public let nonce: String?
    /// The profiler panel.
    public let profiler: Profiler
    /// The performance tab.
    public let performance: Performance
    /// The memory tab.
    public let memory: Memory
    /// The console tab.
    public let console: Console
    /// The parameters tab.
    public let parameters: Parameters
    /// The viewer tab.
    public let viewer: Viewer
    /// The timeline tab.
    public let timeline: Timeline
    /// The settings tab.
    public let settings: Settings
    /// The aggregated statistics keyed by call identifier.
    public var statsData: [String: InspectorStatsData] = [:]
    /// The one-time console message flags.
    public var once: [String: Bool] = [:]
    /// The initialized tab markers.
    public var extensionsData: [ObjectIdentifier: Bool] = [:]
    /// The console function that was active before the inspector was installed.
    public var previousConsoleFunction: ConsoleFunction?
    /// The display refresh cycles.
    public var displayCycle: InspectorDisplayCycle = InspectorDisplayCycle()
    private var pendingAttach: Bool = false
    private var tabControllers: [String: InspectorTabController] = [:]
    private var initializedTabs: Set<String> = []
    private var profilerListenerTokens: [(String, UUID)] = []

    /// Creates an inspector with all built-in tabs.
    public init(options: InspectorOptions = InspectorOptions()) {
        let nonce = options.nonce
        let profiler = Profiler(inspector: nil, options: ProfilerOptions(nonce: nonce))
        let parametersIcon = Inspector.parametersIcon
        let parameters = Parameters(options: ParametersOptions(builtin: true, icon: parametersIcon))
        parameters.hide()
        profiler.addTab(parameters.tab)
        let viewer = Viewer()
        viewer.hide()
        profiler.addTab(viewer.tab)
        let performance = Performance()
        profiler.addTab(performance.tab)
        let memory = Memory()
        profiler.addTab(memory.tab)
        let timeline = Timeline()
        profiler.addTab(timeline.tab)
        let console = Console()
        profiler.addTab(console.tab)
        let settings = Settings()
        profiler.addTab(settings.tab)
        profiler.loadLayout()
        if profiler.activeTabId == nil {
            profiler.setActiveTab(performance.id)
        }
        self.nonce = nonce
        self.profiler = profiler
        self.performance = performance
        self.memory = memory
        self.console = console
        self.parameters = parameters
        self.viewer = viewer
        self.timeline = timeline
        self.settings = settings
        super.init()
        profiler.inspector = self
        tabControllers = [
            performance.id: performance,
            memory.id: memory,
            console.id: console,
            parameters.id: parameters,
            viewer.id: viewer,
            timeline.id: timeline,
            settings.id: settings,
        ]
        let resizeToken = profiler.addEventListener("resize") { [weak self] event in
            self?.forwardProfilerEvent(event)
        }
        let orientationToken = profiler.addEventListener("orientationchange") { [weak self] event in
            self?.forwardProfilerEvent(event)
        }
        let layoutToken = profiler.addEventListener("layoutchange") { [weak self] event in
            self?.forwardProfilerEvent(event)
        }
        profilerListenerTokens = [
            ("resize", resizeToken),
            ("orientationchange", orientationToken),
            ("layoutchange", layoutToken),
        ]
    }

    private func forwardProfilerEvent(_ event: ProfilerEvent) {
        var details: [String: Any] = [:]
        if let position = event.position {
            details["position"] = position
        }
        if let isVertical = event.isVertical {
            details["isVertical"] = isVertical
        }
        dispatchEvent(Event(event.type, details: details))
    }

    /// The root profiler element.
    public var domElement: InspectorElement {
        profiler.domElement
    }

    /// Returns whether the panel is vertical.
    public func isVertical() -> Bool {
        profiler.isVertical()
    }

    /// Calls a callback when a named extension is loaded.
    @discardableResult
    public func onExtension(name: String, _ callback: @escaping (Extension) -> Void) -> Self {
        if let extensionEntry = settings.extensions[name], extensionEntry.loaded, let tab = extensionEntry.tab {
            callback(tab)
            return self
        }
        var registered: EventListener?
        let listener = settings.addEventListener("extensionadded") { [weak self] event in
            guard let self else { return }
            guard let eventName = event.details["name"] as? String, eventName == name else { return }
            guard let tab = event.details["tab"] as? Extension else { return }
            callback(tab)
            if let registered {
                self.settings.removeEventListener("extensionadded", registered)
            }
        }
        registered = listener
        return self
    }

    /// Hides the inspector panel.
    public func hide() {
        profiler.hide()
    }

    /// Shows the inspector panel.
    public func show() {
        if !profiler.panel.classList.contains("visible") {
            profiler.togglePanel()
        }
    }

    /// Shows or hides the inspector root element.
    @discardableResult
    public func setVisible(_ value: Bool) -> Self {
        domElement.style.display = value ? "" : "none"
        return self
    }

    /// Returns whether the inspector root element is visible.
    public func getVisible() -> Bool {
        domElement.style.display != "none"
    }

    /// Returns the visible panel size.
    public func getSize() -> CGSize {
        profiler.getSize()
    }

    /// Activates a tab.
    @discardableResult
    public func setActiveTab(_ tab: Tab) -> Self {
        profiler.setActiveTab(tab.id)
        tabControllers[tab.id]?.setActive(true)
        return self
    }

    /// Activates a tab by identifier.
    @discardableResult
    public func setActiveTab(_ id: String) -> Self {
        profiler.setActiveTab(id)
        tabControllers[id]?.setActive(true)
        return self
    }

    /// Activates a tab controller.
    @discardableResult
    public func setActiveTab<T: InspectorTabController>(_ controller: T) -> Self {
        setActiveTab(controller.tab)
    }

    /// Sets the horizontal alignment of the profiler widget.
    @discardableResult
    public func setHorizontalAlign(_ value: String) -> Self {
        _ = profiler.setHorizontalAlign(value)
        return self
    }

    /// Sets the vertical alignment of the profiler widget.
    @discardableResult
    public func setVerticalAlign(_ value: String) -> Self {
        _ = profiler.setVerticalAlign(value)
        return self
    }

    /// Adds a tab.
    @discardableResult
    public func addTab(_ tab: Tab) -> Self {
        profiler.addTab(tab)
        return self
    }

    /// Adds a tab controller.
    @discardableResult
    public func addTab<T: InspectorTabController>(_ controller: T) -> Self {
        tabControllers[controller.tab.id] = controller
        return addTab(controller.tab)
    }

    /// Removes a tab and disposes it.
    @discardableResult
    public func removeTab(_ tab: Tab?) -> Self {
        guard let tab else { return self }
        if let controller = tabControllers[tab.id] {
            controller.dispose()
        } else {
            tab.dispose()
        }
        profiler.removeTab(tab)
        tabControllers.removeValue(forKey: tab.id)
        initializedTabs.remove(tab.id)
        return self
    }

    /// Removes a tab controller.
    @discardableResult
    public func removeTab<T: InspectorTabController>(_ controller: T) -> Self {
        removeTab(controller.tab)
    }

    /// Activates or deactivates an extension.
    @discardableResult
    public func setActiveExtension(_ name: String, _ value: Bool) -> Self {
        _ = settings.setActiveExtension(name, value)
        return self
    }

    /// Writes a console message once for a type and message pair.
    public func resolveConsoleOnce(_ type: String, _ message: String) {
        let key = type + message
        if once[key] != true {
            resolveConsole(type, message)
            once[key] = true
        }
    }

    /// Routes a console message to the console tab and the console output.
    public func resolveConsole(_ type: String, _ message: String, stackTrace: InspectorStackTrace? = nil) {
        switch type {
        case "log":
            console.addMessage("info", message)
            ThreeCore.log(message)
        case "warn":
            console.addMessage("warn", message)
            if let stackTrace, stackTrace.isStackTrace {
                ThreeCore.warn(stackTrace.getError(message))
            } else {
                ThreeCore.warn(message)
            }
        case "error":
            console.addMessage("error", message)
            if let stackTrace, stackTrace.isStackTrace {
                ThreeCore.error(stackTrace.getError(message))
            } else {
                ThreeCore.error(message)
            }
        default:
            break
        }
    }

    /// Sets the renderer and installs console forwarding.
    @discardableResult
    public override func setRenderer(_ renderer: InspectorRendererSource?) -> Self {
        super.setRenderer(renderer)
        if let renderer {
            previousConsoleFunction = getConsoleFunction()
            let previous = previousConsoleFunction
            setConsoleFunction { [weak self] type, message in
                previous?(type, message)
                Task { @MainActor [weak self] in
                    self?.resolveConsole(type, message)
                }
            }
            if isAvailable {
                Task { [weak self, weak renderer] in
                    guard let self, let renderer else { return }
                    await self.prepareRenderer(renderer)
                }
                timeline.setRenderer(renderer)
            }
        } else {
            setConsoleFunction(previousConsoleFunction)
            previousConsoleFunction = nil
            pendingAttach = false
            for controller in tabControllers.values {
                controller.dispose()
            }
            profiler.dispose()
            statsData.removeAll()
            super.dispose()
        }
        return self
    }

    private func prepareRenderer(_ renderer: InspectorRendererSource) async {
        if !renderer.hasInitialized() {
            await renderer.initialize()
        }
        guard renderer === getRenderer() else { return }
        renderer.trackTimestamp = true
        if !renderer.hasTimestampQueryFeature {
            console.addMessage("error", "THREE.Inspector: GPU Timestamp Queries not available.")
        }
        let sign = "\(renderer.rendererName): \(Style.revision) [ \"\(renderer.backendName)\" ]"
        console.addMessage("info", sign)
        attachProfilerIfNeeded()
        if domElement.parent == nil {
            pendingAttach = true
        }
    }

    private func attachProfilerIfNeeded() {
        guard let renderer = getRenderer() else { return }
        if domElement.parent == nil {
            if let parent = renderer.domElement?.parent {
                parent.appendChild(domElement)
                pendingAttach = false
            }
        } else {
            pendingAttach = false
        }
    }

    /// Creates or shows the parameters tab group.
    public func createParameters(_ name: String) -> ParametersGroup {
        if !parameters.isVisible {
            parameters.show()
        }
        return parameters.createGroup(name)
    }

    /// Returns or creates aggregated statistics for a call identifier.
    public func getStatsData(_ cid: String) -> InspectorStatsData {
        if let data = statsData[cid] {
            return data
        }
        let data = InspectorStatsData()
        statsData[cid] = data
        return data
    }

    /// Resolves timing statistics for a call and its children.
    public func resolveStats(_ stats: ObjectStats) {
        let data = getStatsData(stats.cid)
        if !data.initialized {
            data.cpu = stats.cpu
            data.gpu = stats.gpu
            data.stats = []
            data.initialized = true
        }
        if data.stats.count > maxFrames {
            data.stats.removeFirst()
        }
        data.stats.append(stats)
        data.cpu = getAverageDeltaTime(data, "cpu")
        data.gpu = getAverageDeltaTime(data, "gpu")
        for child in stats.children {
            resolveStats(child)
            let childData = getStatsData(child.cid)
            data.gpu += childData.gpu
        }
        data.total = data.cpu + data.gpu
    }

    /// Returns the inspected nodes of the current frame.
    public override func getNodes() -> [Any]? {
        super.getNodes()
    }

    /// Returns the average delta time for a statistics property.
    public func getAverageDeltaTime(
        _ statsData: InspectorStatsData,
        _ property: String,
        frames: Double? = nil,
    ) -> Double {
        let statsArray = statsData.stats
        let limit = frames ?? fps
        var sum = 0.0
        var count = 0
        var index = statsArray.count - 1
        while index >= 0, Double(count) < limit {
            let stats = statsArray[index]
            let value: Double
            switch property {
            case "cpu": value = stats.cpu
            case "gpu": value = stats.gpu
            default: value = 0
            }
            if value > 0 {
                sum += value
                count += 1
            }
            index -= 1
        }
        return count > 0 ? sum / Double(count) : 0
    }

    /// Initializes and updates every tab.
    public override func updateTabs() {
        let tabs = Array(profiler.tabs.values)
        for tab in tabs {
            guard let controller = tabControllers[tab.id] else { continue }
            if !initializedTabs.contains(tab.id) {
                controller.initialize(inspector: self)
                initializedTabs.insert(tab.id)
                extensionsData[ObjectIdentifier(tab)] = true
            }
            controller.update(inspector: self)
        }
        if pendingAttach {
            attachProfilerIfNeeded()
        }
    }

    /// Resolves the frame totals and refreshes the displays.
    public override func resolveFrame(_ frame: InspectorFrame) {
        guard let previousFrame = getFrameById(frame.frameId - 1) else { return }
        _ = previousFrame
        frame.cpu = 0
        frame.gpu = 0
        frame.total = 0
        for stats in frame.children {
            resolveStats(stats)
            let data = getStatsData(stats.cid)
            frame.cpu += data.cpu
            frame.gpu += data.gpu
            frame.total += data.total
        }
        frame.miscellaneous = frame.deltaTime - frame.total
        if frame.miscellaneous < 0 {
            frame.miscellaneous = 0
        }
        updateCycle(displayCycle.text)
        updateCycle(displayCycle.graph)
        updateCycle(displayCycle.toggleGraph)
        if displayCycle.text.needsUpdate {
            if let fpsCounter = profiler.toggleButton.querySelector(".fps-counter") {
                setTextContent(fpsCounter, inspectorFormatFixed(fps, 0))
            }
            performance.updateText(self, frame)
            memory.updateText(self)
        }
        if displayCycle.toggleGraph.needsUpdate {
            profiler.toggleGraph.addPoint(lineId: "fps", value: fps)
            profiler.toggleGraph.update()
        }
        if displayCycle.graph.needsUpdate {
            performance.updateGraph(self, frame)
            memory.updateGraph(self)
        }
        displayCycle.text.needsUpdate = false
        displayCycle.graph.needsUpdate = false
        displayCycle.toggleGraph.needsUpdate = false
    }

    /// Advances a display refresh cycle.
    public func updateCycle(_ cycle: InspectorCycle) {
        cycle.time += nodeFrame.deltaTime
        if cycle.time >= cycle.duration {
            cycle.needsUpdate = true
            cycle.time = 0
        }
    }

    /// Releases the inspector and its renderer association.
    public override func dispose() {
        for controller in tabControllers.values {
            controller.dispose()
        }
        super.dispose()
        setRenderer(nil)
    }
}
