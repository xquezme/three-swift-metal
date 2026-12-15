import CoreGraphics
import Foundation
import ThreeSwift

private func tswNSError(_ error: Error) -> NSError {
    NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: String(describing: error)])
}

@objc(TSWAbortSignal)
@MainActor
public final class TSWAbortSignal: NSObject {
    let value: AbortSignal

    public override init() {
        value = AbortController().signal
        super.init()
    }

    init(value: AbortSignal) {
        self.value = value
        super.init()
    }

    @objc public var aborted: Bool { value.aborted }
    @objc public var isAborted: Bool { value.isAborted }
}

@objc(TSWAbortController)
@MainActor
public final class TSWAbortController: NSObject {
    let value: AbortController

    public override init() {
        value = AbortController()
        super.init()
    }

    init(value: AbortController) {
        self.value = value
        super.init()
    }

    @objc public var signal: TSWAbortSignal {
        TSWAbortSignal(value: value.signal)
    }

    @objc public func abort() {
        value.abort()
    }
}

@objc(TSWConsoleFunction)
@MainActor
public final class TSWConsoleFunction: NSObject {
    private let handler: ConsoleFunction

    public override init() {
        handler = { _, _ in }
        super.init()
    }

    @objc(initWithHandler:)
    public init(handler: @escaping @Sendable (String, String) -> Void) {
        self.handler = handler
        super.init()
    }

    init(function: @escaping ConsoleFunction) {
        handler = function
        super.init()
    }

    @objc(invokeMethod:message:)
    public func invoke(_ method: String, message: String) {
        handler(method, message)
    }

    @objc(installConsoleFunction:)
    public static func installConsoleFunction(_ function: TSWConsoleFunction?) {
        setConsoleFunction(function?.handler)
    }

    @objc public static func currentConsoleFunction() -> TSWConsoleFunction? {
        getConsoleFunction().map { TSWConsoleFunction(function: $0) }
    }

    @objc public static func uninstallConsoleFunction() {
        setConsoleFunction(nil)
    }
}

@objc(TSWEventListener)
@MainActor
public final class TSWEventListener: NSObject {
    let value: EventListener

    public override init() {
        value = EventListener { _ in }
        super.init()
    }

    init(value: EventListener) {
        self.value = value
        super.init()
    }

    @objc(initWithHandler:)
    public convenience init(handler: @escaping (TSWEvent) -> Void) {
        self.init(
            value: EventListener { event in
                handler(TSWEvent(value: event))
            }
        )
    }

    @objc(invokeWithEvent:)
    public func invoke(_ event: TSWEvent) {
        value(event.value)
    }
}

@objc(TSWEventDispatcher)
@MainActor
public class TSWEventDispatcher: NSObject {
    let value: EventDispatcher

    public override init() {
        value = EventDispatcher()
        super.init()
    }

    init(value: EventDispatcher) {
        self.value = value
        super.init()
    }

    @objc(addEventListener:listener:) @discardableResult
    public func addEventListener(_ type: String, listener: TSWEventListener) -> TSWEventListener {
        TSWEventListener(value: value.addEventListener(type, listener.value))
    }

    @objc(addEventListener:handler:) @discardableResult
    public func addEventListener(_ type: String, handler: @escaping (TSWEvent) -> Void) -> TSWEventListener {
        TSWEventListener(
            value: value.addEventListener(type) { event in
                handler(TSWEvent(value: event))
            }
        )
    }

    @objc(on:handler:) @discardableResult
    public func on(_ type: String, handler: @escaping (TSWEvent) -> Void) -> TSWEventListener {
        TSWEventListener(
            value: value.on(type) { event in
                handler(TSWEvent(value: event))
            }
        )
    }

    @objc(hasEventListener:listener:)
    public func hasEventListener(_ type: String, listener: TSWEventListener) -> Bool {
        value.hasEventListener(type, listener.value)
    }

    @objc(removeEventListener:listener:)
    public func removeEventListener(_ type: String, listener: TSWEventListener?) {
        value.removeEventListener(type, listener?.value)
    }

    @objc public func removeAllListeners() {
        value.removeAllListeners()
    }

    @objc(removeAllListenersOfType:)
    public func removeAllListeners(ofType type: String) {
        value.removeAllListeners(type)
    }

    @objc(dispatchEvent:)
    public func dispatchEvent(_ event: TSWEvent) {
        value.dispatchEvent(event.value)
    }

    @objc(dispatchEventWithType:details:) @discardableResult
    public func dispatchEvent(_ type: String, details: [String: Any]) -> TSWEvent {
        TSWEvent(value: value.dispatchEvent(type, details))
    }
}

@objc(TSWControlsMouseButtons)
@MainActor
public final class TSWControlsMouseButtons: NSObject {
    var value: Controls.MouseButtons

    public override init() {
        value = Controls.MouseButtons()
        super.init()
    }

    init(value: Controls.MouseButtons) {
        self.value = value
        super.init()
    }

    @objc(initWithLeft:middle:right:)
    public init(left: NSNumber?, middle: NSNumber?, right: NSNumber?) {
        value = Controls.MouseButtons(
            LEFT: left?.intValue,
            MIDDLE: middle?.intValue,
            RIGHT: right?.intValue,
        )
        super.init()
    }

    @objc public var left: NSNumber? {
        get { value.LEFT.map { NSNumber(value: $0) } }
        set { value.LEFT = newValue?.intValue }
    }

    @objc public var middle: NSNumber? {
        get { value.MIDDLE.map { NSNumber(value: $0) } }
        set { value.MIDDLE = newValue?.intValue }
    }

    @objc public var right: NSNumber? {
        get { value.RIGHT.map { NSNumber(value: $0) } }
        set { value.RIGHT = newValue?.intValue }
    }
}

@objc(TSWTouchButtons)
@MainActor
public final class TSWTouchButtons: NSObject {
    var value: Controls.TouchButtons

    public override init() {
        value = Controls.TouchButtons()
        super.init()
    }

    init(value: Controls.TouchButtons) {
        self.value = value
        super.init()
    }

    @objc(initWithOne:two:)
    public init(one: NSNumber?, two: NSNumber?) {
        value = Controls.TouchButtons(ONE: one?.intValue, TWO: two?.intValue)
        super.init()
    }

    @objc public var one: NSNumber? {
        get { value.ONE.map { NSNumber(value: $0) } }
        set { value.ONE = newValue?.intValue }
    }

    @objc public var two: NSNumber? {
        get { value.TWO.map { NSNumber(value: $0) } }
        set { value.TWO = newValue?.intValue }
    }
}

@objc(TSWControls)
@MainActor
public class TSWControls: NSObject {
    let value: Controls

    public override init() {
        value = Controls(Object3D())
        super.init()
    }

    init(value: Controls) {
        self.value = value
        super.init()
    }

    @objc(initWithObject:)
    public convenience init(object: TSWObject3D) {
        self.init(value: Controls(object.object))
    }

    @objc(initWithObject:domElement:)
    public convenience init(object: TSWObject3D, domElement: AnyObject?) {
        self.init(value: Controls(object.object, domElement))
    }

    @objc public var object: TSWObject3D {
        get { TSWObject3D(object: value.object) }
        set { value.object = newValue.object }
    }

