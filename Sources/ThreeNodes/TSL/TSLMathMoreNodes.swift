import Foundation

/// Returns a phase-shifted sinus curve that starts and ends at zero.
@MainActor
public func sinc(_ x: Node, _ k: Node) -> Node {
    let arg = abs(TSL.PI.mul(k.mul(x).sub(float(1)))).max(TSL.EPSILON)
    return sin(arg).div(arg)
}

/// Remaps the `[0, 1]` interval to `[0, 1]` with corners at zero and center at one.
@MainActor
public func parabola(_ x: Node, _ k: Node) -> Node {
    pow(float(4).mul(x.mul(float(1).sub(x))), k)
}

// MARK: - Oscillators

/// Returns a sine wave oscillation from a time value.
@MainActor
public func oscSine(_ t: Node) -> Node {
    t.add(0.75).mul(TSL.TWO_PI).sin().mul(0.5).add(0.5)
}

/// Returns a square wave oscillation from a time value.
@MainActor
public func oscSquare(_ t: Node) -> Node {
    t.fract().round()
}

/// Returns a triangle wave oscillation from a time value.
@MainActor
public func oscTriangle(_ t: Node) -> Node {
    t.add(0.5).fract().mul(2).sub(1).abs()
}

/// Returns a sawtooth wave oscillation from a time value.
@MainActor
public func oscSawtooth(_ t: Node) -> Node {
    t.fract()
}

// MARK: - Rotation

/// Applies a 2D or 3D rotation to a position node.
@MainActor
public final class RotateNode: Node {
    /// The position node to rotate.
    public let positionNode: Node
    /// The rotation angle or Euler rotation node.
    public let rotationNode: Node
    private var order: String

    /// Creates a rotate node.
    public init(_ positionNode: Node, _ rotationNode: Node, order: String = "XYZ") {
        self.positionNode = positionNode
        self.rotationNode = rotationNode
        self.order = order
        super.init()
    }

    /// Whether this object is a rotate node.
    public var isRotateNode: Bool { true }

    /// Sets the Euler rotation order.
    @discardableResult
    public func setOrder(_ value: String) -> Self {
        order = value
        return self
    }

    /// Returns the Euler rotation order.
    public func getOrder() -> String {
        order
    }

    override public func customCacheKey() -> Int {
        hashString(order)
    }

    override public func childNodes() -> [Node] {
        [positionNode, rotationNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        positionNode.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        let position = positionNode
        let rotation = rotationNode

        if type == "vec2" {
            let cosAngle = ThreeNodes.cos(rotation)
            let sinAngle = ThreeNodes.sin(rotation)
            let rotated = vec2(
                cosAngle.mul(position.x).sub(sinAngle.mul(position.y)),
                sinAngle.mul(position.x).add(cosAngle.mul(position.y)),
            )
            return builder.build(rotated, "vec2")
        }

        var value: Node = position
        for axis in axes().reversed() {
            switch axis {
            case "X":
                let cosAngle = ThreeNodes.cos(rotation.x)
                let sinAngle = ThreeNodes.sin(rotation.x)
                value = vec3(
                    value.x,
                    cosAngle.mul(value.y).sub(sinAngle.mul(value.z)),
                    sinAngle.mul(value.y).add(cosAngle.mul(value.z)),
                )
            case "Y":
                let cosAngle = ThreeNodes.cos(rotation.y)
                let sinAngle = ThreeNodes.sin(rotation.y)
                value = vec3(
                    cosAngle.mul(value.x).add(sinAngle.mul(value.z)),
                    value.y,
                    cosAngle.mul(value.z).sub(sinAngle.mul(value.x)),
                )
            default:
                let cosAngle = ThreeNodes.cos(rotation.z)
                let sinAngle = ThreeNodes.sin(rotation.z)
                value = vec3(
                    cosAngle.mul(value.x).sub(sinAngle.mul(value.y)),
                    sinAngle.mul(value.x).add(cosAngle.mul(value.y)),
                    value.z,
                )
            }
        }
        return builder.build(value, type)
    }

    private func axes() -> [String] {
        let letters = order.uppercased().filter { $0 == "X" || $0 == "Y" || $0 == "Z" }.map(String.init)
        return letters.count == 3 ? letters : ["X", "Y", "Z"]
    }
}

/// Applies a rotation to a 2D or 3D position.
@MainActor
public func rotate(_ position: Node, _ rotation: Node, _ order: String = "XYZ") -> RotateNode {
    RotateNode(position, rotation, order: order)
}

// MARK: - Bitcast

/// Reinterprets the bit representation of a value as another type.
@MainActor
public final class BitcastNode: Node {
    /// The value node to convert.
    public let valueNode: Node
    /// The target conversion type.
    public let conversionType: String
    /// The expected input type, when given.
    public let inputType: String?

