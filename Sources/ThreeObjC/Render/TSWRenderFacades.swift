import CoreGraphics
import Foundation
import Metal
import MetalKit
import QuartzCore
import ThreeSwift

@MainActor
@objc(TSWMetalCanvas)
public protocol TSWMetalCanvas: AnyObject {
    @objc var drawableSize: CGSize { get set }
    @objc var pixelFormat: MTLPixelFormat { get }
    @objc var sampleCount: Int { get }
    @objc(makeRenderPassDescriptorWithClearColor:)
    func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor?
    @objc(presentCommandBuffer:)
    func present(commandBuffer: any MTLCommandBuffer)
}

@objc(TSWMetalPoint)
@MainActor
public final class TSWMetalPoint: NSObject {
    var value: CGPoint

    public override init() {
        value = CGPoint(x: 0, y: 0)
        super.init()
    }

    @objc(initWithX:y:)
    public init(x: Double, y: Double) {
        value = CGPoint(x: x, y: y)
        super.init()
    }

    init(value: CGPoint) {
        self.value = value
        super.init()
    }

    @objc public var x: Double { value.x }
    @objc public var y: Double { value.y }

    @objc(equals:)
    public func equals(_ other: TSWMetalPoint) -> Bool {
        value == other.value
    }
}

@objc(TSWMetalModifiers)
@MainActor
public final class TSWMetalModifiers: NSObject {
    var value: MetalModifiers

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        value = MetalModifiers(rawValue: rawValue)
        super.init()
    }

    init(value: MetalModifiers) {
        self.value = value
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isEmpty: Bool { value.isEmpty }

    @objc(contains:)
    public func contains(_ other: TSWMetalModifiers) -> Bool {
        value.contains(other.value)
    }

    @objc(union:)
    public func union(_ other: TSWMetalModifiers) -> TSWMetalModifiers {
        TSWMetalModifiers(value: value.union(other.value))
    }

    @objc(intersection:)
    public func intersection(_ other: TSWMetalModifiers) -> TSWMetalModifiers {
        TSWMetalModifiers(value: value.intersection(other.value))
    }

    @objc public static var shift: TSWMetalModifiers { TSWMetalModifiers(value: .shift) }
    @objc public static var control: TSWMetalModifiers { TSWMetalModifiers(value: .control) }
    @objc public static var option: TSWMetalModifiers { TSWMetalModifiers(value: .option) }
    @objc public static var command: TSWMetalModifiers { TSWMetalModifiers(value: .command) }
    @objc public static var capsLock: TSWMetalModifiers { TSWMetalModifiers(value: .capsLock) }
    @objc public static var function: TSWMetalModifiers { TSWMetalModifiers(value: .function) }
}

@objc(TSWMetalPointerButton)
@MainActor
public final class TSWMetalPointerButton: NSObject {
    let value: MetalPointerButton
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        switch rawValue {
        case 0: value = .primary
        case 1: value = .secondary
        case 2: value = .middle
        case 3: value = .none
        default:
            value = .primary
            valid = false
            super.init()
            return
        }
        valid = true
        super.init()
    }

    init(value: MetalPointerButton) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int {
        switch value {
        case .primary: return 0
        case .secondary: return 1
        case .middle: return 2
        case .none: return 3
        }
    }

    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWMetalPointerButton) -> Bool {
        value == other.value
    }

    @objc public static var primary: TSWMetalPointerButton { TSWMetalPointerButton(value: .primary) }
    @objc public static var secondary: TSWMetalPointerButton { TSWMetalPointerButton(value: .secondary) }
    @objc public static var middle: TSWMetalPointerButton { TSWMetalPointerButton(value: .middle) }
    @objc public static var none: TSWMetalPointerButton { TSWMetalPointerButton(value: .none) }
}

@objc(TSWMetalGestureKind)
@MainActor
public final class TSWMetalGestureKind: NSObject {
    let value: MetalGestureKind
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        switch rawValue {
        case 0:
            value = .pinch
            valid = true
        case 1:
            value = .rotate
            valid = true
        default:
            value = .pinch
            valid = false
        }
        super.init()
    }

    init(value: MetalGestureKind) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int {
        switch value {
        case .pinch: return 0
        case .rotate: return 1
        }
    }

    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWMetalGestureKind) -> Bool {
        value == other.value
    }

    @objc public static var pinch: TSWMetalGestureKind { TSWMetalGestureKind(value: .pinch) }
    @objc public static var rotate: TSWMetalGestureKind { TSWMetalGestureKind(value: .rotate) }
}

@objc(TSWMetalPointerEvent)
@MainActor
public final class TSWMetalPointerEvent: NSObject {
    var value: MetalPointerEvent

    public override init() {
        value = MetalPointerEvent(
            phase: .began,
            location: CGPoint(x: 0, y: 0),
            pixelLocation: CGPoint(x: 0, y: 0),
        )
        super.init()
    }

    init(value: MetalPointerEvent) {
        self.value = value
        super.init()
    }

    @objc(initWithPhase:location:pixelLocation:button:modifiers:timestamp:pointerId:pressure:)
    public init(
        phase: Int,
        location: TSWMetalPoint,
        pixelLocation: TSWMetalPoint,
        button: TSWMetalPointerButton,
        modifiers: TSWMetalModifiers,
        timestamp: Double,
        pointerId: Int,
        pressure: Double,
    ) {
        value = MetalPointerEvent(
            phase: Self.phaseValue(phase),
            location: location.value,
            pixelLocation: pixelLocation.value,
            button: button.value,
            modifiers: modifiers.value,
            timestamp: timestamp,
            pointerId: pointerId,
            pressure: pressure,
        )
        super.init()
    }

    @objc(initWithPhase:location:pixelLocation:)
    public convenience init(phase: Int, location: TSWMetalPoint, pixelLocation: TSWMetalPoint) {
        self.init(
            phase: phase,
            location: location,
            pixelLocation: pixelLocation,
            button: TSWMetalPointerButton(value: .primary),
            modifiers: TSWMetalModifiers(value: []),
            timestamp: 0,
            pointerId: 0,
            pressure: 0,
        )
    }

    @objc public static let phaseBegan: Int = 0
    @objc public static let phaseMoved: Int = 1
    @objc public static let phaseEnded: Int = 2
    @objc public static let phaseCancelled: Int = 3
    @objc public static let phaseHover: Int = 4

    @objc public var phase: Int { Self.phaseCode(value.phase) }
    @objc public var location: TSWMetalPoint { TSWMetalPoint(value: value.location) }
    @objc public var pixelLocation: TSWMetalPoint { TSWMetalPoint(value: value.pixelLocation) }
    @objc public var button: TSWMetalPointerButton { TSWMetalPointerButton(value: value.button) }
    @objc public var modifiers: TSWMetalModifiers { TSWMetalModifiers(value: value.modifiers) }
    @objc public var timestamp: Double { value.timestamp }
    @objc public var pointerId: Int { value.pointerId }
    @objc public var pressure: Double { value.pressure }

    private static func phaseValue(_ code: Int) -> MetalPointerEvent.Phase {
        switch code {
        case 0: return .began
        case 1: return .moved
        case 2: return .ended
        case 3: return .cancelled
        case 4: return .hover
        default: return .began
        }
    }

    private static func phaseCode(_ phase: MetalPointerEvent.Phase) -> Int {
        switch phase {
        case .began: return 0
        case .moved: return 1
        case .ended: return 2
        case .cancelled: return 3
        case .hover: return 4
        }
    }
}

@objc(TSWMetalKeyEvent)
@MainActor
public final class TSWMetalKeyEvent: NSObject {
    var value: MetalKeyEvent

    public override init() {
        value = MetalKeyEvent(phase: .down, keyCode: 0)
        super.init()
    }

    init(value: MetalKeyEvent) {
        self.value = value
        super.init()
    }

    @objc(initWithPhase:keyCode:characters:isRepeat:modifiers:timestamp:)
    public init(
        phase: Int,
        keyCode: Int,
        characters: String,
        isRepeat: Bool,
        modifiers: TSWMetalModifiers,
        timestamp: Double,
    ) {
        value = MetalKeyEvent(
            phase: Self.phaseValue(phase),
            keyCode: keyCode,
            characters: characters,
            isRepeat: isRepeat,
            modifiers: modifiers.value,
            timestamp: timestamp,
        )
        super.init()
    }

    @objc public static let phaseDown: Int = 0
    @objc public static let phaseUp: Int = 1

    @objc public var phase: Int { value.phase == .down ? 0 : 1 }
    @objc public var keyCode: Int { value.keyCode }
    @objc public var characters: String { value.characters }
    @objc public var isRepeat: Bool { value.isRepeat }
    @objc public var modifiers: TSWMetalModifiers { TSWMetalModifiers(value: value.modifiers) }
    @objc public var timestamp: Double { value.timestamp }

    private static func phaseValue(_ code: Int) -> MetalKeyEvent.Phase {
        code == 1 ? .up : .down
    }
}

@objc(TSWMetalScrollEvent)
@MainActor
public final class TSWMetalScrollEvent: NSObject {
    var value: MetalScrollEvent

    public override init() {
        value = MetalScrollEvent(
            location: CGPoint(x: 0, y: 0),
            pixelLocation: CGPoint(x: 0, y: 0),
            deltaX: 0,
            deltaY: 0,
        )
        super.init()
    }

    init(value: MetalScrollEvent) {
        self.value = value
        super.init()
    }