    @objc public var domElement: AnyObject? {
        get { value.domElement }
        set { value.domElement = newValue }
    }

    @objc public var enabled: Bool {
        get { value.enabled }
        set { value.enabled = newValue }
    }

    @objc public var state: Int {
        get { value.state }
        set { value.state = newValue }
    }

    @objc public var keys: [String: Any] {
        get { value.keys }
        set { value.keys = newValue }
    }

    @objc public var mouseButtons: TSWControlsMouseButtons {
        get { TSWControlsMouseButtons(value: value.mouseButtons) }
        set { value.mouseButtons = newValue.value }
    }

    @objc public var touches: TSWTouchButtons {
        get { TSWTouchButtons(value: value.touches) }
        set { value.touches = newValue.value }
    }

    @objc(connect:)
    public func connect(_ element: AnyObject) {
        value.connect(element)
    }

    @objc public func disconnect() {
        value.disconnect()
    }

    @objc public func dispose() {
        value.dispose()
    }

    @objc public func update() {
        value.update()
    }

    @objc(updateWithDelta:)
    public func update(delta: CGFloat) {
        value.update(delta)
    }

    @objc(addEventListener:listener:) @discardableResult
    public func addEventListener(_ type: String, listener: TSWEventListener) -> TSWEventListener {
        TSWEventListener(value: value.addEventListener(type, listener.value))
    }

    @objc(addEventListener:handler:) @discardableResult
    public func addEventListener(_ type: String, handler: @escaping (TSWEvent) -> Void) -> TSWEventListener {
        TSWEventListener(
            value: value.addEventListener(type) { event in
                handler(TSWEvent(value: event))
            }
        )
    }

    @objc(on:handler:) @discardableResult
    public func on(_ type: String, handler: @escaping (TSWEvent) -> Void) -> TSWEventListener {
        TSWEventListener(
            value: value.on(type) { event in
                handler(TSWEvent(value: event))
            }
        )
    }

    @objc(hasEventListener:listener:)
    public func hasEventListener(_ type: String, listener: TSWEventListener) -> Bool {
        value.hasEventListener(type, listener.value)
    }

    @objc(removeEventListener:listener:)
    public func removeEventListener(_ type: String, listener: TSWEventListener?) {
        value.removeEventListener(type, listener?.value)
    }

    @objc public func removeAllListeners() {
        value.removeAllListeners()
    }

    @objc(removeAllListenersOfType:)
    public func removeAllListeners(ofType type: String) {
        value.removeAllListeners(type)
    }

    @objc(dispatchEvent:)
    public func dispatchEvent(_ event: TSWEvent) {
        value.dispatchEvent(event.value)
    }

    @objc(dispatchEventWithType:details:) @discardableResult
    public func dispatchEvent(_ type: String, details: [String: Any]) -> TSWEvent {
        TSWEvent(value: value.dispatchEvent(type, details))
    }
}

@objc(TSWLoaderProgress)
@MainActor
public final class TSWLoaderProgress: NSObject {
    let value: Loader.Progress

    public override init() {
        value = Loader.Progress()
        super.init()
    }

    init(progress: Loader.Progress) {
        value = progress
        super.init()
    }

    @objc(initWithLoaded:total:lengthComputable:)
    public init(loaded: Double, total: Double, lengthComputable: Bool) {
        value = Loader.Progress(loaded: loaded, total: total, lengthComputable: lengthComputable)
        super.init()
    }

    @objc public var loaded: Double { value.loaded }
    @objc public var total: Double { value.total }
    @objc public var lengthComputable: Bool { value.lengthComputable }
}

@objc(TSWLoader)
@MainActor
public class TSWLoader: NSObject {
    let value: Loader

    public override init() {
        value = Loader()
        super.init()
    }

    init(value: Loader) {
        self.value = value
        super.init()
    }

    @objc(initWithManager:)
    public init(manager: TSWLoadingManager?) {
        value = Loader(manager?.value)
        super.init()
    }

    @objc public static var defaultMaterialName: String { Loader.DEFAULT_MATERIAL_NAME }

    @objc public var manager: TSWLoadingManager {
        get { TSWLoadingManager(value: value.manager) }
        set { value.manager = newValue.value }
    }

    @objc public var crossOrigin: String {
        get { value.crossOrigin }
        set { value.crossOrigin = newValue }
    }

    @objc public var withCredentials: Bool {
        get { value.withCredentials }
        set { value.withCredentials = newValue }
    }

    @objc public var path: String {
        get { value.path }
        set { value.path = newValue }
    }

    @objc public var resourcePath: String {
        get { value.resourcePath }
        set { value.resourcePath = newValue }
    }

    @objc public var requestHeader: [String: String] {
        get { value.requestHeader }
        set { value.requestHeader = newValue }
    }

    @objc public var priority: String {
        get { value.priority }
        set { value.priority = newValue }
    }

    @objc public var cache: String {
        get { value.cache }
        set { value.cache = newValue }
    }

    @objc(loadURL:onLoad:onProgress:onError:)
    public func loadURL(
        _ url: String,
        onLoad: ((AnyObject) -> Void)?,
        onProgress: ((TSWLoaderProgress) -> Void)?,
        onError: ((NSError) -> Void)?,
    ) {
        let loadHandler: ((Any) -> Void)? = onLoad.map { handler in
            { result in handler(result as AnyObject) }
        }
        let progressHandler: ((Loader.Progress) -> Void)? = onProgress.map { handler in
            { progress in handler(TSWLoaderProgress(progress: progress)) }
        }
        let errorHandler: ((Error) -> Void)? = onError.map { handler in
            { error in handler(tswNSError(error)) }
        }
        value.load(url, loadHandler, progressHandler, errorHandler)
    }

    @objc(loadAsyncURL:onProgress:completion:)
    public func loadAsync(
        _ url: String,
        onProgress: ((TSWLoaderProgress) -> Void)?,
        completion: @escaping (AnyObject?, NSError?) -> Void,
    ) {
        Task { @MainActor in
            do {
                let result = try await value.loadAsync(url) { progress in
                    onProgress?(TSWLoaderProgress(progress: progress))
                }
                completion(result as AnyObject, nil)
            } catch {
                completion(nil, tswNSError(error))
            }
        }
    }

    @objc(parse:)
    public func parse(_ data: Any) -> Any? {
        value.parse(data)
    }

    @objc(setCrossOriginValue:) @discardableResult
    public func setCrossOrigin(_ crossOrigin: String) -> TSWLoader {
        _ = value.setCrossOrigin(crossOrigin)
        return self
    }

    @objc(setWithCredentialsValue:) @discardableResult
    public func setWithCredentials(_ newValue: Bool) -> TSWLoader {
        _ = value.setWithCredentials(newValue)
        return self
    }

    @objc(setPathValue:) @discardableResult
    public func setPath(_ path: String) -> TSWLoader {
        _ = value.setPath(path)
        return self
    }

    @objc(setResourcePathValue:) @discardableResult
    public func setResourcePath(_ resourcePath: String) -> TSWLoader {
        _ = value.setResourcePath(resourcePath)
        return self
    }

