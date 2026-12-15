import CoreGraphics
import Foundation
import Synchronization
import ThreeMath

extension MathUtils.TypedArrayKind {
    var elementSize: Int {
        switch self {
        case .float64: 8
        case .float32, .uint32, .int32: 4
        case .uint16, .int16: 2
        case .uint8, .uint8Clamped, .int8: 1
        }
    }

    var constructorName: String {
        switch self {
        case .float32: "Float32Array"
        case .float64: "Float64Array"
        case .uint32: "Uint32Array"
        case .uint16: "Uint16Array"
        case .uint8: "Uint8Array"
        case .uint8Clamped: "Uint8ClampedArray"
        case .int32: "Int32Array"
        case .int16: "Int16Array"
        case .int8: "Int8Array"
        }
    }
}

private func integerValue(_ value: CGFloat) -> Double {
    guard value.isFinite else { return 0 }
    return Double(value).rounded(.towardZero)
}

private func unsignedWrapped(_ value: Double, bits: Int) -> UInt64 {
    let modulus = Double(UInt64(1) << UInt64(bits))
    var remainder = value.truncatingRemainder(dividingBy: modulus)
    if remainder < 0 { remainder += modulus }
    return UInt64(remainder)
}

private func clampedByte(_ value: CGFloat) -> UInt8 {
    let double = Double(value)
    if double.isNaN || double <= 0 { return 0 }
    if double >= 255 { return 255 }
    return UInt8(double.rounded(.toNearestOrEven))
}

private func storeUnsigned(_ value: UInt64, bits: Int, into bytes: inout [UInt8], at offset: Int) {
    for index in 0..<bits {
        bytes[offset + index] = UInt8(truncatingIfNeeded: value >> UInt64(index * 8))
    }
}

private func loadUnsigned(bits: Int, from bytes: [UInt8], at offset: Int) -> UInt64 {
    var value: UInt64 = 0
    for index in 0..<bits {
        value |= UInt64(bytes[offset + index]) << UInt64(index * 8)
    }
    return value
}

private func writeElementBytes(
    _ value: CGFloat,
    kind: MathUtils.TypedArrayKind,
    into bytes: inout [UInt8],
    at offset: Int,
) {
    switch kind {
    case .float32:
        storeUnsigned(UInt64(Float(value).bitPattern), bits: 4, into: &bytes, at: offset)
    case .float64:
        storeUnsigned(Double(value).bitPattern, bits: 8, into: &bytes, at: offset)
    case .uint8:
        bytes[offset] = UInt8(truncatingIfNeeded: unsignedWrapped(integerValue(value), bits: 8))
    case .uint8Clamped:
        bytes[offset] = clampedByte(value)
    case .int8:
        bytes[offset] = UInt8(truncatingIfNeeded: unsignedWrapped(integerValue(value), bits: 8))
    case .uint16:
        storeUnsigned(unsignedWrapped(integerValue(value), bits: 16), bits: 2, into: &bytes, at: offset)
    case .int16:
        storeUnsigned(unsignedWrapped(integerValue(value), bits: 16), bits: 2, into: &bytes, at: offset)
    case .uint32:
        storeUnsigned(unsignedWrapped(integerValue(value), bits: 32), bits: 4, into: &bytes, at: offset)
    case .int32:
        storeUnsigned(unsignedWrapped(integerValue(value), bits: 32), bits: 4, into: &bytes, at: offset)
    }
}

private func readElementBytes(
    kind: MathUtils.TypedArrayKind,
    from bytes: [UInt8],
    at offset: Int,
) -> CGFloat {
    switch kind {
    case .float32:
        let raw = UInt32(truncatingIfNeeded: loadUnsigned(bits: 4, from: bytes, at: offset))
        return CGFloat(Float(bitPattern: UInt32(raw)))
    case .float64:
        let raw = loadUnsigned(bits: 8, from: bytes, at: offset)
        return CGFloat(Double(bitPattern: raw))
    case .uint8, .uint8Clamped:
        return CGFloat(bytes[offset])
    case .int8:
        return CGFloat(Int8(bitPattern: bytes[offset]))
    case .uint16:
        return CGFloat(UInt16(truncatingIfNeeded: loadUnsigned(bits: 2, from: bytes, at: offset)))
    case .int16:
        return CGFloat(Int16(bitPattern: UInt16(truncatingIfNeeded: loadUnsigned(bits: 2, from: bytes, at: offset))))
    case .uint32:
        return CGFloat(UInt32(truncatingIfNeeded: loadUnsigned(bits: 4, from: bytes, at: offset)))
    case .int32:
        return CGFloat(Int32(bitPattern: UInt32(truncatingIfNeeded: loadUnsigned(bits: 4, from: bytes, at: offset))))
    }
}