    @objc(initWithLocation:pixelLocation:deltaX:deltaY:isPrecise:modifiers:timestamp:)
    public init(
        location: TSWMetalPoint,
        pixelLocation: TSWMetalPoint,
        deltaX: Double,
        deltaY: Double,
        isPrecise: Bool,
        modifiers: TSWMetalModifiers,
        timestamp: Double,
    ) {
        value = MetalScrollEvent(
            location: location.value,
            pixelLocation: pixelLocation.value,
            deltaX: deltaX,
            deltaY: deltaY,
            isPrecise: isPrecise,
            modifiers: modifiers.value,
            timestamp: timestamp,
        )
        super.init()
    }

    @objc(initWithLocation:pixelLocation:deltaX:deltaY:)
    public convenience init(
        location: TSWMetalPoint,
        pixelLocation: TSWMetalPoint,
        deltaX: Double,
        deltaY: Double,
    ) {
        self.init(
            location: location,
            pixelLocation: pixelLocation,
            deltaX: deltaX,
            deltaY: deltaY,
            isPrecise: false,
            modifiers: TSWMetalModifiers(value: []),
            timestamp: 0,
        )
    }

    @objc public var location: TSWMetalPoint { TSWMetalPoint(value: value.location) }
    @objc public var pixelLocation: TSWMetalPoint { TSWMetalPoint(value: value.pixelLocation) }
    @objc public var deltaX: Double { value.deltaX }
    @objc public var deltaY: Double { value.deltaY }
    @objc public var isPrecise: Bool { value.isPrecise }
    @objc public var modifiers: TSWMetalModifiers { TSWMetalModifiers(value: value.modifiers) }
    @objc public var timestamp: Double { value.timestamp }
}

@objc(TSWMetalGestureEvent)
@MainActor
public final class TSWMetalGestureEvent: NSObject {
    var underlying: MetalGestureEvent

    public override init() {
        underlying = MetalGestureEvent(
            kind: .pinch,
            value: 1,
            location: CGPoint(x: 0, y: 0),
            pixelLocation: CGPoint(x: 0, y: 0),
            isActive: false,
        )
        super.init()
    }

    init(value: MetalGestureEvent) {
        self.underlying = value
        super.init()
    }

    @objc(initWithKind:value:location:pixelLocation:isActive:timestamp:)
    public init(
        kind: TSWMetalGestureKind,
        value: Double,
        location: TSWMetalPoint,
        pixelLocation: TSWMetalPoint,
        isActive: Bool,
        timestamp: Double,
    ) {
        self.underlying = MetalGestureEvent(
            kind: kind.value,
            value: value,
            location: location.value,
            pixelLocation: pixelLocation.value,
            isActive: isActive,
            timestamp: timestamp,
        )
        super.init()
    }

    @objc public var kind: TSWMetalGestureKind { TSWMetalGestureKind(value: underlying.kind) }
    @objc public var value: Double { underlying.value }
    @objc public var location: TSWMetalPoint { TSWMetalPoint(value: underlying.location) }
    @objc public var pixelLocation: TSWMetalPoint { TSWMetalPoint(value: underlying.pixelLocation) }
    @objc public var isActive: Bool { underlying.isActive }
    @objc public var timestamp: Double { underlying.timestamp }
}

@objc(TSWMetalViewEvent)
@MainActor
public final class TSWMetalViewEvent: NSObject {
    let value: MetalViewEvent

    init(value: MetalViewEvent) {
        self.value = value
        super.init()
    }

    @objc(initWithPointerEvent:)
    public init(pointerEvent: TSWMetalPointerEvent) {
        value = .pointer(pointerEvent.value)
        super.init()
    }

    @objc(initWithKeyEvent:)
    public init(keyEvent: TSWMetalKeyEvent) {
        value = .key(keyEvent.value)
        super.init()
    }

    @objc(initWithScrollEvent:)
    public init(scrollEvent: TSWMetalScrollEvent) {
        value = .scroll(scrollEvent.value)
        super.init()
    }

    @objc(initWithGestureEvent:)
    public init(gestureEvent: TSWMetalGestureEvent) {
        value = .gesture(gestureEvent.underlying)
        super.init()
    }

    @objc public static let kindPointer: Int = 0
    @objc public static let kindKey: Int = 1
    @objc public static let kindScroll: Int = 2
    @objc public static let kindGesture: Int = 3

    @objc public var kind: Int {
        switch value {
        case .pointer: return 0
        case .key: return 1
        case .scroll: return 2
        case .gesture: return 3
        }
    }

    @objc public var pointerEvent: TSWMetalPointerEvent? {
        if case .pointer(let event) = value { return TSWMetalPointerEvent(value: event) }
        return nil
    }

    @objc public var keyEvent: TSWMetalKeyEvent? {
        if case .key(let event) = value { return TSWMetalKeyEvent(value: event) }
        return nil
    }

    @objc public var scrollEvent: TSWMetalScrollEvent? {
        if case .scroll(let event) = value { return TSWMetalScrollEvent(value: event) }
        return nil
    }

    @objc public var gestureEvent: TSWMetalGestureEvent? {
        if case .gesture(let event) = value { return TSWMetalGestureEvent(value: event) }
        return nil
    }
}

@objc(TSWMetalCaptureError)
@MainActor
public final class TSWMetalCaptureError: NSObject {
    private let value: MetalCaptureError?
    private let fallbackMessage: String

    public override init() {
        value = nil
        fallbackMessage = "Metal frame capture error"
        super.init()
    }

    init(value: MetalCaptureError) {
        self.value = value
        fallbackMessage = ""
        super.init()
    }

    @objc(initWithCode:message:)
    public init(code: Int, message: String?) {
        let message = message ?? ""
        switch code {
        case 0: value = .alreadyCapturing
        case 1: value = .unsupportedDestination
        case 2: value = .unavailable
        case 3: value = .startFailed(message)
        default: value = nil
        }
        fallbackMessage = message.isEmpty ? "Metal frame capture error" : message
        super.init()
    }

    @objc public var code: Int {
        guard let value else { return -1 }
        switch value {
        case .alreadyCapturing: return 0
        case .unsupportedDestination: return 1
        case .unavailable: return 2
        case .startFailed: return 3
        }
    }

    @objc public var errorDescription: String {
        guard let value else { return fallbackMessage }
        return value.description
    }

    @objc public var localizedDescription: String { errorDescription }

    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: code, userInfo: [NSLocalizedDescriptionKey: errorDescription])
    }

    @objc public static func alreadyCapturing() -> TSWMetalCaptureError {
        TSWMetalCaptureError(value: .alreadyCapturing)
    }

    @objc public static func unsupportedDestination() -> TSWMetalCaptureError {
        TSWMetalCaptureError(value: .unsupportedDestination)
    }

    @objc public static func unavailable() -> TSWMetalCaptureError {
        TSWMetalCaptureError(value: .unavailable)
    }

    @objc(startFailedWithMessage:)
    public static func startFailed(message: String) -> TSWMetalCaptureError {
        TSWMetalCaptureError(value: .startFailed(message))
    }
}

@objc(TSWMetalBinaryArchiveError)
@MainActor
public final class TSWMetalBinaryArchiveError: NSObject {
    private let value: MetalBinaryArchiveError?
    private let fallbackMessage: String

    public override init() {
        value = nil
        fallbackMessage = "Metal binary archive error"
        super.init()
    }

    init(value: MetalBinaryArchiveError) {
        self.value = value
        fallbackMessage = ""
        super.init()
    }

    @objc(initWithCode:message:)
    public init(code: Int, message: String?) {
        let message = message ?? ""
        switch code {
        case 0: value = .noDevice
        case 1: value = .creationFailed
        case 2: value = .pipelineAdditionFailed(message)
        case 3: value = .serializationFailed(message)
        default: value = nil
        }
        fallbackMessage = message.isEmpty ? "Metal binary archive error" : message
        super.init()
    }

    @objc public var code: Int {
        guard let value else { return -1 }
        switch value {
        case .noDevice: return 0
        case .creationFailed: return 1
        case .pipelineAdditionFailed: return 2
        case .serializationFailed: return 3
        }
    }

    @objc public var errorDescription: String {
        guard let value else { return fallbackMessage }
        return value.description
    }

    @objc public var localizedDescription: String { errorDescription }

    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: code, userInfo: [NSLocalizedDescriptionKey: errorDescription])
    }

    @objc public static func noDevice() -> TSWMetalBinaryArchiveError {
        TSWMetalBinaryArchiveError(value: .noDevice)
    }

    @objc public static func creationFailed() -> TSWMetalBinaryArchiveError {
        TSWMetalBinaryArchiveError(value: .creationFailed)
    }

    @objc(pipelineAdditionFailedWithMessage:)
    public static func pipelineAdditionFailed(message: String) -> TSWMetalBinaryArchiveError {
        TSWMetalBinaryArchiveError(value: .pipelineAdditionFailed(message))
    }

    @objc(serializationFailedWithMessage:)
    public static func serializationFailed(message: String) -> TSWMetalBinaryArchiveError {
        TSWMetalBinaryArchiveError(value: .serializationFailed(message))
    }
}

@objc(TSWMetalRayTracingError)
@MainActor
public final class TSWMetalRayTracingError: NSObject {
    private let value: MetalRayTracingError?
    private let fallbackMessage: String

    public override init() {
        value = nil
        fallbackMessage = "Metal ray tracing error"
        super.init()
    }

    init(value: MetalRayTracingError) {
        self.value = value
        fallbackMessage = ""
        super.init()
    }

    @objc(initWithCode:message:)
    public init(code: Int, message: String?) {
        let message = message ?? ""
        switch code {
        case 0: value = .unsupportedDevice
        case 1: value = .noCommandQueue
        case 2: value = .emptyGeometry
        case 3: value = .emptyScene
        case 4: value = .accelerationStructureCreation
        case 5: value = .commandBuffer
        case 6: value = .notBuilt
        case 7: value = .shaderCompilation(message)
        case 8: value = .pipelineCreation
        case 9: value = .invalidRay
        default: value = nil
        }
        fallbackMessage = message.isEmpty ? "Metal ray tracing error" : message
        super.init()
    }

