import CoreGraphics
import Foundation

// MARK: - Integer vector construction

/// Builds an integer vector from component nodes.
@MainActor
final class IntegerVectorNode: Node {
    /// The vector type name, such as `uvec4` or `ivec4`.
    let vectorType: String
    /// The component nodes.
    let components: [Node]

    init(_ vectorType: String, _ components: [Node]) {
        self.vectorType = vectorType
        self.components = components
        super.init(vectorType)
    }

    override func childNodes() -> [Node] {
        components
    }

    override func getNodeType(_ builder: NodeBuilder) -> String {
        vectorType
    }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let componentType = builder.getComponentType(vectorType)
        let msl = builder.mslType(vectorType) ?? vectorType
        let args = components.map { builder.build($0, componentType) }
        return "\(msl)(\(args.joined(separator: ", ")))"
    }
}

// MARK: - Packed 4x8 integer operations

@MainActor
private func packedByte(_ node: Node, _ shift: Int) -> Node {
    var value = node.toUint()
    if shift > 0 {
        value = value.shiftRight(uint(shift))
    }
    return value.bitAnd(uint(0xff))
}

@MainActor
private func packUnsignedBytes(_ value: Node) -> Node {
    let x = value.x.toUint().bitAnd(uint(0xff))
    let y = value.y.toUint().bitAnd(uint(0xff)).shiftLeft(uint(8))
    let z = value.z.toUint().bitAnd(uint(0xff)).shiftLeft(uint(16))
    let w = value.w.toUint().bitAnd(uint(0xff)).shiftLeft(uint(24))
    return x.bitOr(y).bitOr(z).bitOr(w)
}

@MainActor
private func signExtendedByte(_ value: Node, _ shift: Int) -> Node {
    let shifted = value.toUint().shiftLeft(uint(24 - shift))
    let signed = BitcastNode(shifted, "int")
    return signed.shiftRight(uint(24))
}

/// Computes the dot product of four unsigned 8-bit components packed into each input.
@MainActor
public func dot4U8Packed(_ a: Node, _ b: Node) -> Node {
    let ua = unpack4xU8(a)
    let ub = unpack4xU8(b)
    return ua.x.mul(ub.x)
        .add(ua.y.mul(ub.y))
        .add(ua.z.mul(ub.z))
        .add(ua.w.mul(ub.w))
}

/// Computes the dot product of four signed 8-bit components packed into each input.
@MainActor
public func dot4I8Packed(_ a: Node, _ b: Node) -> Node {
    let ia = unpack4xI8(a)
    let ib = unpack4xI8(b)
    return ia.x.mul(ib.x)
        .add(ia.y.mul(ib.y))
        .add(ia.z.mul(ib.z))
        .add(ia.w.mul(ib.w))
}

/// Packs the least significant 8 bits of four signed integers into a `uint`.
@MainActor
public func pack4xI8(_ value: Node) -> Node {
    packUnsignedBytes(value)
}

/// Clamps four signed integers to the signed 8-bit range and packs them into a `uint`.
@MainActor
public func pack4xI8Clamp(_ value: Node) -> Node {
    let clamped = IntegerVectorNode(
        "ivec4",
        [
            min(max(value.x, int(-128)), int(127)),
            min(max(value.y, int(-128)), int(127)),
            min(max(value.z, int(-128)), int(127)),
            min(max(value.w, int(-128)), int(127)),
        ],
    )
    return pack4xI8(clamped)
}

/// Packs the least significant 8 bits of four unsigned integers into a `uint`.
@MainActor
public func pack4xU8(_ value: Node) -> Node {
    packUnsignedBytes(value)
}

/// Clamps four unsigned integers to the unsigned 8-bit range and packs them into a `uint`.
@MainActor
public func pack4xU8Clamp(_ value: Node) -> Node {
    let clamped = IntegerVectorNode(
        "uvec4",
        [
            min(max(value.x, uint(0)), uint(255)),
            min(max(value.y, uint(0)), uint(255)),
            min(max(value.z, uint(0)), uint(255)),
            min(max(value.w, uint(0)), uint(255)),
        ],
    )
    return pack4xU8(clamped)
}

/// Unpacks a `uint` into four sign-extended signed 8-bit components.
@MainActor
public func unpack4xI8(_ value: Node) -> Node {
    IntegerVectorNode(
        "ivec4",
        [
            signExtendedByte(value, 0),
            signExtendedByte(value, 8),
            signExtendedByte(value, 16),
            signExtendedByte(value, 24),
        ],
    )
}

/// Unpacks a `uint` into four zero-extended unsigned 8-bit components.
@MainActor
public func unpack4xU8(_ value: Node) -> Node {
    IntegerVectorNode(
        "uvec4",
        [
            packedByte(value, 0),
            packedByte(value, 8),
            packedByte(value, 16),
            packedByte(value, 24),
        ],
    )
}

// MARK: - CGFloat packing

/// Packs floating-point components of a vector into an unsigned 32-bit integer.
@MainActor
public final class PackFloatNode: Node {
    /// The numeric encoding, such as `snorm`, `unorm`, or `float16`.
    public let encoding: String
    /// The vector node to pack.
    public let vectorNode: Node
    /// The component layout, either `2x16` or `4x8`.
    public let layout: String

    /// Creates a pack float node.
    public init(_ encoding: String, _ vectorNode: Node, layout: String = "2x16") {
        self.encoding = encoding
        self.vectorNode = vectorNode
        self.layout = layout
        super.init("uint")
    }

