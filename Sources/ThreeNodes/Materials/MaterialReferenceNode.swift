import Foundation
import ThreeMaterials
import ThreeMath

/// References a material property as a uniform value.
@MainActor
public final class MaterialReferenceNode: UniformNode {
    /// The property name on the material.
    public let property: String
    /// The uniform type used to represent the property.
    public let uniformType: String
    /// The material that owns the property, or `nil` to use the builder material.
    public let material: Material?
    /// Whether this object is a material reference node.
    public var isMaterialReferenceNode: Bool { true }

    /// Creates a material reference node.
    public init(_ property: String, _ uniformType: String, _ material: Material? = nil) {
        self.property = property
        self.uniformType = uniformType
        self.material = material
        super.init(0, nodeType: uniformType)
        self.name = property
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        uniformType
    }

    override public func getHash(_ builder: NodeBuilder) -> String {
        "\(property)#\(id)"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if let resolved = resolveValue(builder: builder) {
            self.value = resolved
        }
        return super.generate(builder, outputType)
    }

    private func resolveValue(builder: NodeBuilder) -> Any? {
        guard let material = material ?? builder.material else { return nil }
        if let instance = material as? NodeMaterialInstance,
            let value = instance.instanceValue(for: property)
        {
            return value
        }
        if let values = material.userData[property] {
            return values
        }
        return MaterialReferenceNode.readProperty(property, from: material)
    }

    private static func readProperty(_ name: String, from object: Any) -> Any? {
        var mirror: Mirror? = Mirror(reflecting: object)
        while let current = mirror {
            for child in current.children where child.label == name {
                return child.value
            }
            if let superclass = current.superclassMirror {
                mirror = superclass
            } else {
                mirror = nil
            }
        }
        return nil
    }
}

/// Creates a material property reference node.
@MainActor
public func materialReference(_ name: String, _ type: String, _ material: Material? = nil) -> MaterialReferenceNode {
    MaterialReferenceNode(name, type, material)
}