    @objc public var code: Int {
        guard let value else { return -1 }
        switch value {
        case .unsupportedDevice: return 0
        case .noCommandQueue: return 1
        case .emptyGeometry: return 2
        case .emptyScene: return 3
        case .accelerationStructureCreation: return 4
        case .commandBuffer: return 5
        case .notBuilt: return 6
        case .shaderCompilation: return 7
        case .pipelineCreation: return 8
        case .invalidRay: return 9
        }
    }

    @objc public var errorDescription: String {
        guard let value else { return fallbackMessage }
        return value.description
    }

    @objc public var localizedDescription: String { errorDescription }

    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: code, userInfo: [NSLocalizedDescriptionKey: errorDescription])
    }

    @objc public static func unsupportedDevice() -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .unsupportedDevice)
    }

    @objc public static func noCommandQueue() -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .noCommandQueue)
    }

    @objc public static func emptyGeometry() -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .emptyGeometry)
    }

    @objc public static func emptyScene() -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .emptyScene)
    }

    @objc public static func accelerationStructureCreation() -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .accelerationStructureCreation)
    }

    @objc public static func commandBuffer() -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .commandBuffer)
    }

    @objc public static func notBuilt() -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .notBuilt)
    }

    @objc(shaderCompilationWithMessage:)
    public static func shaderCompilation(message: String) -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .shaderCompilation(message))
    }

    @objc public static func pipelineCreation() -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .pipelineCreation)
    }

    @objc public static func invalidRay() -> TSWMetalRayTracingError {
        TSWMetalRayTracingError(value: .invalidRay)
    }
}

@objc(TSWMetalRenderError)
@MainActor
public final class TSWMetalRenderError: NSObject {
    private let value: MetalRenderError?
    private let fallbackMessage: String

    public override init() {
        value = nil
        fallbackMessage = "Metal render error"
        super.init()
    }

    init(value: MetalRenderError) {
        self.value = value
        fallbackMessage = ""
        super.init()
    }

    @objc(initWithCode:message:)
    public init(code: Int, message: String?) {
        let message = message ?? ""
        switch code {
        case 0: value = .noDevice
        case 1: value = .shaderCompilation(message)
        case 2: value = .textureCreation
        case 3: value = .bufferCreation
        case 4: value = .pipelineCreation(message)
        case 5: value = .commandBuffer
        case 6: value = .renderPass
        case 7: value = .readbackFailed
        case 8: value = .invalidRenderTarget(message)
        default: value = nil
        }
        fallbackMessage = message.isEmpty ? "Metal render error" : message
        super.init()
    }

    @objc public var code: Int {
        guard let value else { return -1 }
        switch value {
        case .noDevice: return 0
        case .shaderCompilation: return 1
        case .textureCreation: return 2
        case .bufferCreation: return 3
        case .pipelineCreation: return 4
        case .commandBuffer: return 5
        case .renderPass: return 6
        case .readbackFailed: return 7
        case .invalidRenderTarget: return 8
        }
    }

    @objc public var errorDescription: String {
        guard let value else { return fallbackMessage }
        return value.description
    }

    @objc public var localizedDescription: String { errorDescription }

    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: code, userInfo: [NSLocalizedDescriptionKey: errorDescription])
    }

    @objc public static func noDevice() -> TSWMetalRenderError {
        TSWMetalRenderError(value: .noDevice)
    }

    @objc(shaderCompilationWithMessage:)
    public static func shaderCompilation(message: String) -> TSWMetalRenderError {
        TSWMetalRenderError(value: .shaderCompilation(message))
    }

    @objc public static func textureCreation() -> TSWMetalRenderError {
        TSWMetalRenderError(value: .textureCreation)
    }

    @objc public static func bufferCreation() -> TSWMetalRenderError {
        TSWMetalRenderError(value: .bufferCreation)
    }

    @objc(pipelineCreationWithMessage:)
    public static func pipelineCreation(message: String) -> TSWMetalRenderError {
        TSWMetalRenderError(value: .pipelineCreation(message))
    }

    @objc public static func commandBuffer() -> TSWMetalRenderError {
        TSWMetalRenderError(value: .commandBuffer)
    }

    @objc public static func renderPass() -> TSWMetalRenderError {
        TSWMetalRenderError(value: .renderPass)
    }

    @objc public static func readbackFailed() -> TSWMetalRenderError {
        TSWMetalRenderError(value: .readbackFailed)
    }

    @objc(invalidRenderTargetWithMessage:)
    public static func invalidRenderTarget(message: String) -> TSWMetalRenderError {
        TSWMetalRenderError(value: .invalidRenderTarget(message))
    }
}

@objc(TSWMetalDisplayTraits)
@MainActor
public final class TSWMetalDisplayTraits: NSObject {
    var value: MetalDisplayTraits

    public override init() {
        value = MetalDisplayTraits()
        super.init()
    }

    init(value: MetalDisplayTraits) {
        self.value = value
        super.init()
    }

    @objc(
        initWithPixelScale:
        nativeScale:
        maximumFramesPerSecond:
        displayCount:
        isReduceMotionEnabled:
        screenPixelSize:
        screenPointSize:
    )
    public init(
        pixelScale: Double,
        nativeScale: Double,
        maximumFramesPerSecond: Int,
        displayCount: Int,
        isReduceMotionEnabled: Bool,
        screenPixelSize: TSWMetalPoint,
        screenPointSize: TSWMetalPoint,
    ) {
        value = MetalDisplayTraits(
            pixelScale: pixelScale,
            nativeScale: nativeScale,
            maximumFramesPerSecond: maximumFramesPerSecond,
            displayCount: displayCount,
            isReduceMotionEnabled: isReduceMotionEnabled,
            screenPixelSize: screenPixelSize.value,
            screenPointSize: screenPointSize.value,
        )
        super.init()
    }

    @objc public static var current: TSWMetalDisplayTraits {
        TSWMetalDisplayTraits(value: MetalDisplayTraits.current)
    }

    @objc public var pixelScale: Double { value.pixelScale }
    @objc public var nativeScale: Double { value.nativeScale }
    @objc public var maximumFramesPerSecond: Int { value.maximumFramesPerSecond }
    @objc public var displayCount: Int { value.displayCount }
    @objc public var isReduceMotionEnabled: Bool { value.isReduceMotionEnabled }
    @objc public var screenPixelSize: TSWMetalPoint { TSWMetalPoint(value: value.screenPixelSize) }
    @objc public var screenPointSize: TSWMetalPoint { TSWMetalPoint(value: value.screenPointSize) }
    @objc public var isProMotion: Bool { value.isProMotion }
    @objc public var preferredFramesPerSecond: Int { value.preferredFramesPerSecond }

    @objc(equals:)
    public func equals(_ other: TSWMetalDisplayTraits) -> Bool {
        value == other.value
    }
}

@objc(TSWMetalFrameMetrics)
@MainActor
public final class TSWMetalFrameMetrics: NSObject {
    let value: MetalFrameMetrics

    init(value: MetalFrameMetrics) {
        self.value = value
        super.init()
    }

    @objc public var frameCount: Int { value.frameCount }
    @objc public var averageFrameTime: Double { value.averageFrameTime }
    @objc public var minimumFrameTime: Double { value.minimumFrameTime }
    @objc public var maximumFrameTime: Double { value.maximumFrameTime }
    @objc public var framesPerSecond: Double { value.framesPerSecond }

    @objc(equals:)
    public func equals(_ other: TSWMetalFrameMetrics) -> Bool {
        value == other.value
    }
}

@objc(TSWMetalFrameMetricsRecorder)
@MainActor
public final class TSWMetalFrameMetricsRecorder: NSObject {
    let value: MetalFrameMetricsRecorder

    public override init() {
        value = MetalFrameMetricsRecorder()
        super.init()
    }

    @objc(initWithCapacity:)
    public init(capacity: Int) {
        value = MetalFrameMetricsRecorder(capacity: capacity)
        super.init()
    }

    @objc public func record(_ timestamp: Double) {
        let recorder = value
        Task {
            await recorder.record(timestamp)
        }
    }

    @objc(snapshotWithCompletion:)
    public func snapshot(completion: @escaping (TSWMetalFrameMetrics) -> Void) {
        let recorder = value
        Task { @MainActor in
            let metrics = await recorder.snapshot()
            completion(TSWMetalFrameMetrics(value: metrics))
        }
    }

    @objc public func reset() {
        let recorder = value
        Task {
            await recorder.reset()
        }
    }
}

@objc(TSWMetalDeviceCapabilitiesThreadgroupSize)
@MainActor
public final class TSWMetalDeviceCapabilitiesThreadgroupSize: NSObject {
    let value: MetalDeviceCapabilities.MetalThreadgroupSize

    init(value: MetalDeviceCapabilities.MetalThreadgroupSize) {
        self.value = value
        super.init()
    }

    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var depth: Int { value.depth }
}

@objc(TSWMetalDeviceCapabilities)
@MainActor
public final class TSWMetalDeviceCapabilities: NSObject {
    let value: MetalDeviceCapabilities

    init(value: MetalDeviceCapabilities) {
        self.value = value
        super.init()
    }

    @objc(initWithRenderer:)
    public convenience init(renderer: TSWRenderer) {
        self.init(value: renderer.renderer.deviceCapabilities)
    }

