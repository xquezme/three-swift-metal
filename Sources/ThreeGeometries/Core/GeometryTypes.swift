import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// A contiguous range of vertices or indices assigned to one material.
///
/// ```js
/// geometry.addGroup( 0, 6, 0 );
/// geometry.addGroup( 6, 6, 1 );
/// ```
///
/// ```swift
/// geometry.addGroup(0, 6, 0)
/// geometry.addGroup(6, 6, 1)
/// ```
@ThreeMemberwiseInit
public struct GeometryGroup: Sendable, Equatable, Hashable {
    /// The first element in this draw call.
    public var start: Int

    /// The number of vertices or indices in this draw call.
    public var count: Int

    /// The material array index used for this group.
    @ThreeInit(default: 0)
    public var materialIndex: Int
}

/// The draw mode for triangles.
public let TrianglesDrawMode: Int = 0

/// The draw mode for a triangle strip.
public let TriangleStripDrawMode: Int = 1

/// The draw mode for a triangle fan.
public let TriangleFanDrawMode: Int = 2

/// The active range of a geometry to render.
///
/// ```js
/// geometry.setDrawRange( 0, 12 );
/// ```
///
/// ```swift
/// geometry.setDrawRange(0, 12)
/// ```
///
/// ```js
/// geometry.setDrawRange( 0, 3 );
/// ```
///
/// ```swift
/// geometry.setDrawRange(0, 3)
/// ```
@ThreeMemberwiseInit
public struct DrawRange: Sendable, Equatable, Hashable {
    /// The first vertex or index to render.
    @ThreeInit(default: 0)
    public var start: Int

    /// The number of vertices or indices to render. The default is infinity.
    @ThreeInit(default: CGFloat.infinity)
    public var count: CGFloat
}

/// A buffer attribute stored in a geometry attribute dictionary.
///
/// Both `BufferAttribute` and `InterleavedBufferAttribute` conform to this protocol.
@MainActor
public protocol GeometryAttribute: AnyObject {
    /// The name of the attribute.
    var name: String { get set }

    /// The number of values associated with each vertex.
    var itemSize: Int { get }

    /// The number of items stored in the attribute.
    var count: Int { get }

    /// Whether integer data is normalized.
    var normalized: Bool { get }

    /// The typed array backing the attribute.
    var array: TypedArray { get }

    /// Indicates the attribute data needs to be uploaded to the GPU.
    var needsUpdate: Bool { get set }

    /// Returns the x component of the vector at the given index.
    func getX(_ index: Int) -> CGFloat

    /// Returns the y component of the vector at the given index.
    func getY(_ index: Int) -> CGFloat

    /// Returns the z component of the vector at the given index.
    func getZ(_ index: Int) -> CGFloat

    /// Returns the w component of the vector at the given index.
    func getW(_ index: Int) -> CGFloat

    /// Returns a standalone buffer attribute with copied values.
    func clone() -> BufferAttribute

    /// Serializes the attribute into a JSON-compatible dictionary.
    func toJSON() -> [String: Any]
}

extension BufferAttribute: GeometryAttribute {}
extension InterleavedBufferAttribute: GeometryAttribute {}

@MainActor
func readableAttribute(_ attribute: any GeometryAttribute) -> (any BufferAttributeReadable)? {
    if let attribute = attribute as? BufferAttribute {
        return attribute
    }
    if let attribute = attribute as? InterleavedBufferAttribute {
        return attribute
    }
    return nil
}

func setVectorComponent(_ vector: inout Vector3, axis: Int, value: CGFloat) {
    switch axis {
    case 0:
        vector.x = value
    case 1:
        vector.y = value
    case 2:
        vector.z = value
    default:
        break
    }
}

func vectorComponent(_ vector: Vector3, axis: Int) -> CGFloat {
    switch axis {
    case 0:
        return vector.x
    case 1:
        return vector.y
    case 2:
        return vector.z
    default:
        return 0
    }
}

func jsRound(_ value: CGFloat) -> CGFloat {
    (value + 0.5).rounded(.down)
}

func indexNeedsUint32(_ values: [Int]) -> Bool {
    for value in values.reversed() where value >= 65535 {
        return true
    }
    return false
}

func typedArrayConstructorName(_ kind: MathUtils.TypedArrayKind) -> String {
    switch kind {
    case .float32:
        return "Float32Array"
    case .float64:
        return "Float64Array"
    case .uint32:
        return "Uint32Array"
    case .uint16:
        return "Uint16Array"
    case .uint8:
        return "Uint8Array"
    case .uint8Clamped:
        return "Uint8ClampedArray"
    case .int32:
        return "Int32Array"
    case .int16:
        return "Int16Array"
    case .int8:
        return "Int8Array"
    }
}
