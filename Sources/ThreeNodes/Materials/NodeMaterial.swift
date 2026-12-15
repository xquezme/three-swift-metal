import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// A material whose shading is authored as a node graph.
///
/// The node graph is lowered to Metal Shading Language by `NodeBuilder` at render time.
///
/// ```js
/// const material = new THREE.NodeMaterial();
/// material.colorNode = THREE.color( 0xff0000 );
/// ```
///
/// ```swift
/// let material = NodeMaterial()
/// material.colorNode = color(0xff0000)
/// ```
@MainActor
open class NodeMaterial: Material {
    /// Whether this material is a node material.
    public var isNodeMaterial: Bool { true }

    /// Whether the material is affected by fog. Fog blending is not applied to node materials yet.
    public var fog: Bool = true

    /// Whether the material is affected by lights.
    public var lights: Bool = false

    /// The node providing the diffuse color. When `nil`, `color` and `map` are used.
    public var colorNode: Node?
    /// The node providing the opacity. When `nil`, `opacity` is used.
    public var opacityNode: Node?
    /// The node providing the surface normal.
    public var normalNode: Node?
    /// The node overriding the local vertex position.
    public var positionNode: Node?
    /// The node replacing the complete fragment output as a vec4.
    public var fragmentNode: Node?
    /// The node replacing the clip-space vertex position as a vec4.
    public var vertexNode: Node?
    /// An optional context node applied to the material graph.
    public var contextNode: ContextNode?
    /// The node overriding alpha testing threshold.
    public var alphaTestNode: Node?
    /// The node overriding the fragment mask.
    public var maskNode: Node?
    /// The node overriding ambient occlusion.
    public var aoNode: Node?

    /// The default diffuse color used when `colorNode` is `nil`.
    public var color: Color = Color(0xffffff)
    /// The default color map used when `colorNode` is `nil`.
    public var map: Texture?

    /// Creates a node material with default values.
    public required init() {
        super.init()
        type = "NodeMaterial"
    }

    /// Creates a node material with default values.
    public convenience init(colorNode: Node? = nil, opacityNode: Node? = nil) {
        self.init()
        self.colorNode = colorNode
        self.opacityNode = opacityNode
    }

    /// Returns a cache key derived from the node graph structure.
    open override func customProgramCacheKey() -> String {
        var keys: [Int] = []
        let nodes: [Node?] = [
            colorNode, opacityNode, normalNode, positionNode, fragmentNode,
            vertexNode, alphaTestNode, maskNode, aoNode, contextNode,
        ]
        for node in nodes {
            if let node {
                keys.append(node.getCacheKey(force: true))
            }
        }
        return "NodeMaterial\(hashArray(keys))"
    }

    /// Prepares the node material with the given builder.
    open func setup(_ builder: NodeBuilder) {
    }

    /// Builds the node material with the given builder.
    open func build(_ builder: NodeBuilder) {
        setup(builder)
    }

    /// Builds the Metal shader program for this material.
    ///
    /// - Parameter geometry: The geometry that will be rendered, used to detect vertex attributes.
    /// - Returns: The generated shader program, uniform layout, and texture bindings.
    /// - Throws: The first `NodeError` recorded while generating shader code.
    public func buildShaderProgram(geometry: BufferGeometry? = nil) throws -> NodeShaderProgram {
        let builder = NodeBuilder(material: self, geometry: geometry)
        setup(builder)
        let program = builder.buildProgram(for: self)
        if let error = program.errors.first {
            throw error
        }
        return program
    }

    @MainActor
    func generateFragment(builder: NodeBuilder) -> String {
        if let fragmentNode {
            return builder.build(fragmentNode, "vec4")
        }

        let opacitySnippet: String
        if let opacityNode {
            opacitySnippet = builder.build(opacityNode, "float")
        } else {
            opacitySnippet = builder.floatLiteral(opacity)
        }

        let outputSnippet: String
        if let colorNode {
            let type = colorNode.getNodeType(builder)
            let snippet = builder.build(colorNode, type)
            var baseColor: String
            var alpha: String
            if builder.getTypeLength(type) == 4 {
                baseColor = "(\(snippet)).rgb"
                alpha = "(\(snippet)).a"
            } else {
                baseColor = snippet
                alpha = "1.0f"
            }
            if vertexColors && builder.hasColorAttribute {
                baseColor = "(\(baseColor) * nColor.rgb)"
                alpha = "(\(alpha) * nColor.a)"
            }
            outputSnippet = "float4(\(baseColor), \(alpha) * \(opacitySnippet))"
        } else {
            var colorSnippet = builder.generateConst("vec4", color)
            if let map {
                let textureNode = TextureNode(map, uvNode: UVNode(0))
                let sampled = builder.build(textureNode, "vec4")
                colorSnippet = "(\(colorSnippet) * \(sampled))"
            }
            if vertexColors && builder.hasColorAttribute {
                colorSnippet = "(\(colorSnippet) * nColor)"
            }
            outputSnippet = "float4((\(colorSnippet)).rgb, (\(colorSnippet)).a * \(opacitySnippet))"
        }
        if alphaTest > 0 {
            let variable = builder.declareVariable(
                key: ObjectIdentifier(self),
                suggestedName: "nodeFragmentColor",
                type: "vec4",
                readOnly: false,
                initial: outputSnippet,
            )
            builder.addLine("if (\(variable).a <= \(builder.floatLiteral(alphaTest))) { discard_fragment(); }")
            return variable
        }
        return outputSnippet
    }
}

/// A node material that renders an unlit diffuse color with optional texture map.
///
/// ```js
/// const material = new THREE.MeshBasicNodeMaterial();
/// material.colorNode = THREE.color( 0x00ff00 );
/// ```
///
/// ```swift
/// let material = MeshBasicNodeMaterial()
/// material.colorNode = color(0x00ff00)
/// ```
@MainActor
public final class MeshBasicNodeMaterial: NodeMaterial {
    /// Creates a basic node material.
    public required init() {
        super.init()
        type = "MeshBasicNodeMaterial"
    }
}