    @objc public var name: String { value.name }
    @objc public var hasUnifiedMemory: Bool { value.hasUnifiedMemory }
    @objc public var recommendedMaxWorkingSetSize: UInt64 { value.recommendedMaxWorkingSetSize }
    @objc public var maxBufferLength: Int { value.maxBufferLength }
    @objc public var maxThreadsPerThreadgroup: TSWMetalDeviceCapabilitiesThreadgroupSize {
        TSWMetalDeviceCapabilitiesThreadgroupSize(value: value.maxThreadsPerThreadgroup)
    }
    @objc public var argumentBuffersTier: Int { value.argumentBuffersTier }
    @objc public var readWriteTextureTier: Int { value.readWriteTextureTier }
    @objc public var supportedSampleCounts: [Int] { value.supportedSampleCounts }
    @objc public var supportsApple7: Bool { value.supportsApple7 }
    @objc public var supportsApple8: Bool { value.supportsApple8 }
    @objc public var supportsApple9: Bool { value.supportsApple9 }
    @objc public var supportsMac2: Bool { value.supportsMac2 }
    @objc public var supportsRaytracing: Bool { value.supportsRaytracing }
    @objc public var supportsRaytracingFromRender: Bool { value.supportsRaytracingFromRender }
    @objc public var supportsFunctionPointers: Bool { value.supportsFunctionPointers }
    @objc public var supportsFunctionPointersFromRender: Bool { value.supportsFunctionPointersFromRender }
    @objc public var supportsDynamicLibraries: Bool { value.supportsDynamicLibraries }

    @objc(equals:)
    public func equals(_ other: TSWMetalDeviceCapabilities) -> Bool {
        value == other.value
    }
}

@objc(TSWMetalReadback)
@MainActor
public final class TSWMetalReadback: NSObject {
    var value: MetalReadback

    public override init() {
        value = MetalReadback(width: 0, height: 0, pixels: [])
        super.init()
    }

    @objc(initWithWidth:height:pixels:)
    public init(width: Int, height: Int, pixels: [UInt8]) {
        value = MetalReadback(width: width, height: height, pixels: pixels)
        super.init()
    }

    init(value: MetalReadback) {
        self.value = value
        super.init()
    }

    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var pixels: [UInt8] { value.pixels }
    @objc public var bytesPerRow: Int { value.bytesPerRow }

    @objc(equals:)
    public func equals(_ other: TSWMetalReadback) -> Bool {
        value == other.value
    }
}

@objc(TSWMetalCubeRenderTarget)
@MainActor
public final class TSWMetalCubeRenderTarget: NSObject {
    let value: MetalCubeRenderTarget

    init(value: MetalCubeRenderTarget) {
        self.value = value
        super.init()
    }

    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var pixelFormat: MTLPixelFormat { value.pixelFormat }
    @objc public var texture: TSWTexture { TSWTexture(texture: value.texture) }
    @objc public var mipLevelCount: Int { value.mipLevelCount }
    @objc public var isDisposed: Bool { value.isDisposed }

    @objc(readFaceRGBAWithFace:error:)
    public func readFaceRGBA(face: Int) throws -> [CGFloat] {
        try value.readFaceRGBA(face: face).map { CGFloat($0) }
    }

    @objc public func dispose() {
        value.dispose()
    }
}

@objc(TSWMetalFrameCapture)
@MainActor
public final class TSWMetalFrameCapture: NSObject {
    let value: MetalFrameCapture

    init(value: MetalFrameCapture) {
        self.value = value
        super.init()
    }

    @objc public static let destinationGPUTrace: Int = 0
    @objc public static let destinationDeveloperTools: Int = 1

    @objc public var outputURL: URL? { value.outputURL }
    @objc public var isCapturing: Bool { value.isCapturing }

    @objc(startWithDestination:outputURL:error:)
    public func start(destination: Int, outputURL: URL?) throws {
        let mapped: MetalFrameCapture.Destination = destination == 1 ? .developerTools : .gpuTrace
        try value.start(destination: mapped, outputURL: outputURL)
    }

    @objc(startWithOutputURL:error:)
    public func start(outputURL: URL?) throws {
        try value.start(destination: .gpuTrace, outputURL: outputURL)
    }

    @objc public func stop() {
        value.stop()
    }
}

@objc(TSWMetalHeapAllocator)
@MainActor
public final class TSWMetalHeapAllocator: NSObject {
    let value: MetalHeapAllocator

    @objc(initWithDevice:size:storageMode:error:)
    public init(device: (any MTLDevice)?, size: Int, storageMode: MTLStorageMode) throws {
        value = try MetalHeapAllocator(device: device, size: size, storageMode: storageMode)
        super.init()
    }

    @objc(initWithSize:storageMode:error:)
    public convenience init(size: Int, storageMode: MTLStorageMode) throws {
        try self.init(device: nil, size: size, storageMode: storageMode)
    }

    @objc public var device: any MTLDevice { value.device }
    @objc public var heap: any MTLHeap { value.heap }
    @objc public var size: Int { value.size }
    @objc public var usedSize: Int { value.usedSize }
    @objc public var currentAllocatedSize: Int { value.currentAllocatedSize }

    @objc(maxAvailableSizeWithAlignment:)
    public func maxAvailableSize(alignment: Int) -> Int {
        value.maxAvailableSize(alignment: alignment)
    }

    @objc(maxAvailableSize)
    public func maxAvailableSize() -> Int {
        value.maxAvailableSize()
    }

    @objc(makeBufferWithLength:error:)
    public func makeBuffer(length: Int) throws -> any MTLBuffer {
        try value.makeBuffer(length: length)
    }

    @objc(makeBufferWithLength:options:error:)
    public func makeBuffer(length: Int, options rawValue: UInt) throws -> any MTLBuffer {
        try value.makeBuffer(
            length: length,
            options: MTLResourceOptions(rawValue: rawValue),
        )
    }

    @objc(makeTextureWithDescriptor:error:)
    public func makeTexture(descriptor: MTLTextureDescriptor) throws -> any MTLTexture {
        try value.makeTexture(descriptor: descriptor)
    }

    @objc(setPurgeableState:)
    @discardableResult
    public func setPurgeableState(_ state: MTLPurgeableState) -> MTLPurgeableState {
        value.setPurgeableState(state)
    }
}

@objc(TSWMetalPipelineArchive)
@MainActor
public final class TSWMetalPipelineArchive: NSObject {
    let value: MetalPipelineArchive

    @objc(initWithURL:device:error:)
    public init(url: URL?, device: (any MTLDevice)?) throws {
        value = try MetalPipelineArchive(url: url, device: device)
        super.init()
    }

    @objc(initWithURL:error:)
    public convenience init(url: URL?) throws {
        try self.init(url: url, device: nil)
    }

    @objc public var device: any MTLDevice { value.device }
    @objc public var archive: any MTLBinaryArchive { value.archive }
    @objc public var label: String? {
        get { value.label }
        set { value.label = newValue }
    }

    @objc(addRenderPipelineWithDescriptor:error:)
    public func addRenderPipeline(descriptor: MTLRenderPipelineDescriptor) throws {
        try value.addRenderPipeline(descriptor: descriptor)
    }

    @objc(addComputePipelineWithDescriptor:error:)
    public func addComputePipeline(descriptor: MTLComputePipelineDescriptor) throws {
        try value.addComputePipeline(descriptor: descriptor)
    }

    @objc(addMeshRenderPipelineWithDescriptor:error:)
    public func addMeshRenderPipeline(descriptor: MTLMeshRenderPipelineDescriptor) throws {
        try value.addMeshRenderPipeline(descriptor: descriptor)
    }

    @objc(addLibraryWithDescriptor:error:)
    public func addLibrary(descriptor: MTLStitchedLibraryDescriptor) throws {
        try value.addLibrary(descriptor: descriptor)
    }

    @objc(serializeToURL:error:)
    public func serialize(to url: URL) throws {
        try value.serialize(to: url)
    }
}

@objc(TSWMetalRayTracingRay)
@MainActor
public final class TSWMetalRayTracingRay: NSObject {
    var value: MetalRayTracingRay

    public override init() {
        value = MetalRayTracingRay(origin: Vector3(), direction: Vector3(0, 0, -1))
        super.init()
    }

    init(value: MetalRayTracingRay) {
        self.value = value
        super.init()
    }

    @objc(initWithOrigin:direction:maxDistance:)
    public init(origin: TSWVector3, direction: TSWVector3, maxDistance: CGFloat) {
        value = MetalRayTracingRay(
            origin: origin.value,
            direction: direction.value,
            maxDistance: maxDistance,
        )
        super.init()
    }

    @objc(initWithOrigin:direction:)
    public convenience init(origin: TSWVector3, direction: TSWVector3) {
        self.init(origin: origin, direction: direction, maxDistance: 1.0e30)
    }

    @objc public var origin: TSWVector3 {
        get { TSWVector3(value: value.origin) }
        set { value.origin = newValue.value }
    }

    @objc public var direction: TSWVector3 {
        get { TSWVector3(value: value.direction) }
        set { value.direction = newValue.value }
    }

    @objc public var maxDistance: CGFloat {
        get { value.maxDistance }
        set { value.maxDistance = newValue }
    }
}

@objc(TSWMetalRayTracingHit)
@MainActor
public final class TSWMetalRayTracingHit: NSObject {
    let value: MetalRayTracingHit

    init(value: MetalRayTracingHit) {
        self.value = value
        super.init()
    }

    @objc(initWithDistance:barycentricCoordinates:primitiveIndex:instanceIndex:geometryIndex:)
    public init(
        distance: CGFloat,
        barycentricCoordinates: TSWVector2,
        primitiveIndex: Int,
        instanceIndex: Int,
        geometryIndex: Int,
    ) {
        value = MetalRayTracingHit(
            distance: distance,
            barycentricCoordinates: barycentricCoordinates.value,
            primitiveIndex: primitiveIndex,
            instanceIndex: instanceIndex,
            geometryIndex: geometryIndex,
        )
        super.init()
    }

