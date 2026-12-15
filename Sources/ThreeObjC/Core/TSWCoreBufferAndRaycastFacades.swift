import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWIntersection)
@MainActor
public final class TSWIntersection: NSObject {
    var value: Raycaster.Intersection
    public override init() {
        value = Raycaster.Intersection()
        super.init()
    }
    init(value: Raycaster.Intersection) {
        self.value = value
        super.init()
    }
    @objc public var distance: CGFloat { value.distance }
    @objc public var distanceToRay: CGFloat { value.distanceToRay ?? 0 }
    @objc public var hasDistanceToRay: Bool { value.distanceToRay != nil }
    @objc public var point: TSWVector3 { TSWVector3(value: value.point) }
    @objc public var faceIndex: Int { value.faceIndex ?? 0 }
    @objc public var hasFaceIndex: Bool { value.faceIndex != nil }
    @objc public var object: TSWObject3D? { value.object.map(TSWObject3D.init(object:)) }
    @objc public var uv: TSWVector2? { value.uv.map(TSWVector2.init(value:)) }
    @objc public var normal: TSWVector3? { value.normal.map(TSWVector3.init(value:)) }
    @objc public var index: Int { value.index ?? 0 }
    @objc public var instanceId: Int { value.instanceId ?? 0 }
    @objc public var batchId: Int { value.batchId ?? 0 }
}

@objc(TSWRaycaster)
@MainActor
public final class TSWRaycaster: NSObject {
    var value = Raycaster()
    public override init() { super.init() }
    @objc public var ray: TSWRay { TSWRay(value: value.ray) }
    @objc public var near: CGFloat {
        get { value.near }
        set { value.near = newValue }
    }
    @objc public var far: CGFloat {
        get { value.far }
        set { value.far = newValue }
    }
    @objc public var layers: TSWLayers {
        let l = TSWLayers()
        l.value = value.layers
        return l
    }
    @objc(setOrigin:direction:) public func set(_ origin: TSWVector3, _ direction: TSWVector3) {
        value.set(origin.value, direction.value)
    }
    @objc(intersectObject:recursive:) public func intersectObject(
        _ object: TSWObject3D,
        recursive: Bool,
    ) -> [TSWIntersection] {
        value.intersectObject(object.object, recursive: recursive).map(TSWIntersection.init(value:))
    }
    @objc(intersectObjects:recursive:) public func intersectObjects(
        _ objects: [TSWObject3D],
        recursive: Bool,
    ) -> [TSWIntersection] {
        value.intersectObjects(objects.map(\.object), recursive: recursive).map(TSWIntersection.init(value:))
    }
}

@objc(TSWRenderTargetTexture)
@MainActor
public final class TSWRenderTargetTexture: NSObject {
    let value: RenderTargetTexture
    @objc(initWithWidth:height:depth:) public init(width: Int, height: Int, depth: Int) {
        value = RenderTargetTexture(width: width, height: height, depth: depth)
        super.init()
    }
    init(value: RenderTargetTexture) {
        self.value = value
        super.init()
    }
    @objc public var width: Int { value.image.width }
    @objc public var height: Int { value.image.height }
    @objc public var depth: Int { value.image.depth }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var isData3DTexture: Bool { value.isData3DTexture }
    @objc public var isArrayTexture: Bool {
        get { value.isArrayTexture }
        set { value.isArrayTexture = newValue }
    }
    @objc public func clone() -> TSWRenderTargetTexture { TSWRenderTargetTexture(value: value.clone()) }
}

@objc(TSWRenderTarget)
@MainActor
public final class TSWRenderTarget: NSObject {
    let value: RenderTarget
    public override init() {
        value = RenderTarget()
        super.init()
    }
    @objc(initWithWidth:height:depth:) public init(width: Int, height: Int, depth: Int) {
        let options = RenderTarget.Options(depth: depth)
        value = RenderTarget(width, height, options)
        super.init()
    }
    init(value: RenderTarget) {
        self.value = value
        super.init()
    }
    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var depth: Int { value.depth }
    @objc public var depthBuffer: Bool { value.depthBuffer }
    @objc public var stencilBuffer: Bool { value.stencilBuffer }
    @objc public var texture: TSWRenderTargetTexture { TSWRenderTargetTexture(value: value.texture) }
    @objc(setSizeWidth:height:) public func setSize(width: Int, height: Int) { value.setSize(width, height) }
    @objc public func dispose() { value.dispose() }
}

