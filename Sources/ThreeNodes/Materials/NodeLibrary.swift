import Foundation
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// Maps standard material and tone-mapping types to node implementations.
///
/// ```js
/// const library = new NodeLibrary();
/// library.addMaterial( MeshBasicNodeMaterial, 'MeshBasicMaterial' );
/// const nodeMaterial = library.fromMaterial( new MeshBasicMaterial() );
/// ```
///
/// ```swift
/// let library = NodeLibrary()
/// library.addMaterial(MeshBasicNodeMaterial.self, materialClassType: "MeshBasicMaterial")
/// let nodeMaterial = library.fromMaterial(MeshBasicMaterial())
/// ```
@MainActor
public final class NodeLibrary {
    /// Node material classes keyed by material type.
    public private(set) var materialNodes: [String: NodeMaterial.Type] = [:]
    /// Tone-mapping node functions keyed by tone-mapping constant.
    public private(set) var toneMappingNodes: [Int: (Node, Node) -> Node] = [:]

    /// Creates an empty node library.
    public init() {}

    /// Returns the matching node material for a material.
    ///
    /// Node materials and node material instances return themselves. Other material types
    /// create the registered node material and copy the source material properties.
    ///
    /// - Parameter material: The source material.
    /// - Returns: The matching node material, or `nil` when no type is registered.
    public func fromMaterial(_ material: Material) -> Material? {
        if let nodeMaterial = material as? NodeMaterial {
            return nodeMaterial
        }
        if let instance = material as? NodeMaterialInstance {
            return instance
        }
        guard let nodeMaterialClass = getMaterialNodeClass(material.type) else {
            return nil
        }
        let nodeMaterial = nodeMaterialClass.init()
        copyProperties(from: material, to: nodeMaterial)
        return nodeMaterial
    }

    /// Adds a tone-mapping node function for a tone-mapping constant.
    public func addToneMapping(_ toneMappingNode: @escaping (Node, Node) -> Node, _ toneMapping: Int) {
        if toneMappingNodes[toneMapping] != nil { return }
        toneMappingNodes[toneMapping] = toneMappingNode
    }

    /// Returns the tone-mapping node function for a tone-mapping constant.
    public func getToneMappingFunction(_ toneMapping: Int) -> ((Node, Node) -> Node)? {
        toneMappingNodes[toneMapping]
    }

    /// Returns the node material class registered for a material type.
    public func getMaterialNodeClass(_ materialType: String) -> NodeMaterial.Type? {
        materialNodes[materialType]
    }

    /// Adds a node material class for a material type.
    public func addMaterial(_ materialNodeClass: NodeMaterial.Type, materialClassType: String) {
        if materialNodes[materialClassType] != nil { return }
        materialNodes[materialClassType] = materialNodeClass
    }

    private func copyProperties(from source: Material, to target: NodeMaterial) {
        target.copy(source)
        target.defines = source.defines
        if let basicSource = source as? MeshBasicMaterial,
            let basicTarget = target as? MeshBasicNodeMaterial
        {
            basicTarget.color.copy(basicSource.color)
            basicTarget.map = basicSource.map
        }
    }
}