    @objc(setRequestHeaderValue:) @discardableResult
    public func setRequestHeader(_ requestHeader: [String: String]) -> TSWLoader {
        _ = value.setRequestHeader(requestHeader)
        return self
    }

    @objc(setPriorityValue:) @discardableResult
    public func setPriority(_ priority: String) -> TSWLoader {
        _ = value.setPriority(priority)
        return self
    }

    @objc(setCacheValue:) @discardableResult
    public func setCache(_ cache: String) -> TSWLoader {
        _ = value.setCache(cache)
        return self
    }

    @objc @discardableResult
    public func abort() -> TSWLoader {
        _ = value.abort()
        return self
    }
}

@objc(TSWMOUSE)
@MainActor
public final class TSWMOUSE: NSObject {
    @objc public static var LEFT: Int { MOUSE.LEFT }
    @objc public static var MIDDLE: Int { MOUSE.MIDDLE }
    @objc public static var RIGHT: Int { MOUSE.RIGHT }
    @objc public static var ROTATE: Int { MOUSE.ROTATE }
    @objc public static var DOLLY: Int { MOUSE.DOLLY }
    @objc public static var PAN: Int { MOUSE.PAN }
}

@objc(TSWTOUCH)
@MainActor
public final class TSWTOUCH: NSObject {
    @objc public static var ROTATE: Int { TOUCH.ROTATE }
    @objc public static var PAN: Int { TOUCH.PAN }
    @objc public static var DOLLY_PAN: Int { TOUCH.DOLLY_PAN }
    @objc public static var DOLLY_ROTATE: Int { TOUCH.DOLLY_ROTATE }
}

private struct EmptyRaycastFace: RaycastFace {}

@objc(TSWRaycastFace)
@MainActor
public final class TSWRaycastFace: NSObject {
    let value: any RaycastFace

    public override init() {
        value = EmptyRaycastFace()
        super.init()
    }

    init(value: any RaycastFace) {
        self.value = value
        super.init()
    }
}

private final class DefaultRaycasterCamera: @MainActor RaycasterCamera {
    var matrixWorld = Matrix4()
    var matrixWorldInverse = Matrix4()
    var projectionMatrix = Matrix4()
    var projectionMatrixInverse = Matrix4()
    var coordinateSystem: CoordinateSystem = WebGLCoordinateSystem
    var reversedDepth = false
    var isPerspectiveCamera = false
    var isOrthographicCamera = false
    var type = "Camera"
}

@objc(TSWRaycasterCamera)
@MainActor
public final class TSWRaycasterCamera: NSObject {
    let value: any RaycasterCamera

    public override init() {
        value = DefaultRaycasterCamera()
        super.init()
    }

    init(value: any RaycasterCamera) {
        self.value = value
        super.init()
    }

    @objc(initWithPerspectiveCamera:)
    public convenience init(perspectiveCamera: TSWPerspectiveCamera) {
        self.init(value: perspectiveCamera.camera as any RaycasterCamera)
    }

    @objc(initWithOrthographicCamera:)
    public convenience init(orthographicCamera: TSWOrthographicCamera) {
        self.init(value: orthographicCamera.object as! OrthographicCamera as any RaycasterCamera)
    }

    @objc public var isPerspectiveCamera: Bool { value.isPerspectiveCamera }
    @objc public var isOrthographicCamera: Bool { value.isOrthographicCamera }
    @objc public var type: String { value.type }
    @objc public var matrixWorldInverse: TSWMatrix4 { TSWMatrix4(value: value.matrixWorldInverse) }
    @objc public var projectionMatrix: TSWMatrix4 { TSWMatrix4(value: value.projectionMatrix) }
    @objc public var projectionMatrixInverse: TSWMatrix4 { TSWMatrix4(value: value.projectionMatrixInverse) }
    @objc public var matrixWorld: TSWMatrix4 { TSWMatrix4(value: value.matrixWorld) }
    @objc public var coordinateSystem: TSWCoordinateSystem {
        TSWCoordinateSystem(value: value.coordinateSystem)
    }
    @objc public var reversedDepth: Bool { value.reversedDepth }
}

@MainActor
private final class SimpleRaycasterXRController: RaycasterXRController {
    var matrixWorld: Matrix4

    init(matrixWorld: Matrix4) {
        self.matrixWorld = matrixWorld
    }
}

@objc(TSWRaycasterXRController)
@MainActor
public final class TSWRaycasterXRController: NSObject {
    let value: any RaycasterXRController

    public override init() {
        value = SimpleRaycasterXRController(matrixWorld: Matrix4())
        super.init()
    }

    init(value: any RaycasterXRController) {
        self.value = value
        super.init()
    }

    @objc(initWithMatrixWorld:)
    public init(matrixWorld: TSWMatrix4) {
        value = SimpleRaycasterXRController(matrixWorld: matrixWorld.value)
        super.init()
    }

    @objc public var matrixWorld: TSWMatrix4 {
        TSWMatrix4(value: value.matrixWorld)
    }
}

@objc(TSWRenderTarget3D)
@MainActor
public class TSWRenderTarget3D: NSObject {
    let value: RenderTarget3D

    public override init() {
        value = RenderTarget3D()
        super.init()
    }

    init(value: RenderTarget3D) {
        self.value = value
        super.init()
    }

    @objc(initWithWidth:height:depth:)
    public init(width: Int, height: Int, depth: Int) {
        value = RenderTarget3D(width, height, depth)
        super.init()
    }

    @objc public var isRenderTarget3D: Bool { true }
    @objc public var isRenderTarget: Bool { true }
    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var depth: Int { value.depth }

    @objc public var scissor: TSWVector4 {
        get { TSWVector4(value: value.scissor) }
        set { value.scissor = newValue.value }
    }

    @objc public var viewport: TSWVector4 {
        get { TSWVector4(value: value.viewport) }
        set { value.viewport = newValue.value }
    }

    @objc public var depthBuffer: Bool { value.depthBuffer }
    @objc public var stencilBuffer: Bool { value.stencilBuffer }
    @objc public var samples: Int { value.samples }
    @objc public var multiview: Bool { value.multiview }
    @objc public var texture: TSWRenderTargetTexture { TSWRenderTargetTexture(value: value.texture) }
    @objc public var depthTexture: TSWRenderTargetTexture? {
        value.depthTexture.map { TSWRenderTargetTexture(value: $0) }
    }

    @objc(setSizeWidth:height:)
    public func setSize(width: Int, height: Int) {
        value.setSize(width, height)
    }

    @objc(setSizeWidth:height:depth:)
    public func setSize(width: Int, height: Int, depth: Int) {
        value.setSize(width, height, depth)
    }

    @objc public func clone() -> TSWRenderTarget3D {
        TSWRenderTarget3D(value: value.clone())
    }

    @objc(copy:) @discardableResult
    public func copy(_ source: TSWRenderTarget3D) -> TSWRenderTarget3D {
        value.copy(source.value)
        return self
    }

    @objc public func dispose() {
        value.dispose()
    }
}

@objc(TSWWebGL3DRenderTarget)
@MainActor
public final class TSWWebGL3DRenderTarget: TSWRenderTarget3D {
    public override init() {
        super.init(value: RenderTarget3D())
    }