private final class TypedArrayStorage: Sendable {
    private let storage: Mutex<[UInt8]>

    init(bytes: [UInt8]) {
        storage = Mutex(bytes)
    }

    func readElement(kind: MathUtils.TypedArrayKind, at offset: Int) -> CGFloat {
        storage.withLock { bytes in
            readElementBytes(kind: kind, from: bytes, at: offset)
        }
    }

    func writeElement(_ value: CGFloat, kind: MathUtils.TypedArrayKind, at offset: Int) {
        storage.withLock { bytes in
            writeElementBytes(value, kind: kind, into: &bytes, at: offset)
        }
    }

    func bytes(offset: Int, length: Int) -> [UInt8] {
        storage.withLock { bytes in
            Array(bytes[offset..<(offset + length)])
        }
    }
}

/// Shared byte storage backing one or more `TypedArray` views.
///
/// ```js
/// const buffer = new ArrayBuffer( 16 );
/// const view = new Float32Array( buffer, 0, 4 );
/// ```
///
/// ```swift
/// let buffer = TypedArrayBuffer([1, 2, 3, 4], kind: .float32)
/// let view = TypedArray(buffer: buffer, kind: .float32)
/// ```
public struct TypedArrayBuffer: Sendable, Equatable {
    private let storage: TypedArrayStorage

    /// The total length of the buffer in bytes.
    public let byteLength: Int

    /// An identity token shared by views of the same buffer.
    public var identifier: ObjectIdentifier {
        ObjectIdentifier(storage)
    }

    public init(_ values: [CGFloat], kind: MathUtils.TypedArrayKind = .float32) {
        var bytes = [UInt8](repeating: 0, count: values.count * kind.elementSize)
        for (index, value) in values.enumerated() {
            writeElementBytes(value, kind: kind, into: &bytes, at: index * kind.elementSize)
        }
        byteLength = bytes.count
        storage = TypedArrayStorage(bytes: bytes)
    }

    public init<S: Sequence>(integerValues: S, kind: MathUtils.TypedArrayKind) where S.Element: BinaryInteger {
        let elementSize = kind.elementSize
        var bytes: [UInt8] = []
        bytes.reserveCapacity(integerValues.underestimatedCount * elementSize)
        for value in integerValues {
            let raw = UInt64(truncatingIfNeeded: value)
            for index in 0..<elementSize {
                bytes.append(UInt8(truncatingIfNeeded: raw >> UInt64(index * 8)))
            }
        }
        byteLength = bytes.count
        storage = TypedArrayStorage(bytes: bytes)
    }

    public init(kind: MathUtils.TypedArrayKind, count: Int) {
        byteLength = count * kind.elementSize
        storage = TypedArrayStorage(bytes: [UInt8](repeating: 0, count: byteLength))
    }

    init(bytes: [UInt8]) {
        byteLength = bytes.count
        storage = TypedArrayStorage(bytes: bytes)
    }

    func readElement(kind: MathUtils.TypedArrayKind, at offset: Int) -> CGFloat {
        storage.readElement(kind: kind, at: offset)
    }

    func writeElement(_ value: CGFloat, kind: MathUtils.TypedArrayKind, at offset: Int) {
        storage.writeElement(value, kind: kind, at: offset)
    }

    func bytes(offset: Int = 0, length: Int? = nil) -> [UInt8] {
        let count = length ?? (byteLength - offset)
        return storage.bytes(offset: offset, length: count)
    }

    func copyRange(offset: Int, length: Int) -> TypedArrayBuffer {
        TypedArrayBuffer(bytes: bytes(offset: offset, length: length))
    }

    public static func == (lhs: TypedArrayBuffer, rhs: TypedArrayBuffer) -> Bool {
        lhs.storage === rhs.storage && lhs.byteLength == rhs.byteLength
    }
}

/// A typed numeric array used by buffer attributes and interleaved buffers.
///
/// ```js
/// const array = new Float32Array( [ 1, 2, 3, 4 ] );
/// ```
///
/// ```swift
/// let array = TypedArray([1, 2, 3, 4], kind: .float32)
/// ```
public struct TypedArray: Sendable, Equatable {
    /// The component kind of this typed array.
    public let kind: MathUtils.TypedArrayKind

    /// The shared byte buffer backing this view.
    public let buffer: TypedArrayBuffer