@objc(TSWInterleavedBuffer)
@MainActor
public class TSWInterleavedBuffer: NSObject {
    var value: InterleavedBuffer
    public override init() {
        value = InterleavedBuffer()
        super.init()
    }
    @objc(initWithValues:stride:) public init(values: [CGFloat], stride: Int) {
        value = InterleavedBuffer(TypedArray(values, kind: .float32), stride)
        super.init()
    }
    init(value: InterleavedBuffer) {
        self.value = value
        super.init()
    }
    @objc public var stride: Int {
        get { value.stride }
        set { value.stride = newValue }
    }
    @objc public var count: Int { value.count }
    @objc public var version: Int { value.version }
    @objc public var needsUpdate: Bool {
        get { value.needsUpdate }
        set { value.needsUpdate = newValue }
    }
    @objc(setUsage:) public func setUsage(_ usage: Int) { _ = value.setUsage(Usage(rawValue: usage) ?? .staticDraw) }
    @objc(addUpdateRangeStart:count:) public func addUpdateRange(start: Int, count: Int) {
        value.addUpdateRange(start, count)
    }
    @objc public func clearUpdateRanges() { value.clearUpdateRanges() }
    @MainActor public static func float32(_ values: [CGFloat]) -> TypedArray { TypedArray(values, kind: .float32) }
}

@objc(TSWInterleavedBufferAttribute)
@MainActor
public final class TSWInterleavedBufferAttribute: NSObject {
    let value: InterleavedBufferAttribute
    @objc(initWithBuffer:itemSize:offset:normalized:) public init(
        buffer: TSWInterleavedBuffer,
        itemSize: Int,
        offset: Int,
        normalized: Bool,
    ) {
        value = InterleavedBufferAttribute(buffer.value, itemSize, offset, normalized)
        super.init()
    }
    init(value: InterleavedBufferAttribute) {
        self.value = value
        super.init()
    }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var itemSize: Int {
        get { value.itemSize }
        set { value.itemSize = newValue }
    }
    @objc public var offset: Int {
        get { value.offset }
        set { value.offset = newValue }
    }
    @objc public var normalized: Bool {
        get { value.normalized }
        set { value.normalized = newValue }
    }
    @objc public var count: Int { value.count }
    @objc public var needsUpdate: Bool {
        get { value.needsUpdate }
        set { value.needsUpdate = newValue }
    }
    @objc(getXAtIndex:) public func getX(_ index: Int) -> CGFloat { value.getX(index) }
    @objc(getYAtIndex:) public func getY(_ index: Int) -> CGFloat { value.getY(index) }
    @objc(getZAtIndex:) public func getZ(_ index: Int) -> CGFloat { value.getZ(index) }
    @objc(applyMatrix4:) @discardableResult public func applyMatrix4(
        _ matrix: TSWMatrix4
    ) -> TSWInterleavedBufferAttribute {
        value.applyMatrix4(matrix.value)
        return self
    }
}

@objc(TSWInstancedInterleavedBuffer)
@MainActor
public final class TSWInstancedInterleavedBuffer: TSWInterleavedBuffer {
    @objc(initWithValues:stride:meshPerAttribute:) public init(values: [CGFloat], stride: Int, meshPerAttribute: Int) {
        super.init(value: InstancedInterleavedBuffer(TypedArray(values, kind: .float32), stride, meshPerAttribute))
    }
    private var instanced: InstancedInterleavedBuffer { value as! InstancedInterleavedBuffer }
    @objc public var meshPerAttribute: Int {
        get { instanced.meshPerAttribute }
        set { instanced.meshPerAttribute = newValue }
    }
}