    @objc(initWithWidth:height:depth:)
    public override init(width: Int, height: Int, depth: Int) {
        super.init(value: RenderTarget3D(width, height, depth))
    }
}

@objc(TSWWebGLArrayRenderTarget)
@MainActor
public final class TSWWebGLArrayRenderTarget: NSObject {
    let value: WebGLArrayRenderTarget

    public override init() {
        value = WebGLArrayRenderTarget()
        super.init()
    }

    init(value: WebGLArrayRenderTarget) {
        self.value = value
        super.init()
    }

    @objc(initWithWidth:height:depth:)
    public init(width: Int, height: Int, depth: Int) {
        value = WebGLArrayRenderTarget(width, height, depth)
        super.init()
    }

    @objc public var isWebGLArrayRenderTarget: Bool { true }
    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var depth: Int { value.depth }
    @objc public var depthBuffer: Bool { value.depthBuffer }
    @objc public var stencilBuffer: Bool { value.stencilBuffer }
    @objc public var texture: TSWRenderTargetTexture { TSWRenderTargetTexture(value: value.texture) }

    @objc(setSizeWidth:height:)
    public func setSize(width: Int, height: Int) {
        value.setSize(width, height)
    }

    @objc(setSizeWidth:height:depth:)
    public func setSize(width: Int, height: Int, depth: Int) {
        value.setSize(width, height, depth)
    }

    @objc public func clone() -> TSWWebGLArrayRenderTarget {
        TSWWebGLArrayRenderTarget(value: value.clone())
    }

    @objc(copy:) @discardableResult
    public func copy(_ source: TSWWebGLArrayRenderTarget) -> TSWWebGLArrayRenderTarget {
        value.copy(source.value)
        return self
    }

    @objc public func dispose() {
        value.dispose()
    }
}

@objc(TSWWebGLRenderTarget)
@MainActor
public final class TSWWebGLRenderTarget: NSObject {
    let value: RenderTarget

    public override init() {
        value = RenderTarget()
        super.init()
    }

    init(value: RenderTarget) {
        self.value = value
        super.init()
    }

    @objc(initWithWidth:height:depth:)
    public init(width: Int, height: Int, depth: Int) {
        value = RenderTarget(width, height, RenderTarget.Options(depth: depth))
        super.init()
    }

    @objc public var isRenderTarget: Bool { true }
    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var depth: Int { value.depth }
    @objc public var depthBuffer: Bool { value.depthBuffer }
    @objc public var stencilBuffer: Bool { value.stencilBuffer }
    @objc public var samples: Int { value.samples }
    @objc public var texture: TSWRenderTargetTexture { TSWRenderTargetTexture(value: value.texture) }
    @objc public var depthTexture: TSWRenderTargetTexture? {
        value.depthTexture.map { TSWRenderTargetTexture(value: $0) }
    }
    @objc public var scissor: TSWVector4 {
        get { TSWVector4(value: value.scissor) }
        set { value.scissor = newValue.value }
    }
    @objc public var viewport: TSWVector4 {
        get { TSWVector4(value: value.viewport) }
        set { value.viewport = newValue.value }
    }

    @objc(setSizeWidth:height:)
    public func setSize(width: Int, height: Int) {
        value.setSize(width, height)
    }

    @objc(setSizeWidth:height:depth:)
    public func setSize(width: Int, height: Int, depth: Int) {
        value.setSize(width, height, depth)
    }

    @objc public func clone() -> TSWWebGLRenderTarget {
        TSWWebGLRenderTarget(value: value.clone())
    }

    @objc(copy:) @discardableResult
    public func copy(_ source: TSWWebGLRenderTarget) -> TSWWebGLRenderTarget {
        value.copy(source.value)
        return self
    }

    @objc public func dispose() {
        value.dispose()
    }
}

@objc(TSWTextureDataType)
@MainActor
public final class TSWTextureDataType: NSObject {
    let value: TextureDataType
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = TextureDataType(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .unsignedByte
            valid = false
        }
        super.init()
    }

    init(value: TextureDataType) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWTextureDataType) -> Bool {
        value == other.value
    }

    @objc public static var unsignedByte: TSWTextureDataType { TSWTextureDataType(value: .unsignedByte) }
    @objc public static var byte: TSWTextureDataType { TSWTextureDataType(value: .byte) }
    @objc(shortCase) public static var short: TSWTextureDataType { TSWTextureDataType(value: .short) }
    @objc public static var unsignedShort: TSWTextureDataType { TSWTextureDataType(value: .unsignedShort) }
    @objc(intCase) public static var int: TSWTextureDataType { TSWTextureDataType(value: .int) }
    @objc public static var unsignedInt: TSWTextureDataType { TSWTextureDataType(value: .unsignedInt) }
    @objc(floatCase) public static var float: TSWTextureDataType { TSWTextureDataType(value: .float) }
    @objc public static var halfFloat: TSWTextureDataType { TSWTextureDataType(value: .halfFloat) }
    @objc public static var unsignedShort4444: TSWTextureDataType { TSWTextureDataType(value: .unsignedShort4444) }
    @objc public static var unsignedShort5551: TSWTextureDataType { TSWTextureDataType(value: .unsignedShort5551) }
    @objc public static var unsignedInt248: TSWTextureDataType { TSWTextureDataType(value: .unsignedInt248) }
    @objc public static var unsignedInt5999: TSWTextureDataType { TSWTextureDataType(value: .unsignedInt5999) }
    @objc public static var unsignedInt101111: TSWTextureDataType { TSWTextureDataType(value: .unsignedInt101111) }

    @objc public static var unsignedByteType: TSWTextureDataType { TSWTextureDataType(value: UnsignedByteType) }
    @objc public static var byteType: TSWTextureDataType { TSWTextureDataType(value: ByteType) }
    @objc public static var shortType: TSWTextureDataType { TSWTextureDataType(value: ShortType) }
    @objc public static var unsignedShortType: TSWTextureDataType { TSWTextureDataType(value: UnsignedShortType) }
    @objc public static var intType: TSWTextureDataType { TSWTextureDataType(value: IntType) }
    @objc public static var unsignedIntType: TSWTextureDataType { TSWTextureDataType(value: UnsignedIntType) }
    @objc public static var floatType: TSWTextureDataType { TSWTextureDataType(value: FloatType) }
    @objc public static var halfFloatType: TSWTextureDataType { TSWTextureDataType(value: HalfFloatType) }
    @objc public static var unsignedShort4444Type: TSWTextureDataType {
        TSWTextureDataType(value: UnsignedShort4444Type)
    }
    @objc public static var unsignedShort5551Type: TSWTextureDataType {
        TSWTextureDataType(value: UnsignedShort5551Type)
    }
    @objc public static var unsignedInt248Type: TSWTextureDataType { TSWTextureDataType(value: UnsignedInt248Type) }
    @objc public static var unsignedInt5999Type: TSWTextureDataType { TSWTextureDataType(value: UnsignedInt5999Type) }
    @objc public static var unsignedInt101111Type: TSWTextureDataType {
        TSWTextureDataType(value: UnsignedInt101111Type)
    }
}