    @objc public var distance: CGFloat { value.distance }
    @objc public var barycentricCoordinates: TSWVector2 {
        TSWVector2(value: value.barycentricCoordinates)
    }
    @objc public var primitiveIndex: Int { value.primitiveIndex }
    @objc public var instanceIndex: Int { value.instanceIndex }
    @objc public var geometryIndex: Int { value.geometryIndex }
}

@objc(TSWMetalRayTracingInstance)
@MainActor
public final class TSWMetalRayTracingInstance: NSObject {
    var value: MetalRayTracingInstance

    public override init() {
        value = MetalRayTracingInstance(geometryIndex: 0)
        super.init()
    }

    init(value: MetalRayTracingInstance) {
        self.value = value
        super.init()
    }

    @objc(initWithGeometryIndex:transform:mask:opaque:)
    public init(geometryIndex: Int, transform: TSWMatrix4, mask: UInt32, opaque: Bool) {
        value = MetalRayTracingInstance(
            geometryIndex: geometryIndex,
            transform: transform.value,
            mask: mask,
            opaque: opaque,
        )
        super.init()
    }

    @objc(initWithGeometryIndex:)
    public convenience init(geometryIndex: Int) {
        self.init(
            geometryIndex: geometryIndex,
            transform: TSWMatrix4(value: Matrix4()),
            mask: 0xFF,
            opaque: true,
        )
    }

    @objc public var geometryIndex: Int {
        get { value.geometryIndex }
        set { value.geometryIndex = newValue }
    }

    @objc public var transform: TSWMatrix4 {
        get { TSWMatrix4(value: value.transform) }
        set { value.transform = newValue.value }
    }

    @objc public var mask: UInt32 {
        get { value.mask }
        set { value.mask = newValue }
    }

    @objc public var opaque: Bool {
        get { value.opaque }
        set { value.opaque = newValue }
    }
}

@objc(TSWMetalRayTracingScene)
@MainActor
public final class TSWMetalRayTracingScene: NSObject {
    let value: MetalRayTracingScene

    @objc(initWithDevice:commandQueue:error:)
    public init(device: (any MTLDevice)?, commandQueue: (any MTLCommandQueue)?) throws {
        value = try MetalRayTracingScene(device: device, commandQueue: commandQueue)
        super.init()
    }

    @objc(initWithRenderer:error:)
    public convenience init(renderer: TSWRenderer) throws {
        try self.init(
            device: renderer.renderer.device,
            commandQueue: renderer.renderer.commandQueue,
        )
    }

    @objc public var device: any MTLDevice { value.device }
    @objc public var commandQueue: any MTLCommandQueue { value.commandQueue }
    @objc public var isBuilt: Bool { value.isBuilt }
    @objc public var instanceCount: Int { value.instanceCount }
    @objc public var geometryCount: Int { value.geometryCount }
    @objc public var triangleCount: Int { value.triangleCount }

    @objc(buildFromScene:error:)
    public func build(from scene: TSWScene) throws {
        try value.build(from: scene.scene)
    }

    @objc(buildWithGeometries:instances:error:)
    public func build(geometries: [TSWGeometry], instances: [TSWMetalRayTracingInstance]) throws {
        try value.build(
            geometries: geometries.map(\.geometry),
            instances: instances.map(\.value),
        )
    }

    @objc(meshAtInstance:)
    public func mesh(atInstance index: Int) -> TSWMesh? {
        value.mesh(atInstance: index).map(TSWMesh.init(mesh:))
    }

    @objc(geometryAtInstance:)
    public func geometry(atInstance index: Int) -> TSWBufferGeometry? {
        value.geometry(atInstance: index).map(TSWBufferGeometry.init(bufferGeometry:))
    }

    @objc(traceRays:completion:)
    public func trace(_ rays: [TSWMetalRayTracingRay], completion: @escaping (NSArray?, NSError?) -> Void) {
        let scene = value
        let wrapped = rays.map(\.value)
        Task { @MainActor in
            do {
                let results = try await scene.trace(wrapped)
                let array = NSMutableArray()
                for result in results {
                    if let hit = result {
                        array.add(TSWMetalRayTracingHit(value: hit))
                    } else {
                        array.add(NSNull())
                    }
                }
                completion(array, nil)
            } catch {
                completion(nil, error as NSError)
            }
        }
    }

    @objc(traceRay:completion:)
    public func trace(_ ray: TSWMetalRayTracingRay, completion: @escaping (TSWMetalRayTracingHit?, NSError?) -> Void) {
        let scene = value
        let wrapped = ray.value
        Task { @MainActor in
            do {
                let hit = try await scene.trace(wrapped)
                completion(hit.map(TSWMetalRayTracingHit.init(value:)), nil)
            } catch {
                completion(nil, error as NSError)
            }
        }
    }

    @objc public func dispose() {
        value.dispose()
    }
}

@objc(TSWMetalRenderTarget)
@MainActor
public final class TSWMetalRenderTarget: NSObject {
    let value: MetalRenderTarget

    @objc(initWithWidth:height:pixelFormat:depthFormat:generateMipmaps:sampleCount:error:)
    public init(
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat,
        depthFormat: MTLPixelFormat,
        generateMipmaps: Bool,
        sampleCount: Int,
    ) throws {
        value = try MetalRenderTarget(
            width: width,
            height: height,
            pixelFormat: pixelFormat,
            depthFormat: depthFormat,
            generateMipmaps: generateMipmaps,
            sampleCount: sampleCount,
        )
        super.init()
    }

    @objc(initWithWidth:height:error:)
    public convenience init(width: Int, height: Int) throws {
        try self.init(
            width: width,
            height: height,
            pixelFormat: .bgra8Unorm_srgb,
            depthFormat: .depth32Float,
            generateMipmaps: false,
            sampleCount: 1,
        )
    }

    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var pixelFormat: MTLPixelFormat { value.pixelFormat }
    @objc public var depthFormat: MTLPixelFormat { value.depthFormat }
    @objc public var generateMipmaps: Bool { value.generateMipmaps }
    @objc public var sampleCount: Int { value.sampleCount }
    @objc public var depthTextureView: TSWTexture? {
        value.depthTextureView.map { TSWTexture(texture: $0) }
    }
    @objc public var texture: TSWTexture { TSWTexture(texture: value.texture) }

    @objc public func dispose() {
        value.dispose()
    }

    @objc(readbackRGBA8AsyncUsingCommandQueue:completion:)
    public func readbackRGBA8Async(
        using commandQueue: any MTLCommandQueue,
        completion: @escaping ([UInt8]?, NSError?) -> Void,
    ) {
        let target = value
        Task { @MainActor in
            do {
                let pixels = try await target.readbackRGBA8Async(using: commandQueue)
                completion(pixels, nil)
            } catch {
                completion(nil, error as NSError)
            }
        }
    }
}

@objc(TSWMetalAppLifecycle)
@MainActor
public final class TSWMetalAppLifecycle: NSObject {
    let value: MetalAppLifecycle
    private var observerTask: Task<Void, Never>?

    @objc public static let stateActive: Int = 0
    @objc public static let stateInactive: Int = 1
    @objc public static let stateBackground: Int = 2
    @objc public static let stateTerminated: Int = 3

    @objc public static let eventStateChanged: Int = 0
    @objc public static let eventMemoryWarning: Int = 1
    @objc public static let eventDisplayConfigurationChanged: Int = 2
    @objc public static let eventReduceMotionChanged: Int = 3

    public override init() {
        value = MetalAppLifecycle()
        super.init()
    }

    @objc(initWithCenter:)
    public init(center: NotificationCenter) {
        value = MetalAppLifecycle(center: center)
        super.init()
    }

    @objc(initWithCenter:traitsProvider:)
    public init(center: NotificationCenter, traitsProvider: (() -> TSWMetalDisplayTraits)?) {
        let provider: (@MainActor () -> MetalDisplayTraits)?
        if let traitsProvider {
            provider = { traitsProvider().value }
        } else {
            provider = nil
        }
        value = MetalAppLifecycle(center: center, traitsProvider: provider)
        super.init()
    }

    @objc public var state: Int { Self.stateCode(value.state) }
    @objc public var isActive: Bool { value.isActive }
    @objc public var isReduceMotionEnabled: Bool { value.isReduceMotionEnabled }

    @objc(observeEventsWithHandler:)
    public func observeEvents(_ handler: @escaping (Int, Int) -> Void) {
        observerTask?.cancel()
        let lifecycle = value
        observerTask = Task { @MainActor in
            for await event in lifecycle.events {
                guard !Task.isCancelled else { break }
                switch event {
                case .stateChanged(let state):
                    handler(0, Self.stateCode(state))
                case .memoryWarning:
                    handler(1, 0)
                case .displayConfigurationChanged:
                    handler(2, 0)
                case .reduceMotionChanged(let enabled):
                    handler(3, enabled ? 1 : 0)
                }
            }
        }
    }

    @objc public func stop() {
        observerTask?.cancel()
        observerTask = nil
        value.stop()
    }

    private static func stateCode(_ state: MetalAppLifecycle.State) -> Int {
        switch state {
        case .active: return 0
        case .inactive: return 1
        case .background: return 2
        case .terminated: return 3
        }
    }
}

@objc(TSWCAMetalLayerCanvas)
@MainActor
public final class TSWCAMetalLayerCanvas: NSObject, TSWMetalCanvas {
    let value: CAMetalLayerCanvas

    @objc(initWithLayer:)
    public init(layer: CAMetalLayer) {
        value = CAMetalLayerCanvas(layer: layer)
        super.init()
    }

    public override init() {
        value = CAMetalLayerCanvas()
        super.init()
    }

