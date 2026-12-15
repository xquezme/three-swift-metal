import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// An error raised by `NodeMaterialInstance`.
@ThreeMemberwiseInit
public struct NodeMaterialInstanceError: Error, LocalizedError, Sendable, Equatable {
    /// A human-readable error description.
    @ThreeInit(label: "_")
    public let message: String

    public var errorDescription: String? { message }

    /// The error raised when the supplied material is not a node material.
    public static let requiresNodeMaterial = NodeMaterialInstanceError(
        "THREE.NodeMaterialInstance: The parameter must be a NodeMaterial."
    )
}

/// A material instance that reuses the shader of a node material with its own properties.
///
/// All instances created from the same node material share one shader build. Instance values
/// are stored on the instance and read in the shared node graph with `materialReference`.
/// Node properties are read-only and always read from the node material.
@MainActor
@dynamicMemberLookup
public final class NodeMaterialInstance: Material {
    /// The node material that defines the shared shader.
    public let nodeMaterial: NodeMaterial
    /// Whether this material is a node material instance.
    public var isNodeMaterialInstance: Bool { true }
    /// Whether this material is a node material.
    ///
    /// Node material instances delegate their shader to the node material and report `true`,
    /// matching the copied flag on the Three.js instance.
    public var isNodeMaterial: Bool { true }
    /// Instance-local values that shadow material properties.
    private var instanceValues: [String: Any] = [:]

    /// Reads a node property from the node material.
    public var colorNode: Node? { nodeMaterial.colorNode }
    /// Reads the opacity node property from the node material.
    public var opacityNode: Node? { nodeMaterial.opacityNode }
    /// Reads the normal node property from the node material.
    public var normalNode: Node? { nodeMaterial.normalNode }
    /// Reads the position node property from the node material.
    public var positionNode: Node? { nodeMaterial.positionNode }
    /// Reads the fragment node property from the node material.
    public var fragmentNode: Node? { nodeMaterial.fragmentNode }
    /// Reads the vertex node property from the node material.
    public var vertexNode: Node? { nodeMaterial.vertexNode }
    /// Reads the context node property from the node material.
    public var contextNode: ContextNode? { nodeMaterial.contextNode }
    /// Reads the alpha test node property from the node material.
    public var alphaTestNode: Node? { nodeMaterial.alphaTestNode }
    /// Reads the mask node property from the node material.
    public var maskNode: Node? { nodeMaterial.maskNode }
    /// Reads the ambient occlusion node property from the node material.
    public var aoNode: Node? { nodeMaterial.aoNode }

    /// Reads or writes an instance-local value by property name.
    public subscript(dynamicMember member: String) -> Any? {
        get { instanceValues[member] }
        set { instanceValues[member] = newValue }
    }

    /// Creates an instance from a node material.
    public required init(nodeMaterial: NodeMaterial) {
        self.nodeMaterial = nodeMaterial
        super.init()
        _ = self.copy(nodeMaterial)
        type = "NodeMaterialInstance"
    }

    /// Creates an instance from a node material.
    public convenience init(_ nodeMaterial: NodeMaterial) {
        self.init(nodeMaterial: nodeMaterial)
    }

    /// Creates an instance from a material, validating that it is a node material.
    public convenience init(_ material: Material) throws {
        try self.init(Optional(material))
    }

    /// Creates an instance from an optional material, validating that it is a node material.
    ///
    /// Pass `nil` to model `new NodeMaterialInstance()` in Three.js. Swift cannot make the
    /// required no-argument initializer throw, so this overload provides the throwing path.
    ///
    /// - Parameter material: The source material, or `nil`.
    /// - Throws: `NodeMaterialInstanceError.requiresNodeMaterial` when the material is `nil`
    ///   or is not a node material.
    public convenience init(_ material: Material?) throws {
        guard let nodeMaterial = material as? NodeMaterial else {
            throw NodeMaterialInstanceError.requiresNodeMaterial
        }
        self.init(nodeMaterial)
    }

    /// Creates an instance from an optional material, validating that it is a node material.
    ///
    /// Omit the argument or pass `nil` to model `new NodeMaterialInstance()` in Three.js.
    /// Swift cannot make the required no-argument initializer throw, so this factory
    /// provides the throwing path.
    ///
    /// - Parameter material: The source material, or `nil`.
    /// - Returns: A node material instance.
    /// - Throws: `NodeMaterialInstanceError.requiresNodeMaterial` when the material is `nil`
    ///   or is not a node material.
    public static func create(_ material: Material? = nil) throws -> NodeMaterialInstance {
        try NodeMaterialInstance(material)
    }

    /// Swift requires the non-throwing initializer from `Material`. This initializer is
    /// unavailable because a node material is mandatory. Use `init(nodeMaterial:)` for a
    /// valid node material, or `try create()` to report an absent argument.
    @available(
        *,
        unavailable,
        message:
            "NodeMaterialInstance requires a node material. Use init(nodeMaterial:) or try create(nil) for a throwing check."
    )
    public required convenience init() {
        self.init(NodeMaterial())
    }

    /// Returns the cache key of the shared node material shader.
    public override func customProgramCacheKey() -> String {
        "\(nodeMaterial.uuid),\(nodeMaterial.version)"
    }

    /// The version of the shared node material.
    public override var version: Int {
        get { nodeMaterial.version }
        set {}
    }

    /// Builds the shared shader with this instance as the builder material.
    public func build(_ builder: NodeBuilder) {
        nodeMaterial.build(builder)
    }

    /// Builds the Metal shader program while keeping this instance as the builder material.
    public func buildShaderProgram(geometry: BufferGeometry? = nil) throws -> NodeShaderProgram {
        let builder = NodeBuilder(material: self, geometry: geometry)
        nodeMaterial.build(builder)
        let program = builder.buildProgram(for: nodeMaterial)
        if let error = program.errors.first {
            throw error
        }
        return program
    }

    /// Returns an instance-local value used by `MaterialReferenceNode`.
    public func instanceValue(for name: String) -> Any? {
        if let value = instanceValues[name] {
            return value
        }
        return userData[name]
    }

    /// Copies the values of the given material instance to this instance.
    @discardableResult
    public override func copy(_ source: Material) -> Self {
        super.copy(source)
        if let source = source as? NodeMaterialInstance {
            instanceValues = source.instanceValues
        } else if let source = source as? NodeMaterial {
            instanceValues = [:]
            userData = source.userData
        }
        return self
    }

    /// Returns a new node material instance that shares the same node material.
    public override func clone() -> Self {
        let cloned = Self.init(nodeMaterial: nodeMaterial)
        return cloned.copy(self)
    }
}