@objc(TSWTextureFilter)
@MainActor
public final class TSWTextureFilter: NSObject {
    let value: TextureFilter
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = TextureFilter(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .nearest
            valid = false
        }
        super.init()
    }

    init(value: TextureFilter) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWTextureFilter) -> Bool {
        value == other.value
    }

    @objc public static var nearest: TSWTextureFilter { TSWTextureFilter(value: .nearest) }
    @objc public static var nearestMipmapNearest: TSWTextureFilter { TSWTextureFilter(value: .nearestMipmapNearest) }
    @objc public static var nearestMipmapLinear: TSWTextureFilter { TSWTextureFilter(value: .nearestMipmapLinear) }
    @objc public static var linear: TSWTextureFilter { TSWTextureFilter(value: .linear) }
    @objc public static var linearMipmapNearest: TSWTextureFilter { TSWTextureFilter(value: .linearMipmapNearest) }
    @objc public static var linearMipmapLinear: TSWTextureFilter { TSWTextureFilter(value: .linearMipmapLinear) }
    @objc public static var nearestFilter: TSWTextureFilter { TSWTextureFilter(value: NearestFilter) }
    @objc public static var nearestMipmapNearestFilter: TSWTextureFilter {
        TSWTextureFilter(value: NearestMipmapNearestFilter)
    }
    @objc public static var nearestMipmapLinearFilter: TSWTextureFilter {
        TSWTextureFilter(value: NearestMipmapLinearFilter)
    }
    @objc public static var linearFilter: TSWTextureFilter { TSWTextureFilter(value: LinearFilter) }
    @objc public static var linearMipmapNearestFilter: TSWTextureFilter {
        TSWTextureFilter(value: LinearMipmapNearestFilter)
    }
    @objc public static var linearMipmapLinearFilter: TSWTextureFilter {
        TSWTextureFilter(value: LinearMipmapLinearFilter)
    }
}

@objc(TSWTextureFormat)
@MainActor
public final class TSWTextureFormat: NSObject {
    let value: TextureFormat
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = TextureFormat(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .rgba
            valid = false
        }
        super.init()
    }

    init(value: TextureFormat) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWTextureFormat) -> Bool {
        value == other.value
    }

    @objc public static var alpha: TSWTextureFormat { TSWTextureFormat(value: .alpha) }
    @objc public static var red: TSWTextureFormat { TSWTextureFormat(value: .red) }
    @objc public static var redInteger: TSWTextureFormat { TSWTextureFormat(value: .redInteger) }
    @objc public static var rg: TSWTextureFormat { TSWTextureFormat(value: .rg) }
    @objc public static var rgInteger: TSWTextureFormat { TSWTextureFormat(value: .rgInteger) }
    @objc public static var rgb: TSWTextureFormat { TSWTextureFormat(value: .rgb) }
    @objc public static var rgbInteger: TSWTextureFormat { TSWTextureFormat(value: .rgbInteger) }
    @objc public static var rgba: TSWTextureFormat { TSWTextureFormat(value: .rgba) }
    @objc public static var rgbaInteger: TSWTextureFormat { TSWTextureFormat(value: .rgbaInteger) }
    @objc public static var depth: TSWTextureFormat { TSWTextureFormat(value: .depth) }
    @objc public static var depthStencil: TSWTextureFormat { TSWTextureFormat(value: .depthStencil) }
    @objc public static var rgbPVRTC2BPPV1: TSWTextureFormat { TSWTextureFormat(value: .rgbPVRTC2BPPV1) }
    @objc public static var rgbaPVRTC2BPPV1: TSWTextureFormat { TSWTextureFormat(value: .rgbaPVRTC2BPPV1) }
    @objc public static var rgbPVRTC4BPPV1: TSWTextureFormat { TSWTextureFormat(value: .rgbPVRTC4BPPV1) }
    @objc public static var rgbaPVRTC4BPPV1: TSWTextureFormat { TSWTextureFormat(value: .rgbaPVRTC4BPPV1) }
    @objc public static var rgbS3TCDXT1: TSWTextureFormat { TSWTextureFormat(value: .rgbS3TCDXT1) }
    @objc public static var rgbaS3TCDXT3: TSWTextureFormat { TSWTextureFormat(value: .rgbaS3TCDXT3) }
    @objc public static var rgbaS3TCDXT5: TSWTextureFormat { TSWTextureFormat(value: .rgbaS3TCDXT5) }
    @objc public static var rgbETC1: TSWTextureFormat { TSWTextureFormat(value: .rgbETC1) }
    @objc public static var rgbETC2: TSWTextureFormat { TSWTextureFormat(value: .rgbETC2) }
    @objc public static var rgbaETC2EAC: TSWTextureFormat { TSWTextureFormat(value: .rgbaETC2EAC) }
    @objc public static var r11EAC: TSWTextureFormat { TSWTextureFormat(value: .r11EAC) }
    @objc public static var rg11EAC: TSWTextureFormat { TSWTextureFormat(value: .rg11EAC) }
    @objc public static var rgbBPTCSigned: TSWTextureFormat { TSWTextureFormat(value: .rgbBPTCSigned) }
    @objc public static var rgbBPTCUnsigned: TSWTextureFormat { TSWTextureFormat(value: .rgbBPTCUnsigned) }

    @objc public static var alphaFormat: TSWTextureFormat { TSWTextureFormat(value: AlphaFormat) }
    @objc public static var redFormat: TSWTextureFormat { TSWTextureFormat(value: RedFormat) }
    @objc public static var redIntegerFormat: TSWTextureFormat { TSWTextureFormat(value: RedIntegerFormat) }
    @objc public static var rgFormat: TSWTextureFormat { TSWTextureFormat(value: RGFormat) }
    @objc public static var rgIntegerFormat: TSWTextureFormat { TSWTextureFormat(value: RGIntegerFormat) }
    @objc public static var rgbFormat: TSWTextureFormat { TSWTextureFormat(value: RGBFormat) }
    @objc public static var rgbIntegerFormat: TSWTextureFormat { TSWTextureFormat(value: RGBIntegerFormat) }
    @objc public static var rgbaFormat: TSWTextureFormat { TSWTextureFormat(value: RGBAFormat) }
    @objc public static var rgbaIntegerFormat: TSWTextureFormat { TSWTextureFormat(value: RGBAIntegerFormat) }
    @objc public static var depthFormat: TSWTextureFormat { TSWTextureFormat(value: DepthFormat) }
    @objc public static var depthStencilFormat: TSWTextureFormat { TSWTextureFormat(value: DepthStencilFormat) }
    @objc public static var rgbPVRTC2BPPV1Format: TSWTextureFormat {
        TSWTextureFormat(value: RGB_PVRTC_2BPPV1_Format)
    }
    @objc public static var rgbaPVRTC2BPPV1Format: TSWTextureFormat {
        TSWTextureFormat(value: RGBA_PVRTC_2BPPV1_Format)
    }
    @objc public static var rgbPVRTC4BPPV1Format: TSWTextureFormat {
        TSWTextureFormat(value: RGB_PVRTC_4BPPV1_Format)
    }
    @objc public static var rgbaPVRTC4BPPV1Format: TSWTextureFormat {
        TSWTextureFormat(value: RGBA_PVRTC_4BPPV1_Format)
    }
    @objc public static var rgbS3TCDXT1Format: TSWTextureFormat { TSWTextureFormat(value: RGB_S3TC_DXT1_Format) }
    @objc public static var rgbaS3TCDXT3Format: TSWTextureFormat { TSWTextureFormat(value: RGBA_S3TC_DXT3_Format) }
    @objc public static var rgbaS3TCDXT5Format: TSWTextureFormat { TSWTextureFormat(value: RGBA_S3TC_DXT5_Format) }
    @objc public static var rgbETC1Format: TSWTextureFormat { TSWTextureFormat(value: RGB_ETC1_Format) }
    @objc public static var rgbETC2Format: TSWTextureFormat { TSWTextureFormat(value: RGB_ETC2_Format) }
    @objc public static var rgbaETC2EACFormat: TSWTextureFormat { TSWTextureFormat(value: RGBA_ETC2_EAC_Format) }
    @objc public static var r11EACFormat: TSWTextureFormat { TSWTextureFormat(value: R11_EAC_Format) }
    @objc public static var rg11EACFormat: TSWTextureFormat { TSWTextureFormat(value: RG11_EAC_Format) }
    @objc public static var rgbBPTCSignedFormat: TSWTextureFormat {
        TSWTextureFormat(value: RGB_BPTC_SIGNED_Format)
    }
    @objc public static var rgbBPTCUnsignedFormat: TSWTextureFormat {
        TSWTextureFormat(value: RGB_BPTC_UNSIGNED_Format)
    }
}