    /// The byte offset of this view into its buffer.
    public let byteOffset: Int

    /// The number of elements in this view.
    public let length: Int

    /// The number of bytes in this view.
    public var byteLength: Int {
        length * kind.elementSize
    }

    public init() {
        self.init([CGFloat](), kind: .float32)
    }

    public init(_ values: [CGFloat], kind: MathUtils.TypedArrayKind = .float32) {
        buffer = TypedArrayBuffer(values, kind: kind)
        self.kind = kind
        byteOffset = 0
        length = values.count
    }

    public init(kind: MathUtils.TypedArrayKind, length: Int) {
        buffer = TypedArrayBuffer(kind: kind, count: length)
        self.kind = kind
        byteOffset = 0
        self.length = length
    }

    public init(
        buffer: TypedArrayBuffer,
        kind: MathUtils.TypedArrayKind,
        byteOffset: Int = 0,
        length: Int? = nil,
    ) {
        let elementSize = kind.elementSize
        let resolvedLength = length ?? (buffer.byteLength - byteOffset) / elementSize
        self.kind = kind
        self.buffer = buffer
        self.byteOffset = byteOffset
        self.length = resolvedLength
    }

    public static func float32(_ values: [CGFloat]) -> TypedArray {
        TypedArray(values, kind: .float32)
    }

    public static func uint8(_ values: [UInt8]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .uint8)
        return TypedArray(buffer: buffer, kind: .uint8, byteOffset: 0, length: values.count)
    }

    public static func uint8Clamped(_ values: [UInt8]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .uint8Clamped)
        return TypedArray(buffer: buffer, kind: .uint8Clamped, byteOffset: 0, length: values.count)
    }

    public static func int8(_ values: [Int8]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .int8)
        return TypedArray(buffer: buffer, kind: .int8, byteOffset: 0, length: values.count)
    }

    public static func uint16(_ values: [UInt16]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .uint16)
        return TypedArray(buffer: buffer, kind: .uint16, byteOffset: 0, length: values.count)
    }

    public static func int16(_ values: [Int16]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .int16)
        return TypedArray(buffer: buffer, kind: .int16, byteOffset: 0, length: values.count)
    }

    public static func uint32(_ values: [UInt32]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .uint32)
        return TypedArray(buffer: buffer, kind: .uint32, byteOffset: 0, length: values.count)
    }

    public static func int32(_ values: [Int32]) -> TypedArray {
        let buffer = TypedArrayBuffer(integerValues: values, kind: .int32)
        return TypedArray(buffer: buffer, kind: .int32, byteOffset: 0, length: values.count)
    }

    public subscript(index: Int) -> CGFloat {
        get {
            precondition(index >= 0 && index < length, "TypedArray index out of range")
            return buffer.readElement(kind: kind, at: byteOffset + index * kind.elementSize)
        }
        nonmutating set {
            precondition(index >= 0 && index < length, "TypedArray index out of range")
            buffer.writeElement(newValue, kind: kind, at: byteOffset + index * kind.elementSize)
        }
    }

    /// Sets one element without going through subscript writeback.
    public func setElement(at index: Int, _ value: CGFloat) {
        self[index] = value
    }

    /// Places the given values at the given offset.
    public func set(_ values: [CGFloat], offset: Int = 0) {
        for (index, value) in values.enumerated() {
            self[offset + index] = value
        }
    }

    /// Copies values from another typed array, converting to this array's kind.
    public func set(_ values: TypedArray, offset: Int = 0) {
        for index in 0..<values.length {
            self[offset + index] = values[index]
        }
    }

    /// Returns all elements as an array of `CGFloat` values.
    public func toArray() -> [CGFloat] {
        (0..<length).map { self[$0] }
    }

    /// Returns all elements as an array of `CGFloat` values.
    public var elements: [CGFloat] {
        toArray()
    }

    /// Returns a deep copy of the bytes visible in this view.
    public func copy() -> TypedArray {
        let copiedBuffer = buffer.copyRange(offset: byteOffset, length: byteLength)
        return TypedArray(buffer: copiedBuffer, kind: kind, byteOffset: 0, length: length)
    }

    public static func == (lhs: TypedArray, rhs: TypedArray) -> Bool {
        guard lhs.kind == rhs.kind, lhs.length == rhs.length else { return false }
        return lhs.buffer.bytes(offset: lhs.byteOffset, length: lhs.byteLength)
            == rhs.buffer.bytes(offset: rhs.byteOffset, length: rhs.byteLength)
    }
}