    /// Whether this object is a pack float node.
    public var isPackFloatNode: Bool { true }

    override public func childNodes() -> [Node] {
        [vectorNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        "uint"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let inputType = layout == "4x8" ? "vec4" : "vec2"
        let snippet = builder.build(vectorNode, inputType)
        if encoding == "float16" {
            return "as_type<uint>(half2(\(snippet)))"
        }
        return "pack_float_to_\(encoding)\(layout)(\(snippet))"
    }
}

/// Unpacks floating-point components of a vector from an unsigned 32-bit integer.
@MainActor
public final class UnpackFloatNode: Node {
    /// The numeric encoding, such as `snorm`, `unorm`, or `float16`.
    public let encoding: String
    /// The unsigned integer node to unpack.
    public let uintNode: Node
    /// The component layout, either `2x16` or `4x8`.
    public let layout: String

    /// Creates an unpack float node.
    public init(_ encoding: String, _ uintNode: Node, layout: String = "2x16") {
        self.encoding = encoding
        self.uintNode = uintNode
        self.layout = layout
        super.init()
    }

    /// Whether this object is an unpack float node.
    public var isUnpackFloatNode: Bool { true }

    override public func childNodes() -> [Node] {
        [uintNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        layout == "4x8" ? "vec4" : "vec2"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let snippet = builder.build(uintNode, "uint")
        if encoding == "float16" {
            return "float2(as_type<half2>(\(snippet)))"
        }
        return "unpack_\(encoding)\(layout)_to_float(\(snippet))"
    }
}

/// Packs a normalized signed 2-component vector into 16-bit components.
@MainActor
public func packSnorm2x16(_ value: Node) -> PackFloatNode {
    PackFloatNode("snorm", value)
}

/// Unpacks normalized signed 16-bit components into a 2-component vector.
@MainActor
public func unpackSnorm2x16(_ value: Node) -> UnpackFloatNode {
    UnpackFloatNode("snorm", value)
}

/// Packs a normalized unsigned 2-component vector into 16-bit components.
@MainActor
public func packUnorm2x16(_ value: Node) -> PackFloatNode {
    PackFloatNode("unorm", value)
}

/// Unpacks normalized unsigned 16-bit components into a 2-component vector.
@MainActor
public func unpackUnorm2x16(_ value: Node) -> UnpackFloatNode {
    UnpackFloatNode("unorm", value)
}

/// Packs a 2-component vector into half-precision components.
@MainActor
public func packHalf2x16(_ value: Node) -> PackFloatNode {
    PackFloatNode("float16", value)
}

/// Unpacks half-precision components into a 2-component vector.
@MainActor
public func unpackHalf2x16(_ value: Node) -> UnpackFloatNode {
    UnpackFloatNode("float16", value)
}

/// Packs a normalized signed 4-component vector into 8-bit components.
@MainActor
public func packSnorm4x8(_ value: Node) -> PackFloatNode {
    PackFloatNode("snorm", value, layout: "4x8")
}

/// Unpacks normalized signed 8-bit components into a 4-component vector.
@MainActor
public func unpackSnorm4x8(_ value: Node) -> UnpackFloatNode {
    UnpackFloatNode("snorm", value, layout: "4x8")
}

/// Packs a normalized unsigned 4-component vector into 8-bit components.
@MainActor
public func packUnorm4x8(_ value: Node) -> PackFloatNode {
    PackFloatNode("unorm", value, layout: "4x8")
}

/// Unpacks normalized unsigned 8-bit components into a 4-component vector.
@MainActor
public func unpackUnorm4x8(_ value: Node) -> UnpackFloatNode {
    UnpackFloatNode("unorm", value, layout: "4x8")
}

// MARK: - Normal packing and hash

/// Packs a normal vector into a color value.
@MainActor
public func packNormalToRGB(_ node: Node) -> Node {
    node.mul(0.5).add(0.5)
}

/// Unpacks a color value into a normal vector.
@MainActor
public func unpackRGBToNormal(_ node: Node) -> Node {
    node.mul(2.0).sub(1.0)
}

/// Unpacks a tangent-space normal from its X and Y components.
@MainActor
public func unpackNormal(_ xy: Node) -> Node {
    let z = sqrt(saturate(float(1).sub(dot(xy, xy))))
    return vec3(xy.x, xy.y, z)
}

/// Converts a float value to an unsigned integer by truncation.
@MainActor
private final class FloatToUintNode: Node {
    private let node: Node

    init(_ node: Node) {
        self.node = node
        super.init("uint")
    }

    override func childNodes() -> [Node] {
        [node]
    }

    override func getNodeType(_ builder: NodeBuilder) -> String {
        "uint"
    }

    override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        "uint(\(builder.build(node, "float")))"
    }
}

/// Generates a hash value in the range `[0, 1]` from a seed.
@MainActor
public func hash(_ seed: Node) -> Node {
    let state = FloatToUintNode(seed).mul(uint(747_796_405)).add(uint(2_891_336_453))
    let word = state.shiftRight(state.shiftRight(uint(28)).add(uint(4)))
        .bitXor(state)
        .mul(uint(277_803_737))
    let result = word.shiftRight(uint(22)).bitXor(word)
    return result.toFloat().mul(1.0 / 4294967296.0)
}