@objc(TSWTextureMapping)
@MainActor
public final class TSWTextureMapping: NSObject {
    let value: TextureMapping
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = TextureMapping(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .uv
            valid = false
        }
        super.init()
    }

    init(value: TextureMapping) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWTextureMapping) -> Bool {
        value == other.value
    }

    @objc public static var uv: TSWTextureMapping { TSWTextureMapping(value: .uv) }
    @objc public static var cubeReflection: TSWTextureMapping { TSWTextureMapping(value: .cubeReflection) }
    @objc public static var cubeRefraction: TSWTextureMapping { TSWTextureMapping(value: .cubeRefraction) }
    @objc public static var equirectangularReflection: TSWTextureMapping {
        TSWTextureMapping(value: .equirectangularReflection)
    }
    @objc public static var equirectangularRefraction: TSWTextureMapping {
        TSWTextureMapping(value: .equirectangularRefraction)
    }
    @objc public static var uvMapping: TSWTextureMapping { TSWTextureMapping(value: UVMapping) }
    @objc public static var cubeReflectionMapping: TSWTextureMapping {
        TSWTextureMapping(value: CubeReflectionMapping)
    }
    @objc public static var cubeRefractionMapping: TSWTextureMapping {
        TSWTextureMapping(value: CubeRefractionMapping)
    }
    @objc public static var equirectangularReflectionMapping: TSWTextureMapping {
        TSWTextureMapping(value: EquirectangularReflectionMapping)
    }
    @objc public static var equirectangularRefractionMapping: TSWTextureMapping {
        TSWTextureMapping(value: EquirectangularRefractionMapping)
    }
}

@objc(TSWTextureWrapping)
@MainActor
public final class TSWTextureWrapping: NSObject {
    let value: TextureWrapping
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = TextureWrapping(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .repeatMode
            valid = false
        }
        super.init()
    }

    init(value: TextureWrapping) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWTextureWrapping) -> Bool {
        value == other.value
    }

    @objc public static var repeatMode: TSWTextureWrapping { TSWTextureWrapping(value: .repeatMode) }
    @objc public static var clampToEdge: TSWTextureWrapping { TSWTextureWrapping(value: .clampToEdge) }
    @objc public static var mirroredRepeat: TSWTextureWrapping { TSWTextureWrapping(value: .mirroredRepeat) }
    @objc public static var repeatWrapping: TSWTextureWrapping { TSWTextureWrapping(value: RepeatWrapping) }
    @objc public static var clampToEdgeWrapping: TSWTextureWrapping { TSWTextureWrapping(value: ClampToEdgeWrapping) }
    @objc public static var mirroredRepeatWrapping: TSWTextureWrapping {
        TSWTextureWrapping(value: MirroredRepeatWrapping)
    }
}

@objc(TSWTimer)
@MainActor
public final class TSWTimer: NSObject {
    let value: ThreeCore.Timer

    public override init() {
        value = ThreeCore.Timer()
        super.init()
    }

    init(value: ThreeCore.Timer) {
        self.value = value
        super.init()
    }

    @objc(initWithNow:)
    public init(now: @escaping () -> CGFloat) {
        value = ThreeCore.Timer(now: now)
        super.init()
    }

    @objc public func connect() { value.connect() }
    @objc public func disconnect() { value.disconnect() }
    @objc public func getDelta() -> CGFloat { value.getDelta() }
    @objc public func getElapsed() -> CGFloat { value.getElapsed() }
    @objc public func getTimescale() -> CGFloat { value.getTimescale() }

    @objc(setTimescale:) @discardableResult
    public func setTimescale(_ timescale: CGFloat) -> TSWTimer {
        _ = value.setTimescale(timescale)
        return self
    }

    @objc @discardableResult
    public func reset() -> TSWTimer {
        _ = value.reset()
        return self
    }

    @objc public func dispose() {
        value.dispose()
    }

    @objc @discardableResult
    public func update() -> TSWTimer {
        _ = value.update()
        return self
    }

    @objc(updateWithTimestamp:) @discardableResult
    public func update(timestamp: CGFloat) -> TSWTimer {
        _ = value.update(timestamp)
        return self
    }
}

private func tswTypedArrayKind(named name: String) -> MathUtils.TypedArrayKind? {
    switch name {
    case "float32": return .float32
    case "float64": return .float64
    case "uint32": return .uint32
    case "uint16": return .uint16
    case "uint8": return .uint8
    case "uint8Clamped": return .uint8Clamped
    case "int32": return .int32
    case "int16": return .int16
    case "int8": return .int8
    default: return nil
    }
}

private func tswTypedArrayKindName(_ kind: MathUtils.TypedArrayKind) -> String {
    switch kind {
    case .float32: return "float32"
    case .float64: return "float64"
    case .uint32: return "uint32"
    case .uint16: return "uint16"
    case .uint8: return "uint8"
    case .uint8Clamped: return "uint8Clamped"
    case .int32: return "int32"
    case .int16: return "int16"
    case .int8: return "int8"
    }
}

@objc(TSWTypedArrayKind)
@MainActor
public final class TSWTypedArrayKind: NSObject {
    let value: MathUtils.TypedArrayKind
    let valid: Bool

    @objc(initWithName:)
    public init(name: String) {
        if let resolved = tswTypedArrayKind(named: name) {
            value = resolved
            valid = true
        } else {
            value = .float32
            valid = false
        }
        super.init()
    }