    @objc(initWithPixelFormat:device:maximumDrawableCount:displaySyncEnabled:allowsNextDrawableTimeout:)
    public convenience init(
        pixelFormat: MTLPixelFormat,
        device: (any MTLDevice)?,
        maximumDrawableCount: Int,
        displaySyncEnabled: Bool,
        allowsNextDrawableTimeout: Bool,
    ) {
        self.init(
            value: CAMetalLayerCanvas(
                pixelFormat: pixelFormat,
                device: device,
                maximumDrawableCount: maximumDrawableCount,
                displaySyncEnabled: displaySyncEnabled,
                allowsNextDrawableTimeout: allowsNextDrawableTimeout,
            )
        )
    }

    init(value: CAMetalLayerCanvas) {
        self.value = value
        super.init()
    }

    @objc public var layer: CAMetalLayer { value.layer }
    @objc public var drawableSize: CGSize {
        get { value.drawableSize }
        set { value.drawableSize = newValue }
    }
    @objc public var pixelFormat: MTLPixelFormat { value.pixelFormat }
    @objc public var sampleCount: Int { value.sampleCount }

    @objc(makeRenderPassDescriptorWithClearColor:)
    public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor? {
        value.makeRenderPassDescriptor(clearColor: clearColor)
    }

    @objc(presentCommandBuffer:)
    public func present(commandBuffer: any MTLCommandBuffer) {
        value.present(commandBuffer: commandBuffer)
    }
}

@objc(TSWMTKViewCanvas)
@MainActor
public final class TSWMTKViewCanvas: NSObject, TSWMetalCanvas {
    let value: MTKViewCanvas

    @objc(initWithView:)
    public init(view: MTKView) {
        value = MTKViewCanvas(view: view)
        super.init()
    }

    init(value: MTKViewCanvas) {
        self.value = value
        super.init()
    }

    @objc public var view: MTKView { value.view }
    @objc public var drawableSize: CGSize {
        get { value.drawableSize }
        set { value.drawableSize = newValue }
    }
    @objc public var pixelFormat: MTLPixelFormat { value.pixelFormat }
    @objc public var sampleCount: Int { value.sampleCount }

    @objc(makeRenderPassDescriptorWithClearColor:)
    public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor? {
        value.makeRenderPassDescriptor(clearColor: clearColor)
    }

    @objc(presentCommandBuffer:)
    public func present(commandBuffer: any MTLCommandBuffer) {
        value.present(commandBuffer: commandBuffer)
    }
}

@objc(TSWOffscreenMetalCanvas)
@MainActor
public final class TSWOffscreenMetalCanvas: NSObject, TSWMetalCanvas {
    let value: OffscreenMetalCanvas

    @objc(initWithDevice:width:height:pixelFormat:storageMode:sampleCount:error:)
    public init(
        device: any MTLDevice,
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat,
        storageMode: MTLStorageMode,
        sampleCount: Int,
    ) throws {
        value = try OffscreenMetalCanvas(
            device: device,
            width: width,
            height: height,
            pixelFormat: pixelFormat,
            storageMode: storageMode,
            sampleCount: sampleCount,
        )
        super.init()
    }

    @objc(initWithDevice:width:height:error:)
    public convenience init(device: any MTLDevice, width: Int, height: Int) throws {
        try self.init(
            device: device,
            width: width,
            height: height,
            pixelFormat: .bgra8Unorm_srgb,
            storageMode: .private,
            sampleCount: 1,
        )
    }

    init(value: OffscreenMetalCanvas) {
        self.value = value
        super.init()
    }

    @objc public var device: any MTLDevice { value.device }
    @objc public var pixelFormat: MTLPixelFormat { value.pixelFormat }
    @objc public var storageMode: MTLStorageMode { value.storageMode }
    @objc public var sampleCount: Int { value.sampleCount }
    @objc public var texture: any MTLTexture { value.texture }
    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var drawableSize: CGSize {
        get { value.drawableSize }
        set { value.drawableSize = newValue }
    }

    @objc(makeRenderPassDescriptorWithClearColor:)
    public func makeRenderPassDescriptor(clearColor: MTLClearColor) -> MTLRenderPassDescriptor? {
        value.makeRenderPassDescriptor(clearColor: clearColor)
    }

    @objc(presentCommandBuffer:)
    public func present(commandBuffer: any MTLCommandBuffer) {
        value.present(commandBuffer: commandBuffer)
    }

    @objc(readbackRGBA8UsingCommandQueue:error:)
    public func readbackRGBA8(using commandQueue: any MTLCommandQueue) throws -> [UInt8] {
        try value.readbackRGBA8(using: commandQueue)
    }

    @objc(readbackRGBA8AsyncUsingCommandQueue:completion:)
    public func readbackRGBA8Async(
        using commandQueue: any MTLCommandQueue,
        completion: @escaping ([UInt8]?, NSError?) -> Void,
    ) {
        let canvas = value
        Task { @MainActor in
            do {
                let pixels = try await canvas.readbackRGBA8Async(using: commandQueue)
                completion(pixels, nil)
            } catch {
                completion(nil, error as NSError)
            }
        }
    }
}

@objc(TSWPlatformMetalView)
@MainActor
public final class TSWPlatformMetalView: NSObject {
    let value: PlatformMetalView
    private var storedEventHandler: ((TSWMetalViewEvent) -> Void)?
    private var storedTraitsHandler: ((TSWMetalDisplayTraits) -> Void)?

    @objc(initWithFrame:device:)
    public init(frame: CGRect, device: (any MTLDevice)?) {
        value = PlatformMetalView(frame: frame, device: device)
        super.init()
    }

    @objc(initWithFrame:)
    public convenience init(frame: CGRect) {
        self.init(frame: frame, device: nil)
    }

    @objc(initWithCoder:)
    public init(coder: NSCoder) {
        value = PlatformMetalView(coder: coder)
        super.init()
    }

    @objc public var metalKitView: MTKView { value }
    @objc public var view: AnyObject { value }

    @objc public var eventHandler: ((TSWMetalViewEvent) -> Void)? {
        get { storedEventHandler }
        set {
            storedEventHandler = newValue
            if let newValue {
                value.eventHandler = { event in
                    newValue(TSWMetalViewEvent(value: event))
                }
            } else {
                value.eventHandler = nil
            }
        }
    }

    @objc public var onDrawableSizeChange: ((CGSize) -> Void)? {
        get { value.onDrawableSizeChange }
        set { value.onDrawableSizeChange = newValue }
    }

    @objc public var onDisplayTraitsChange: ((TSWMetalDisplayTraits) -> Void)? {
        get { storedTraitsHandler }
        set {
            storedTraitsHandler = newValue
            if let newValue {
                value.onDisplayTraitsChange = { traits in
                    newValue(TSWMetalDisplayTraits(value: traits))
                }
            } else {
                value.onDisplayTraitsChange = nil
            }
        }
    }

    @objc public var displayTraits: TSWMetalDisplayTraits {
        TSWMetalDisplayTraits(value: value.displayTraits)
    }

    @discardableResult
    @objc public func refreshDisplayTraits() -> TSWMetalDisplayTraits {
        TSWMetalDisplayTraits(value: value.refreshDisplayTraits())
    }
}

@objc(TSWPMREMGeneratorFromSceneOptions)
@MainActor
public final class TSWPMREMGeneratorFromSceneOptions: NSObject {
    var value: PMREMGenerator.FromSceneOptions

    public override init() {
        value = PMREMGenerator.FromSceneOptions()
        super.init()
    }

    init(value: PMREMGenerator.FromSceneOptions) {
        self.value = value
        super.init()
    }

    @objc(initWithSize:position:)
    public init(size: Int, position: TSWVector3) {
        value = PMREMGenerator.FromSceneOptions(size: size, position: position.value)
        super.init()
    }

    @objc public var size: Int {
        get { value.size }
        set { value.size = newValue }
    }

    @objc public var position: TSWVector3 {
        get { TSWVector3(value: value.position) }
        set { value.position = newValue.value }
    }
}

@objc(TSWPMREMGenerator)
@MainActor
public final class TSWPMREMGenerator: NSObject {
    let value: PMREMGenerator

    @objc(initWithRenderer:)
    public init(renderer: TSWRenderer) {
        value = PMREMGenerator(renderer: renderer.renderer)
        super.init()
    }

    @objc(fromEquirectangular:renderTarget:error:)
    public func fromEquirectangular(
        _ equirectangular: TSWTexture,
        renderTarget: TSWMetalCubeRenderTarget?,
    ) throws -> TSWMetalCubeRenderTarget {
        let target = try value.fromEquirectangular(
            equirectangular.texture,
            renderTarget: renderTarget?.value,
        )
        return TSWMetalCubeRenderTarget(value: target)
    }

    @objc(fromEquirectangular:error:)
    public func fromEquirectangular(_ equirectangular: TSWTexture) throws -> TSWMetalCubeRenderTarget {
        TSWMetalCubeRenderTarget(value: try value.fromEquirectangular(equirectangular.texture))
    }

    @objc(fromCubemap:renderTarget:error:)
    public func fromCubemap(
        _ cubemap: TSWTexture,
        renderTarget: TSWMetalCubeRenderTarget?,
    ) throws -> TSWMetalCubeRenderTarget {
        let target = try value.fromCubemap(cubemap.texture, renderTarget: renderTarget?.value)
        return TSWMetalCubeRenderTarget(value: target)
    }

    @objc(fromCubemap:error:)
    public func fromCubemap(_ cubemap: TSWTexture) throws -> TSWMetalCubeRenderTarget {
        TSWMetalCubeRenderTarget(value: try value.fromCubemap(cubemap.texture))
    }

