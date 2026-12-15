import CoreGraphics
import Foundation
import ThreeMacros
import ThreeMath

/// A buffer that packs multiple attributes into a single shared array.
///
/// ```js
/// const buffer = new THREE.InterleavedBuffer( new Float32Array( 12 ), 3 );
/// ```
///
/// ```swift
/// let buffer = InterleavedBuffer(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3)
/// ```
@MainActor
@ThreeFlag("isInterleavedBuffer")
public class InterleavedBuffer {
    /// A typed array storing the interleaved attribute data.
    public var array: TypedArray

    /// The number of typed-array elements per vertex.
    public var stride: Int

    /// The total number of elements in the array.
    public private(set) var count: Int

    /// The intended usage pattern of the data store.
    public var usage: Usage = StaticDrawUsage

    /// Ranges of data marked for partial GPU upload.
    public var updateRanges: [UpdateRange] = []

    /// Incremented whenever `needsUpdate` is set to `true`.
    public var version: Int = 0

    /// The UUID of the interleaved buffer.
    public let uuid: String

    /// A callback executed after the renderer transfers data to the GPU.
    public var onUploadCallback: (() -> Void)?

    public init(_ array: TypedArray = TypedArray(), _ stride: Int = 1) {
        self.array = array
        self.stride = stride
        count = stride > 0 ? array.length / stride : 0
        uuid = MathUtils.generateUUID()
    }

    /// Indicates the attribute data needs to be uploaded to the GPU.
    public var needsUpdate: Bool {
        get { false }
        set {
            if newValue { version += 1 }
        }
    }

    /// Sets the usage of this interleaved buffer.
    @discardableResult
    public func setUsage(_ value: Usage) -> Self {
        usage = value
        return self
    }

    /// Adds a range of components to be updated on the GPU.
    public func addUpdateRange(_ start: Int, _ count: Int) {
        updateRanges.append(UpdateRange(start: start, count: count))
    }

    /// Clears all update ranges.
    public func clearUpdateRanges() {
        updateRanges.removeAll()
    }

    /// Copies the values of the given interleaved buffer to this instance.
    @discardableResult
    public func copy(_ source: InterleavedBuffer) -> Self {
        array = source.array.copy()
        count = source.count
        stride = source.stride
        usage = source.usage
        return self
    }

    /// Copies one vector from the given interleaved buffer into this one.
    @discardableResult
    public func copyAt(_ index1: Int, _ interleavedBuffer: InterleavedBuffer, _ index2: Int) -> Self {
        let destination = index1 * stride
        let source = index2 * interleavedBuffer.stride
        for index in 0..<stride {
            array[destination + index] = interleavedBuffer.array[source + index]
        }
        return self
    }

    /// Sets array data in this interleaved buffer.
    @discardableResult
    public func set(_ value: TypedArray, offset: Int = 0) -> Self {
        array.set(value, offset: offset)
        return self
    }

    /// Sets array data in this interleaved buffer.
    @discardableResult
    public func set(_ value: [CGFloat], offset: Int = 0) -> Self {
        array.set(value, offset: offset)
        return self
    }

    /// A context for retaining shared buffer structures while cloning.
    ///
    /// ```js
    /// const clone = buffer.clone( {} );
    /// ```
    ///
    /// ```swift
    /// var context = InterleavedBuffer.CloneData()
    /// let clone = buffer.clone(&context)
    /// ```
    public struct CloneData: Sendable {
        /// Shared copied buffers keyed by their original view range.
        public var arrayBuffers: [String: TypedArrayBuffer] = [:]

        /// Cloned interleaved buffers keyed by UUID.
        public var interleavedBuffers: [String: InterleavedBuffer] = [:]

        public init() {}
    }

    private func arrayKey() -> String {
        let bufferID = array.buffer.identifier
        return "\(bufferID):\(array.byteOffset):\(array.byteLength)"
    }

    /// Returns a new interleaved buffer with copied values from this instance.
    public func clone() -> InterleavedBuffer {
        let copied = array.copy()
        let cloned = InterleavedBuffer(copied, stride)
        cloned.setUsage(usage)
        return cloned
    }

    /// Returns a new interleaved buffer while retaining shared buffer structures.
    public func clone(_ data: inout CloneData) -> InterleavedBuffer {
        let key = arrayKey()
        let sharedBuffer: TypedArrayBuffer
        if let existing = data.arrayBuffers[key] {
            sharedBuffer = existing
        } else {
            let created = array.buffer.copyRange(offset: array.byteOffset, length: array.byteLength)
            data.arrayBuffers[key] = created
            sharedBuffer = created
        }
        let view = TypedArray(buffer: sharedBuffer, kind: array.kind, byteOffset: 0, length: array.length)
        let cloned = InterleavedBuffer(view, stride)
        cloned.setUsage(usage)
        return cloned
    }

    /// Sets the callback executed after GPU upload.
    @discardableResult
    public func onUpload(_ callback: @escaping () -> Void) -> Self {
        onUploadCallback = callback
        return self
    }

    /// Serializes the interleaved buffer into a JSON-compatible dictionary.
    public func toJSON() -> [String: Any] {
        [
            "uuid": uuid,
            "buffer": arrayKey(),
            "type": array.kind.constructorName,
            "stride": stride,
            "usage": usage.rawValue,
        ]
    }
}