@objc(TSWGLBufferAttribute)
@MainActor
public final class TSWGLBufferAttribute: NSObject {
    let value: GLBufferAttribute
    @objc(initWithBuffer:type:itemSize:elementSize:count:normalized:) public init(
        buffer: AnyObject?,
        type: Int,
        itemSize: Int,
        elementSize: Int,
        count: Int,
        normalized: Bool,
    ) {
        value = GLBufferAttribute(buffer, type, itemSize, elementSize, count, normalized)
        super.init()
    }
    public override init() {
        value = GLBufferAttribute()
        super.init()
    }
    @objc public var name: String {
        get { value.name }
        set { value.name = newValue }
    }
    @objc public var type: Int {
        get { value.type }
        set { value.type = newValue }
    }
    @objc public var itemSize: Int {
        get { value.itemSize }
        set { value.itemSize = newValue }
    }
    @objc public var elementSize: Int {
        get { value.elementSize }
        set { value.elementSize = newValue }
    }
    @objc public var count: Int {
        get { value.count }
        set { value.count = newValue }
    }
    @objc public var normalized: Bool {
        get { value.normalized }
        set { value.normalized = newValue }
    }
    @objc public var needsUpdate: Bool {
        get { value.needsUpdate }
        set { value.needsUpdate = newValue }
    }
}

@objc(TSWInstancedBufferAttribute)
@MainActor
public final class TSWInstancedBufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:meshPerAttribute:) public init(
        values: [CGFloat],
        itemSize: Int,
        normalized: Bool,
        meshPerAttribute: Int,
    ) {
        super.init(
            attribute: InstancedBufferAttribute(
                TypedArray(values, kind: .float32),
                itemSize,
                normalized,
                meshPerAttribute,
            )
        )
    }
    private var instanced: InstancedBufferAttribute { attribute as! InstancedBufferAttribute }
    @objc public var meshPerAttribute: Int {
        get { instanced.meshPerAttribute }
        set { instanced.meshPerAttribute = newValue }
    }
}

@objc(TSWFloat16BufferAttribute)
@MainActor
public final class TSWFloat16BufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:) public init(rawValues: [UInt16], itemSize: Int, normalized: Bool) {
        super.init(attribute: Float16BufferAttribute(rawValues, itemSize, normalized))
    }
}

@objc(TSWInt8BufferAttribute)
@MainActor
public final class TSWInt8BufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:) public init(rawValues: [Int8], itemSize: Int, normalized: Bool) {
        super.init(attribute: Int8BufferAttribute(rawValues, itemSize, normalized))
    }
}

@objc(TSWUint8BufferAttribute)
@MainActor
public final class TSWUint8BufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:) public init(rawValues: [UInt8], itemSize: Int, normalized: Bool) {
        super.init(attribute: Uint8BufferAttribute(rawValues, itemSize, normalized))
    }
}

@objc(TSWUint8ClampedBufferAttribute)
@MainActor
public final class TSWUint8ClampedBufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:) public init(rawValues: [CGFloat], itemSize: Int, normalized: Bool) {
        super.init(attribute: Uint8ClampedBufferAttribute(rawValues, itemSize, normalized))
    }
}

@objc(TSWInt16BufferAttribute)
@MainActor
public final class TSWInt16BufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:) public init(rawValues: [Int16], itemSize: Int, normalized: Bool) {
        super.init(attribute: Int16BufferAttribute(rawValues, itemSize, normalized))
    }
}

@objc(TSWUint16BufferAttribute)
@MainActor
public final class TSWUint16BufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:) public init(rawValues: [UInt16], itemSize: Int, normalized: Bool) {
        super.init(attribute: Uint16BufferAttribute(rawValues, itemSize, normalized))
    }
}

@objc(TSWInt32BufferAttribute)
@MainActor
public final class TSWInt32BufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:) public init(rawValues: [Int32], itemSize: Int, normalized: Bool) {
        super.init(attribute: Int32BufferAttribute(rawValues, itemSize, normalized))
    }
}

@objc(TSWUint32BufferAttribute)
@MainActor
public final class TSWUint32BufferAttribute: TSWBufferAttribute {
    @objc(initWithValues:itemSize:normalized:) public init(rawValues: [UInt32], itemSize: Int, normalized: Bool) {
        super.init(attribute: Uint32BufferAttribute(rawValues, itemSize, normalized))
    }
}