    @objc(fromScene:sigma:near:far:options:error:)
    public func fromScene(
        _ scene: TSWScene,
        sigma: CGFloat,
        near: CGFloat,
        far: CGFloat,
        options: TSWPMREMGeneratorFromSceneOptions,
    ) throws -> TSWMetalCubeRenderTarget {
        let target = try value.fromScene(
            scene.scene,
            sigma: sigma,
            near: near,
            far: far,
            options: options.value,
        )
        return TSWMetalCubeRenderTarget(value: target)
    }

    @objc(fromScene:error:)
    public func fromScene(_ scene: TSWScene) throws -> TSWMetalCubeRenderTarget {
        TSWMetalCubeRenderTarget(value: try value.fromScene(scene.scene))
    }

    @objc public func compileEquirectangularShader() {
        value.compileEquirectangularShader()
    }

    @objc public func compileCubemapShader() {
        value.compileCubemapShader()
    }

    @objc(lodToRoughnessWithLod:maxLod:)
    public static func lodToRoughness(lod: CGFloat, maxLod: CGFloat) -> CGFloat {
        CGFloat(PMREMGenerator.lodToRoughness(lod: lod, maxLod: maxLod))
    }

    @objc public func dispose() {
        value.dispose()
    }
}

@objc(TSWShaderChunk)
@MainActor
public final class TSWShaderChunk: NSObject {
    @objc public static var chunks: [String: String] { ShaderChunk.chunks }

    @objc(chunkNamed:)
    public static func chunk(named name: String) -> String? {
        ShaderChunk[name]
    }
}

@objc(TSWShaderLibEntry)
@MainActor
public final class TSWShaderLibEntry: NSObject {
    let value: ShaderLib.Entry

    init(value: ShaderLib.Entry) {
        self.value = value
        super.init()
    }

    @objc(initWithVertexShader:fragmentShader:vertexFunction:fragmentFunction:)
    public init(
        vertexShader: String,
        fragmentShader: String,
        vertexFunction: String,
        fragmentFunction: String,
    ) {
        value = ShaderLib.Entry(
            vertexShader: vertexShader,
            fragmentShader: fragmentShader,
            vertexFunction: vertexFunction,
            fragmentFunction: fragmentFunction,
        )
        super.init()
    }

    @objc public var vertexShader: String { value.vertexShader }
    @objc public var fragmentShader: String { value.fragmentShader }
    @objc public var vertexFunction: String { value.vertexFunction }
    @objc public var fragmentFunction: String { value.fragmentFunction }

    @objc(equals:)
    public func equals(_ other: TSWShaderLibEntry) -> Bool {
        value == other.value
    }
}

@objc(TSWShaderLib)
@MainActor
public final class TSWShaderLib: NSObject {
    @objc public static var basic: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.basic) }
    @objc public static var lambert: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.lambert) }
    @objc public static var phong: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.phong) }
    @objc public static var standard: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.standard) }
    @objc public static var physical: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.physical) }
    @objc public static var toon: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.toon) }
    @objc public static var matcap: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.matcap) }
    @objc public static var depth: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.depth) }
    @objc public static var distance: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.distance) }
    @objc public static var normal: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.normal) }
    @objc public static var shadow: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.shadow) }
    @objc public static var linedashed: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.linedashed) }
    @objc public static var points: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.points) }
    @objc public static var sprite: TSWShaderLibEntry { TSWShaderLibEntry(value: ShaderLib.sprite) }

    @objc public static var entryNames: [String] {
        Array(ShaderLib.entries.keys).sorted()
    }

    @objc(entryNamed:)
    public static func entry(named name: String) -> TSWShaderLibEntry? {
        ShaderLib.entries[name].map(TSWShaderLibEntry.init(value:))
    }
}

@objc(TSWShadowMapType)
@MainActor
public final class TSWShadowMapType: NSObject {
    let value: ShadowMapType
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = ShadowMapType(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .basic
            valid = false
        }
        super.init()
    }

    init(value: ShadowMapType) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWShadowMapType) -> Bool {
        value == other.value
    }

    @objc public static var basic: TSWShadowMapType { TSWShadowMapType(value: .basic) }
    @objc public static var pcf: TSWShadowMapType { TSWShadowMapType(value: .pcf) }
    @objc public static var pcfSoft: TSWShadowMapType { TSWShadowMapType(value: .pcfSoft) }
}

@objc(TSWShadowMapConfig)
@MainActor
public final class TSWShadowMapConfig: NSObject {
    var value: ShadowMapConfig

    public override init() {
        value = ShadowMapConfig()
        super.init()
    }

    @objc(initWithEnabled:type:autoUpdate:needsUpdate:)
    public init(enabled: Bool, type: TSWShadowMapType, autoUpdate: Bool, needsUpdate: Bool) {
        value = ShadowMapConfig(
            enabled: enabled,
            type: type.value,
            autoUpdate: autoUpdate,
            needsUpdate: needsUpdate,
        )
        super.init()
    }

    init(value: ShadowMapConfig) {
        self.value = value
        super.init()
    }

    @objc public var enabled: Bool {
        get { value.enabled }
        set { value.enabled = newValue }
    }

    @objc public var type: TSWShadowMapType {
        get { TSWShadowMapType(value: value.type) }
        set { value.type = newValue.value }
    }

    @objc public var autoUpdate: Bool {
        get { value.autoUpdate }
        set { value.autoUpdate = newValue }
    }

    @objc public var needsUpdate: Bool {
        get { value.needsUpdate }
        set { value.needsUpdate = newValue }
    }

    @objc(equals:)
    public func equals(_ other: TSWShadowMapConfig) -> Bool {
        value == other.value
    }
}

@objc(TSWToneMapping)
@MainActor
public final class TSWToneMapping: NSObject {
    let value: ToneMapping
    let valid: Bool

    @objc(initWithRawValue:)
    public init(rawValue: Int) {
        if let resolved = ToneMapping(rawValue: rawValue) {
            value = resolved
            valid = true
        } else {
            value = .noToneMapping
            valid = false
        }
        super.init()
    }

    init(value: ToneMapping) {
        self.value = value
        valid = true
        super.init()
    }

    @objc public var rawValue: Int { value.rawValue }
    @objc public var isValid: Bool { valid }

    @objc(equals:)
    public func equals(_ other: TSWToneMapping) -> Bool {
        value == other.value
    }

    @objc public static var noToneMapping: TSWToneMapping { TSWToneMapping(value: .noToneMapping) }
    @objc public static var linear: TSWToneMapping { TSWToneMapping(value: .linear) }
    @objc public static var reinhard: TSWToneMapping { TSWToneMapping(value: .reinhard) }
    @objc public static var cineon: TSWToneMapping { TSWToneMapping(value: .cineon) }
    @objc public static var acesFilmic: TSWToneMapping { TSWToneMapping(value: .acesFilmic) }
    @objc public static var custom: TSWToneMapping { TSWToneMapping(value: .custom) }
    @objc public static var agx: TSWToneMapping { TSWToneMapping(value: .agx) }
    @objc public static var neutral: TSWToneMapping { TSWToneMapping(value: .neutral) }
}

@objc(TSWClippingContext)
@MainActor
public final class TSWClippingContext: NSObject {
    let value: ClippingContext

    public override init() {
        value = ClippingContext()
        super.init()
    }

    @objc(initWithParentContext:)
    public init(parentContext: TSWClippingContext?) {
        value = ClippingContext(parentContext: parentContext?.value)
        super.init()
    }

    init(value: ClippingContext) {
        self.value = value
        super.init()
    }

    @objc public var id: Int { value.id }
    @objc public var version: Int {
        get { value.version }
        set { value.version = newValue }
    }
    @objc public var clipIntersection: NSNumber? {
        get { value.clipIntersection.map { NSNumber(value: $0) } }
        set { value.clipIntersection = newValue?.boolValue }
    }
    @objc public var cacheKey: String {
        get { value.cacheKey }
        set { value.cacheKey = newValue }
    }
    @objc public var shadowPass: Bool {
        get { value.shadowPass }
        set { value.shadowPass = newValue }
    }
    @objc public var viewMatrix: TSWMatrix4 {
        get { TSWMatrix4(value: value.viewMatrix) }
        set { value.viewMatrix.copy(newValue.value) }
    }
    @objc public var viewNormalMatrix: TSWMatrix3 {
        get { TSWMatrix3(value: value.viewNormalMatrix) }
        set { value.viewNormalMatrix = newValue.value }
    }
    @objc public var intersectionPlanes: [TSWVector4] {
        get { value.intersectionPlanes.map(TSWVector4.init(value:)) }
        set { value.intersectionPlanes = newValue.map(\.value) }
    }
    @objc public var unionPlanes: [TSWVector4] {
        get { value.unionPlanes.map(TSWVector4.init(value:)) }
        set { value.unionPlanes = newValue.map(\.value) }
    }
    @objc public var parentVersion: NSNumber? {
        get { value.parentVersion.map { NSNumber(value: $0) } }
        set { value.parentVersion = newValue?.intValue }
    }
    @objc public var unionClippingCount: Int { value.unionClippingCount }

    @objc(projectPlanes:destination:offset:)
    public func projectPlanes(
        _ source: [TSWPlane],
        destination: [TSWVector4],
        offset: Int,
    ) -> [TSWVector4] {
        var target = destination.map(\.value)
        value.projectPlanes(source.map(\.value), &target, offset)
        return target.map(TSWVector4.init(value:))
    }

    @objc(updateGlobalWithScene:camera:)
    public func updateGlobal(_ scene: TSWScene, camera: TSWObject3D) {
        guard let cameraObject = camera.object as? Camera else { return }
        value.updateGlobal(scene.scene, cameraObject)
    }

