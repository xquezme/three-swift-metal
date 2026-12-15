import CoreGraphics
import Foundation

// MARK: - Arrays

/// Represents a shader array of node values.
@MainActor
public final class ArrayNode: Node {
    /// The number of elements in the array.
    public let count: Int
    /// The element values, when supplied.
    public let values: [Node]?

    /// Creates an array node.
    public init(_ nodeType: String?, _ count: Int, _ values: [Node]? = nil) {
        self.count = count
        self.values = values
        super.init(nodeType)
    }

    /// Creates an array node from a list of values.
    public convenience init(_ values: [Node]) {
        self.init(nil, values.count, values)
    }

    /// Whether this object is an array node.
    public var isArrayNode: Bool { true }

    override public func childNodes() -> [Node] {
        values ?? []
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        if let nodeType { return nodeType }
        return values?.first?.getNodeType(builder) ?? "float"
    }

    override public func getElementType(_ builder: NodeBuilder) -> String {
        getNodeType(builder)
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        let msl = builder.mslType(type) ?? type
        let name = "nodeArray\(id)"
        var elements: [String] = []
        for index in 0..<count {
            if let values, index < values.count {
                elements.append(builder.build(values[index], type))
            } else {
                elements.append(builder.generateConst(type))
            }
        }
        builder.addLine("\(msl) \(name)[\(count)] = { \(elements.joined(separator: ", ")) };")
        return name
    }
}

/// Accesses one element of an array-like node.
@MainActor
open class ArrayElementNode: Node {
    /// The array-like node.
    public let node: Node
    /// The element index node.
    public let indexNode: Node

    /// Creates an array element node.
    public init(_ node: Node, _ indexNode: Node) {
        self.node = node
        self.indexNode = indexNode
        super.init()
    }

    /// Creates an array element node with a constant index.
    public convenience init(_ node: Node, _ index: Int) {
        self.init(node, IntNode(index))
    }

    /// Whether this object is an array element node.
    public var isArrayElementNode: Bool { true }

    override public func childNodes() -> [Node] {
        [node, indexNode]
    }

    open override func isCacheable(_ builder: NodeBuilder) -> Bool {
        false
    }

    open override func getNodeType(_ builder: NodeBuilder) -> String {
        if let array = node as? ArrayNode {
            return array.getNodeType(builder)
        }
        return node.getElementType(builder)
    }

    open override func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        let source = builder.build(node, type)
        let index = builder.build(indexNode, "int")
        return "\(source)[\(index)]"
    }
}

/// Creates an array node from element values.
@MainActor
public func array<T: Node>(_ values: [T]) -> ArrayNode {
    ArrayNode(values.map { $0 as Node })
}

/// Creates an array node with a type and element count.
@MainActor
public func array(_ nodeType: String, _ count: Int) -> ArrayNode {
    ArrayNode(nodeType, count)
}

// MARK: - Spherical harmonics irradiance

/// Evaluates spherical harmonics irradiance for a unit normal.
@MainActor
public func getShIrradianceAt(_ normal: Node, _ shCoefficients: Node) -> Node {
    let x = normal.x
    let y = normal.y
    let z = normal.z

    var result: Node = shCoefficients.element(0).mul(0.886227)

    result = result.add(shCoefficients.element(1).mul(CGFloat(2.0 * 0.511664)).mul(y))
    result = result.add(shCoefficients.element(2).mul(CGFloat(2.0 * 0.511664)).mul(z))
    result = result.add(shCoefficients.element(3).mul(CGFloat(2.0 * 0.511664)).mul(x))

    result = result.add(shCoefficients.element(4).mul(CGFloat(2.0 * 0.429043)).mul(x).mul(y))
    result = result.add(shCoefficients.element(5).mul(CGFloat(2.0 * 0.429043)).mul(y).mul(z))
    result = result.add(shCoefficients.element(6).mul(z.mul(z).mul(0.743125).sub(0.247708)))
    result = result.add(shCoefficients.element(7).mul(CGFloat(2.0 * 0.429043)).mul(x).mul(z))
    result = result.add(shCoefficients.element(8).mul(0.429043).mul(x.mul(x).sub(y.mul(y))))

    return result
}