    init(value: MathUtils.TypedArrayKind) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var name: String { tswTypedArrayKindName(value) }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWTypedArrayKind) -> Bool {
        value == other.value
    }

    @objc(kindWithName:)
    public static func kindWithName(_ name: String) -> TSWTypedArrayKind? {
        guard let resolved = tswTypedArrayKind(named: name) else { return nil }
        return TSWTypedArrayKind(value: resolved)
    }

    @objc public static var float32: TSWTypedArrayKind { TSWTypedArrayKind(value: .float32) }
    @objc public static var float64: TSWTypedArrayKind { TSWTypedArrayKind(value: .float64) }
    @objc public static var uint32: TSWTypedArrayKind { TSWTypedArrayKind(value: .uint32) }
    @objc public static var uint16: TSWTypedArrayKind { TSWTypedArrayKind(value: .uint16) }
    @objc public static var uint8: TSWTypedArrayKind { TSWTypedArrayKind(value: .uint8) }
    @objc public static var uint8Clamped: TSWTypedArrayKind { TSWTypedArrayKind(value: .uint8Clamped) }
    @objc public static var int32: TSWTypedArrayKind { TSWTypedArrayKind(value: .int32) }
    @objc public static var int16: TSWTypedArrayKind { TSWTypedArrayKind(value: .int16) }
    @objc public static var int8: TSWTypedArrayKind { TSWTypedArrayKind(value: .int8) }
}

@objc(TSWTypedArrayBuffer)
@MainActor
public final class TSWTypedArrayBuffer: NSObject {
    let value: TypedArrayBuffer

    public override init() {
        value = TypedArrayBuffer([], kind: .float32)
        super.init()
    }

    init(value: TypedArrayBuffer) {
        self.value = value
        super.init()
    }

    @objc(initWithValues:kind:)
    public init(values: [CGFloat], kind: TSWTypedArrayKind) {
        value = TypedArrayBuffer(values, kind: kind.value)
        super.init()
    }

    @objc(initWithIntegerValues:kind:)
    public init(integerValues: [Int64], kind: TSWTypedArrayKind) {
        value = TypedArrayBuffer(integerValues: integerValues, kind: kind.value)
        super.init()
    }

    @objc(initWithKind:count:)
    public init(kind: TSWTypedArrayKind, count: Int) {
        value = TypedArrayBuffer(kind: kind.value, count: count)
        super.init()
    }

    @objc public var byteLength: Int { value.byteLength }

    @objc(equals:)
    public func equals(_ other: TSWTypedArrayBuffer) -> Bool {
        value == other.value
    }
}

@objc(TSWTypedArray)
@MainActor
public final class TSWTypedArray: NSObject {
    var value: TypedArray

    public override init() {
        value = TypedArray()
        super.init()
    }

    init(value: TypedArray) {
        self.value = value
        super.init()
    }

    @objc(initWithValues:kind:)
    public init(values: [CGFloat], kind: TSWTypedArrayKind) {
        value = TypedArray(values, kind: kind.value)
        super.init()
    }

    @objc(initWithKind:length:)
    public init(kind: TSWTypedArrayKind, length: Int) {
        value = TypedArray(kind: kind.value, length: length)
        super.init()
    }

    @objc(initWithBuffer:kind:)
    public init(buffer: TSWTypedArrayBuffer, kind: TSWTypedArrayKind) {
        value = TypedArray(buffer: buffer.value, kind: kind.value)
        super.init()
    }

    @objc(initWithBuffer:kind:byteOffset:length:)
    public init(buffer: TSWTypedArrayBuffer, kind: TSWTypedArrayKind, byteOffset: Int, length: Int) {
        value = TypedArray(
            buffer: buffer.value,
            kind: kind.value,
            byteOffset: byteOffset,
            length: length,
        )
        super.init()
    }

    @objc public var kind: TSWTypedArrayKind { TSWTypedArrayKind(value: value.kind) }
    @objc public var buffer: TSWTypedArrayBuffer { TSWTypedArrayBuffer(value: value.buffer) }
    @objc public var byteOffset: Int { value.byteOffset }
    @objc public var length: Int { value.length }
    @objc public var byteLength: Int { value.byteLength }
    @objc public var elements: [CGFloat] { value.elements }

    @objc(getElementAtIndex:)
    public func getElement(at index: Int) -> CGFloat {
        value[index]
    }

    @objc(setElementAtIndex:value:)
    public func setElement(at index: Int, value element: CGFloat) {
        self.value[index] = element
    }

    @objc(setValues:)
    public func set(_ values: [CGFloat]) {
        value.set(values)
    }

    @objc(setValues:offset:)
    public func set(_ values: [CGFloat], offset: Int) {
        value.set(values, offset: offset)
    }

    @objc(setTypedArray:)
    public func set(_ values: TSWTypedArray) {
        value.set(values.value)
    }

    @objc(setTypedArray:offset:)
    public func set(_ values: TSWTypedArray, offset: Int) {
        value.set(values.value, offset: offset)
    }

    @objc public func toArray() -> [CGFloat] {
        value.toArray()
    }

    @objc public func clone() -> TSWTypedArray {
        TSWTypedArray(value: value.copy())
    }

    @objc(equals:)
    public func equals(_ other: TSWTypedArray) -> Bool {
        value == other.value
    }

    @objc(float32WithValues:)
    public static func float32(_ values: [CGFloat]) -> TSWTypedArray {
        TSWTypedArray(value: TypedArray.float32(values))
    }

    @objc(uint8WithValues:)
    public static func uint8(_ values: [UInt8]) -> TSWTypedArray {
        TSWTypedArray(value: TypedArray.uint8(values))
    }

    @objc(uint8ClampedWithValues:)
    public static func uint8Clamped(_ values: [UInt8]) -> TSWTypedArray {
        TSWTypedArray(value: TypedArray.uint8Clamped(values))
    }

    @objc(int8WithValues:)
    public static func int8(_ values: [Int8]) -> TSWTypedArray {
        TSWTypedArray(value: TypedArray.int8(values))
    }

    @objc(uint16WithValues:)
    public static func uint16(_ values: [UInt16]) -> TSWTypedArray {
        TSWTypedArray(value: TypedArray.uint16(values))
    }

    @objc(int16WithValues:)
    public static func int16(_ values: [Int16]) -> TSWTypedArray {
        TSWTypedArray(value: TypedArray.int16(values))
    }

    @objc(uint32WithValues:)
    public static func uint32(_ values: [UInt32]) -> TSWTypedArray {
        TSWTypedArray(value: TypedArray.uint32(values))
    }

    @objc(int32WithValues:)
    public static func int32(_ values: [Int32]) -> TSWTypedArray {
        TSWTypedArray(value: TypedArray.int32(values))
    }
}

private struct DefaultUniformValue: UniformValue {
    func cloneUniformValue() -> Any { DefaultUniformValue() }
}

@objc(TSWUniformValue)
@MainActor
public final class TSWUniformValue: NSObject {
    let value: any UniformValue

    public override init() {
        value = DefaultUniformValue()
        super.init()
    }

    init(value: any UniformValue) {
        self.value = value
        super.init()
    }

    @objc(initWithVector2:)
    public convenience init(vector2: TSWVector2) {
        self.init(value: vector2.value)
    }

    @objc(initWithVector3:)
    public convenience init(vector3: TSWVector3) {
        self.init(value: vector3.value)
    }