    @objc(updateWithParentContext:clippingGroup:)
    public func update(_ parentContext: TSWClippingContext, _ clippingGroup: TSWClippingGroup) {
        guard let group = clippingGroup.object as? ClippingGroup else { return }
        value.update(parentContext.value, group)
    }

    @objc(groupContextForClippingGroup:)
    public func getGroupContext(_ clippingGroup: TSWClippingGroup) -> TSWClippingContext {
        guard let group = clippingGroup.object as? ClippingGroup else {
            return TSWClippingContext(value: value)
        }
        return TSWClippingContext(value: value.getGroupContext(group))
    }
}

@objc(TSWRenderTargetOptions)
@MainActor
public final class TSWRenderTargetOptions: NSObject {
    var value: RenderTarget.Options

    public override init() {
        value = RenderTarget.Options()
        super.init()
    }

    init(value: RenderTarget.Options) {
        self.value = value
        super.init()
    }

    @objc public var generateMipmaps: Bool {
        get { value.generateMipmaps }
        set { value.generateMipmaps = newValue }
    }
    @objc public var mipmapsAutoUpdate: Bool {
        get { value.mipmapsAutoUpdate }
        set { value.mipmapsAutoUpdate = newValue }
    }
    @objc public var magFilter: Int {
        get { value.magFilter.rawValue }
        set { value.magFilter = TextureFilter(rawValue: newValue) ?? .linear }
    }
    @objc public var minFilter: Int {
        get { value.minFilter.rawValue }
        set { value.minFilter = TextureFilter(rawValue: newValue) ?? .linear }
    }
    @objc public var format: Int {
        get { value.format.rawValue }
        set { value.format = TextureFormat(rawValue: newValue) ?? .rgba }
    }
    @objc public var type: Int {
        get { value.type.rawValue }
        set { value.type = TextureDataType(rawValue: newValue) ?? .unsignedByte }
    }
    @objc public var internalFormat: String? {
        get { value.internalFormat }
        set { value.internalFormat = newValue }
    }
    @objc public var wrapS: Int {
        get { value.wrapS.rawValue }
        set { value.wrapS = TextureWrapping(rawValue: newValue) ?? .clampToEdge }
    }
    @objc public var wrapT: Int {
        get { value.wrapT.rawValue }
        set { value.wrapT = TextureWrapping(rawValue: newValue) ?? .clampToEdge }
    }
    @objc public var wrapR: Int {
        get { value.wrapR.rawValue }
        set { value.wrapR = TextureWrapping(rawValue: newValue) ?? .clampToEdge }
    }
    @objc public var anisotropy: Int {
        get { value.anisotropy }
        set { value.anisotropy = newValue }
    }
    @objc public var colorSpace: TSWColorSpace {
        get { TSWColorSpace(value: value.colorSpace) }
        set { value.colorSpace = newValue.value }
    }
    @objc public var mapping: Int {
        get { value.mapping.rawValue }
        set { value.mapping = TextureMapping(rawValue: newValue) ?? .uv }
    }
    @objc public var flipY: Bool {
        get { value.flipY }
        set { value.flipY = newValue }
    }
    @objc public var depthBuffer: Bool {
        get { value.depthBuffer }
        set { value.depthBuffer = newValue }
    }
    @objc public var stencilBuffer: Bool {
        get { value.stencilBuffer }
        set { value.stencilBuffer = newValue }
    }
    @objc public var resolveColorBuffer: Bool {
        get { value.resolveColorBuffer }
        set { value.resolveColorBuffer = newValue }
    }
    @objc public var resolveDepthBuffer: Bool {
        get { value.resolveDepthBuffer }
        set { value.resolveDepthBuffer = newValue }
    }
    @objc public var resolveStencilBuffer: Bool {
        get { value.resolveStencilBuffer }
        set { value.resolveStencilBuffer = newValue }
    }
    @objc public var storeMultisampledColorBuffer: Bool {
        get { value.storeMultisampledColorBuffer }
        set { value.storeMultisampledColorBuffer = newValue }
    }
    @objc public var storeMultisampledDepthBuffer: Bool {
        get { value.storeMultisampledDepthBuffer }
        set { value.storeMultisampledDepthBuffer = newValue }
    }
    @objc public var storeMultisampledStencilBuffer: Bool {
        get { value.storeMultisampledStencilBuffer }
        set { value.storeMultisampledStencilBuffer = newValue }
    }
    @objc public var samples: Int {
        get { value.samples }
        set { value.samples = newValue }
    }
    @objc public var count: Int {
        get { value.count }
        set { value.count = newValue }
    }
    @objc public var depth: Int {
        get { value.depth }
        set { value.depth = newValue }
    }
    @objc public var multiview: Bool {
        get { value.multiview }
        set { value.multiview = newValue }
    }
    @objc public var useArrayDepthTexture: Bool {
        get { value.useArrayDepthTexture }
        set { value.useArrayDepthTexture = newValue }
    }
}

@objc(TSWWebGLCubeRenderTarget)
@MainActor
public final class TSWWebGLCubeRenderTarget: NSObject {
    let value: WebGLCubeRenderTarget

    public override init() {
        value = WebGLCubeRenderTarget()
        super.init()
    }

    @objc(initWithSize:)
    public init(size: Int) {
        value = WebGLCubeRenderTarget(size)
        super.init()
    }

    @objc(initWithSize:options:)
    public init(size: Int, options: TSWRenderTargetOptions?) {
        value = WebGLCubeRenderTarget(size, options?.value ?? RenderTarget.Options())
        super.init()
    }

    init(value: WebGLCubeRenderTarget) {
        self.value = value
        super.init()
    }

    @objc public var width: Int {
        get { value.width }
        set { value.width = newValue }
    }
    @objc public var height: Int { value.height }
    @objc public var depth: Int {
        get { value.depth }
        set { value.depth = newValue }
    }
    @objc public var texture: TSWTexture { TSWTexture(texture: value.texture) }
    @objc public var options: TSWRenderTargetOptions { TSWRenderTargetOptions(value: value.options) }

    @objc(fromEquirectangularTextureWithRenderer:texture:error:)
    public func fromEquirectangularTexture(
        renderer: TSWRenderer,
        texture source: TSWTexture,
    ) throws -> TSWWebGLCubeRenderTarget {
        _ = try value.fromEquirectangularTexture(
            renderer: renderer.renderer,
            texture: source.texture,
        )
        return self
    }

    @objc(clearWithRenderer:color:depth:stencil:)
    public func clear(renderer: TSWRenderer, color: Bool, depth: Bool, stencil: Bool) {
        value.clear(renderer: renderer.renderer, color: color, depth: depth, stencil: stencil)
    }

    @objc(clearWithRenderer:)
    public func clear(renderer: TSWRenderer) {
        value.clear(renderer: renderer.renderer)
    }

    @objc public func dispose() {
        value.dispose()
    }
}

@objc(TSWWebGLUtils)
@MainActor
public final class TSWWebGLUtils: NSObject {
    private let value = WebGLUtils()

    public override init() {
        super.init()
    }

    @objc(convertWithType:colorSpace:)
    public func convert(_ type: TSWTextureDataType, _ colorSpace: TSWColorSpace) -> NSNumber? {
        guard let format = value.convert(type.value, colorSpace.value) else { return nil }
        return NSNumber(value: format.rawValue)
    }

    @objc(convertWithType:)
    public func convert(_ type: TSWTextureDataType) -> NSNumber? {
        guard let format = value.convert(type.value) else { return nil }
        return NSNumber(value: format.rawValue)
    }
}

#if canImport(SwiftUI)
    @objc(TSWMetalView)
    @MainActor
    public final class TSWMetalView: NSObject {
        let view: MetalView
        @objc public let scene: TSWScene?
        @objc public let camera: TSWObject3D?

        public override init() {
            view = MetalView()
            scene = nil
            camera = nil
            super.init()
        }

        @objc(initWithScene:camera:)
        public init(scene: TSWScene?, camera: TSWObject3D?) {
            self.scene = scene
            self.camera = camera
            view = MetalView(
                scene: scene?.scene,
                camera: camera?.object as? Camera,
            )
            super.init()
        }

        @objc(
            initWithScene:
            camera:
            antialias:
            lifecycle:
            onHostReady:
            onFrame:
            onDisplayTraitsChange:
            onMemoryWarning:
            onDisplayConfigurationChange:
            onReduceMotionChange:
            onError:
        )
        public init(
            scene: TSWScene?,
            camera: TSWObject3D?,
            antialias: Bool,
            lifecycle: TSWMetalAppLifecycle?,
            onHostReady: ((AnyObject) -> Void)?,
            onFrame: ((Double) -> Void)?,
            onDisplayTraitsChange: ((TSWMetalDisplayTraits) -> Void)?,
            onMemoryWarning: (() -> Void)?,
            onDisplayConfigurationChange: (() -> Void)?,
            onReduceMotionChange: ((Bool) -> Void)?,
            onError: ((NSError) -> Void)?,
        ) {
            self.scene = scene
            self.camera = camera
            view = MetalView(
                scene: scene?.scene,
                camera: camera?.object as? Camera,
                parameters: MetalRenderer.Parameters(antialias: antialias),
                lifecycle: lifecycle?.value,
                onHostReady: onHostReady.map { handler in { host in handler(host) } },
                onFrame: onFrame,
                onDisplayTraitsChange: onDisplayTraitsChange.map { handler in
                    { traits in handler(TSWMetalDisplayTraits(value: traits)) }
                },
                onMemoryWarning: onMemoryWarning,
                onDisplayConfigurationChange: onDisplayConfigurationChange,
                onReduceMotionChange: onReduceMotionChange,
                onError: onError.map { handler in { error in handler(error as NSError) } },
            )
            super.init()
        }
    }
#endif