    /// Creates a bitcast node.
    public init(_ valueNode: Node, _ conversionType: String, inputType: String? = nil) {
        self.valueNode = valueNode
        self.conversionType = conversionType
        self.inputType = inputType
        super.init()
    }

    /// Whether this object is a bitcast node.
    public var isBitcastNode: Bool { true }

    override public func childNodes() -> [Node] {
        [valueNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        if let inputType {
            _ = inputType
            let valueType = valueNode.getNodeType(builder)
            if builder.getTypeLength(valueType) == 1 { return conversionType }
            return builder.changeComponentType(valueType, conversionType)
        }
        return conversionType
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        let sourceType: String
        if let inputType {
            let valueType = valueNode.getNodeType(builder)
            sourceType =
                builder.getTypeLength(valueType) == 1
                ? inputType
                : builder.changeComponentType(valueType, inputType)
        } else {
            sourceType = valueNode.getNodeType(builder)
        }
        let snippet = builder.build(valueNode, sourceType)
        let target = builder.mslType(type) ?? type
        return "as_type<\(target)>(\(snippet))"
    }
}

/// Reinterprets the bits of a value in a new type.
@MainActor
public func bitcast(_ x: Node, _ type: String) -> BitcastNode {
    BitcastNode(x, type)
}

/// Reinterprets float bits as a signed integer.
@MainActor
public func floatBitsToInt(_ value: Node) -> BitcastNode {
    BitcastNode(value, "int", inputType: "float")
}

/// Reinterprets float bits as an unsigned integer.
@MainActor
public func floatBitsToUint(_ value: Node) -> BitcastNode {
    BitcastNode(value, "uint", inputType: "float")
}

/// Reinterprets signed integer bits as a float.
@MainActor
public func intBitsToFloat(_ value: Node) -> BitcastNode {
    BitcastNode(value, "float", inputType: "int")
}

/// Reinterprets unsigned integer bits as a float.
@MainActor
public func uintBitsToFloat(_ value: Node) -> BitcastNode {
    BitcastNode(value, "float", inputType: "uint")
}

// MARK: - Bit counts

/// Counts the bits of an integer value.
@MainActor
public final class BitcountNode: Node {
    /// The bit count method name.
    public static let countTrailingZeros = "countTrailingZeros"
    /// The leading-zero count method name.
    public static let countLeadingZeros = "countLeadingZeros"
    /// The set-bit count method name.
    public static let countOneBits = "countOneBits"

    /// The bit count method.
    public let method: String
    /// The input value node.
    public let aNode: Node

    /// Creates a bit count node.
    public init(_ method: String, _ aNode: Node) {
        self.method = method
        self.aNode = aNode
        super.init()
    }

    /// Whether this object is a bit count node.
    public var isBitcountNode: Bool { true }

    override public func childNodes() -> [Node] {
        [aNode]
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        aNode.getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let inputType = aNode.getNodeType(builder)
        let snippet = builder.build(aNode, inputType)
        let component = builder.getComponentType(inputType)
        var value = snippet
        if component == "int" {
            let uintType = builder.changeComponentType(inputType, "uint")
            let uintTarget = builder.mslType(uintType) ?? uintType
            value = "as_type<\(uintTarget)>(\(snippet))"
        }
        let functionName: String
        switch method {
        case BitcountNode.countOneBits: functionName = "popcount"
        case BitcountNode.countLeadingZeros: functionName = "clz"
        default: functionName = "ctz"
        }
        let result = "\(functionName)(\(value))"
        if component == "int" {
            let target = builder.mslType(inputType) ?? inputType
            return "as_type<\(target)>(\(result))"
        }
        return result
    }
}

/// Counts consecutive zero bits from the least significant bit.
@MainActor
public func countTrailingZeros(_ x: Node) -> BitcountNode {
    BitcountNode(BitcountNode.countTrailingZeros, x)
}

/// Counts consecutive zero bits from the most significant bit.
@MainActor
public func countLeadingZeros(_ x: Node) -> BitcountNode {
    BitcountNode(BitcountNode.countLeadingZeros, x)
}

/// Counts set bits in an integer value.
@MainActor
public func countOneBits(_ x: Node) -> BitcountNode {
    BitcountNode(BitcountNode.countOneBits, x)
}