    @objc(initWithVector4:)
    public convenience init(vector4: TSWVector4) {
        self.init(value: vector4.value)
    }

    @objc(initWithMatrix2:)
    public convenience init(matrix2: TSWMatrix2) {
        self.init(value: matrix2.value)
    }

    @objc(initWithMatrix3:)
    public convenience init(matrix3: TSWMatrix3) {
        self.init(value: matrix3.value)
    }

    @objc(initWithMatrix4:)
    public convenience init(matrix4: TSWMatrix4) {
        self.init(value: matrix4.value)
    }

    @objc(initWithEuler:)
    public convenience init(euler: TSWEuler) {
        self.init(value: euler.value)
    }

    @objc(initWithQuaternion:)
    public convenience init(quaternion: TSWQuaternion) {
        self.init(value: quaternion.value)
    }

    @objc(initWithColor:)
    public convenience init(color: TSWColor) {
        self.init(value: color.value)
    }

    @objc(initWithSpherical:)
    public convenience init(spherical: TSWSpherical) {
        self.init(value: spherical.value)
    }

    @objc(initWithCylindrical:)
    public convenience init(cylindrical: TSWCylindrical) {
        self.init(value: cylindrical.value)
    }

    @objc public func cloneUniformValue() -> Any {
        value.cloneUniformValue()
    }
}

@MainActor
private func tswWrapUniforms(_ source: [String: Uniform]) -> [String: TSWUniform] {
    var result: [String: TSWUniform] = [:]
    for (key, uniform) in source {
        result[key] = TSWUniform(uniform: uniform)
    }
    return result
}

@MainActor
private func tswUnwrapUniforms(_ source: [String: TSWUniform]) -> [String: Uniform] {
    var result: [String: Uniform] = [:]
    for (key, wrapper) in source {
        if let uniform = wrapper.uniform {
            result[key] = uniform
        } else {
            let created = Uniform(0.0)
            wrapper.uniform = created
            result[key] = created
        }
    }
    return result
}

@objc(TSWUniformsLib)
@MainActor
public final class TSWUniformsLib: NSObject {
    @objc public static var common: [String: TSWUniform] { tswWrapUniforms(UniformsLib.common) }
    @objc public static var specularmap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.specularmap) }
    @objc public static var envmap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.envmap) }
    @objc public static var aomap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.aomap) }
    @objc public static var lightmap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.lightmap) }
    @objc public static var bumpmap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.bumpmap) }
    @objc public static var normalmap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.normalmap) }
    @objc public static var displacementmap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.displacementmap) }
    @objc public static var roughnessmap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.roughnessmap) }
    @objc public static var metalnessmap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.metalnessmap) }
    @objc public static var emissivemap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.emissivemap) }
    @objc public static var gradientmap: [String: TSWUniform] { tswWrapUniforms(UniformsLib.gradientmap) }
    @objc public static var fog: [String: TSWUniform] { tswWrapUniforms(UniformsLib.fog) }
    @objc public static var lights: [String: TSWUniform] { tswWrapUniforms(UniformsLib.lights) }
}

@objc(TSWUniformsUtils)
@MainActor
public final class TSWUniformsUtils: NSObject {
    @objc(cloneUniforms:)
    public static func cloneUniforms(_ source: [String: TSWUniform]) -> [String: TSWUniform] {
        tswWrapUniforms(UniformsUtils.cloneUniforms(tswUnwrapUniforms(source)))
    }

    @objc(mergeUniforms:)
    public static func mergeUniforms(_ groups: [[String: TSWUniform]]) -> [String: TSWUniform] {
        tswWrapUniforms(UniformsUtils.mergeUniforms(groups.map(tswUnwrapUniforms)))
    }

    @objc(cloneUniformsGroups:)
    public static func cloneUniformsGroups(_ source: [TSWUniformsGroup]) -> [TSWUniformsGroup] {
        let groups = UniformsUtils.cloneUniformsGroups(source.map { $0.value })
        return groups.map { group in
            let wrapper = TSWUniformsGroup()
            wrapper.value.copy(group)
            return wrapper
        }
    }
}

@objc(TSWUpdateRange)
@MainActor
public final class TSWUpdateRange: NSObject {
    var range: UpdateRange

    public override init() {
        range = UpdateRange(start: 0, count: 0)
        super.init()
    }

    init(value: UpdateRange) {
        range = value
        super.init()
    }

    @objc(initWithStart:count:)
    public init(start: Int, count: Int) {
        range = UpdateRange(start: start, count: count)
        super.init()
    }

    @objc public var start: Int {
        get { range.start }
        set { range.start = newValue }
    }

    @objc public var count: Int {
        get { range.count }
        set { range.count = newValue }
    }

    @objc(copy:) @discardableResult
    public func copy(_ other: TSWUpdateRange) -> TSWUpdateRange {
        range = other.range
        return self
    }

    @objc public func clone() -> TSWUpdateRange {
        TSWUpdateRange(value: range)
    }

    @objc(equals:)
    public func equals(_ other: TSWUpdateRange) -> Bool {
        range == other.range
    }
}

@objc(TSWUsage)
@MainActor
public final class TSWUsage: NSObject {
    let value: Usage
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = Usage(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .staticDraw
            valid = false
        }
        super.init()
    }

    init(value: Usage) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWUsage) -> Bool {
        value == other.value
    }

    @objc public static var staticDraw: TSWUsage { TSWUsage(value: .staticDraw) }
    @objc public static var dynamicDraw: TSWUsage { TSWUsage(value: .dynamicDraw) }
    @objc public static var streamDraw: TSWUsage { TSWUsage(value: .streamDraw) }
    @objc public static var staticRead: TSWUsage { TSWUsage(value: .staticRead) }
    @objc public static var dynamicRead: TSWUsage { TSWUsage(value: .dynamicRead) }
    @objc public static var streamRead: TSWUsage { TSWUsage(value: .streamRead) }
    @objc public static var staticCopy: TSWUsage { TSWUsage(value: .staticCopy) }
    @objc public static var dynamicCopy: TSWUsage { TSWUsage(value: .dynamicCopy) }
    @objc public static var streamCopy: TSWUsage { TSWUsage(value: .streamCopy) }
    @objc public static var staticDrawUsage: TSWUsage { TSWUsage(value: StaticDrawUsage) }
    @objc public static var dynamicDrawUsage: TSWUsage { TSWUsage(value: DynamicDrawUsage) }
    @objc public static var streamDrawUsage: TSWUsage { TSWUsage(value: StreamDrawUsage) }
    @objc public static var staticReadUsage: TSWUsage { TSWUsage(value: StaticReadUsage) }
    @objc public static var dynamicReadUsage: TSWUsage { TSWUsage(value: DynamicReadUsage) }
    @objc public static var streamReadUsage: TSWUsage { TSWUsage(value: StreamReadUsage) }
    @objc public static var staticCopyUsage: TSWUsage { TSWUsage(value: StaticCopyUsage) }
    @objc public static var dynamicCopyUsage: TSWUsage { TSWUsage(value: DynamicCopyUsage) }
    @objc public static var streamCopyUsage: TSWUsage { TSWUsage(value: StreamCopyUsage) }
}
