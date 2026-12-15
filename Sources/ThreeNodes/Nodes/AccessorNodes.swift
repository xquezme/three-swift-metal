import Foundation
import ThreeGeometries
import ThreeMath
import ThreeTextures

/// A named vertex attribute consumed by the node graph.
@MainActor
open class AttributeNode: Node {
    /// The attribute name in the geometry.
    public var attributeName: String

    /// Creates an attribute node.
    public init(_ attributeName: String, nodeType: String? = nil) {
        self.attributeName = attributeName
        super.init(nodeType)
        global = true
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func getHash(_ builder: NodeBuilder) -> String {
        attributeName
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        if let nodeType { return nodeType }
        if let geometry = builder.geometry,
            let attribute = geometry.attributes[attributeName]
        {
            if attribute.itemSize >= 4 { return "vec4" }
            if attribute.itemSize == 3 { return "vec3" }
            if attribute.itemSize == 2 { return "vec2" }
        }
        return "float"
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        let type = getNodeType(builder)
        return builder.attributeSnippet(attributeName, type: type)
    }
}

/// An attribute node that reads the vertex color attribute.
@MainActor
public final class VertexColorNode: AttributeNode {
    /// The attribute index.
    public let index: Int

    /// Creates a vertex color node.
    public init(_ index: Int = 0) {
        self.index = index
        super.init(index > 0 ? "color\(index)" : "color", nodeType: "vec4")
    }
}

/// Samples a two-dimensional texture.
@MainActor
open class TextureNode: UniformNode {
    /// The texture to sample.
    public var texture: Texture?
    /// The texture coordinates node.
    public var uvNode: Node
    /// An optional mip level node.
    public var levelNode: Node?
    /// An optional mip bias node.
    public var biasNode: Node?
    /// Whether this object is a texture node.
    public var isTextureNode: Bool { true }
    /// Whether this node samples a 3D texture instead of a 2D texture.
    public var is3D: Bool = false

    /// Creates a texture node.
    public init(
        _ texture: Texture? = nil,
        uvNode: Node? = nil,
        levelNode: Node? = nil,
        biasNode: Node? = nil,
    ) {
        self.texture = texture
        self.uvNode = uvNode ?? UVNode(0)
        self.levelNode = levelNode
        self.biasNode = biasNode
        super.init(texture ?? Texture(), nodeType: "vec4")
    }

    override public func isCacheable(_ builder: NodeBuilder) -> Bool { false }

    override public func childNodes() -> [Node] {
        var children: [Node] = [uvNode]
        if let levelNode { children.append(levelNode) }
        if let biasNode { children.append(biasNode) }
        return children
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec4" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if texture == nil {
            builder.recordError("TextureNode: texture is nil; the renderer binds a fallback texture.")
        }
        let binding = builder.registerTexture(self)
        let uv = builder.build(uvNode, is3D ? "vec3" : "vec2")
        return "\(binding.texture).sample(\(binding.sampler), \(uv))"
    }
}

/// Reads the primary texture coordinate attribute.
@MainActor
public final class UVNode: Node {
    /// The UV channel index.
    public let index: Int

    /// Creates a UV node.
    public init(_ index: Int = 0) {
        self.index = index
        super.init("vec2")
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec2" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if index == 0 {
            return "nUv"
        }
        builder.recordError("UVNode: UV channel \\(index) is not supported; only uv0 is available.")
        return "nUv"
    }
}

/// Reads the object position in different coordinate spaces.
@MainActor
public final class PositionNode: Node {
    /// The coordinate space scope.
    public enum Scope: String, Sendable, CaseIterable {
        /// The geometry position attribute.
        case geometry
        /// The transformed local position.
        case local
        /// The world position.
        case world
        /// The view-space position.
        case view
        /// The normalized world-space position direction.
        case worldDirection
        /// The normalized view-space position direction.
        case viewDirection
    }

    /// The selected scope.
    public let scope: Scope

    /// Creates a position node.
    public init(_ scope: Scope) {
        self.scope = scope
        super.init("vec3")
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec3" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        switch scope {
        case .geometry, .local:
            return "nPositionLocal"
        case .world:
            return "nWorldPosition"
        case .view:
            return "nViewPosition"
        case .worldDirection:
            return "normalize((u.modelMatrix * float4(nPositionLocal, 0.0f)).xyz)"
        case .viewDirection:
            return "normalize(-nViewPosition)"
        }
    }
}

/// Reads the object normal in different coordinate spaces.
@MainActor
public final class NormalNode: Node {
    /// The coordinate space scope.
    public enum Scope: String, Sendable, CaseIterable {
        /// The geometry normal attribute.
        case geometry
        /// The local-space normal.
        case local
        /// The view-space normal.
        case view
        /// The world-space normal.
        case world
    }

    /// The selected scope.
    public let scope: Scope

    /// Creates a normal node.
    public init(_ scope: Scope) {
        self.scope = scope
        super.init("vec3")
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "vec3" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        switch scope {
        case .geometry, .local:
            return "nNormalLocal"
        case .view:
            return "nNormalView"
        case .world:
            return "nNormalWorld"
        }
    }
}

/// Reads whether the current fragment is front-facing.
@MainActor
public final class FrontFacingNode: Node {
    /// Creates a front-facing node.
    public init() {
        super.init("bool")
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String { "bool" }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        if builder.shaderStage == .fragment {
            return "frontFacing"
        }
        builder.recordError("FrontFacingNode is only available in the fragment stage.")
        return "true"
    }
}

/// Reads camera properties and matrices.
@MainActor
public final class CameraNode: Node {
    /// The camera property scope.
    public enum Scope: String, Sendable, CaseIterable {
        /// The camera world position.
        case position
        /// The camera view matrix.
        case viewMatrix
        /// The camera projection matrix.
        case projectionMatrix
        /// The camera normal matrix.
        case normalMatrix
    }

    /// The selected scope.
    public let scope: Scope

    /// Creates a camera node.
    public init(_ scope: Scope) {
        self.scope = scope
        super.init(scope == .position ? "vec3" : (scope == .normalMatrix ? "mat3" : "mat4"))
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        nodeType ?? (scope == .position ? "vec3" : (scope == .normalMatrix ? "mat3" : "mat4"))
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        switch scope {
        case .position:
            return builder.builtinUniform("cameraPosition", type: "vec3")
        case .viewMatrix:
            return builder.builtinUniform("viewMatrix", type: "mat4")
        case .projectionMatrix:
            return builder.builtinUniform("projectionMatrix", type: "mat4")
        case .normalMatrix:
            return builder.builtinUniform("normalMatrix", type: "mat3")
        }
    }
}

/// Reads model matrices and derived values.
@MainActor
public final class ModelNode: Node {
    /// The model property scope.
    public enum Scope: String, Sendable, CaseIterable {
        /// The model world matrix.
        case worldMatrix
        /// The model view matrix.
        case viewMatrix
        /// The model normal matrix.
        case normalMatrix
        /// The model world position.
        case position
        /// The model forward direction.
        case direction
        /// The model scale.
        case scale
        /// The model view position.
        case viewPosition
    }

    /// The selected scope.
    public let scope: Scope

    /// Creates a model node.
    public init(_ scope: Scope) {
        self.scope = scope
        let type: String
        switch scope {
        case .worldMatrix, .viewMatrix: type = "mat4"
        case .normalMatrix: type = "mat3"
        case .position, .direction, .scale, .viewPosition: type = "vec3"
        }
        super.init(type)
    }

    override public func getNodeType(_ builder: NodeBuilder) -> String {
        if let nodeType { return nodeType }
        switch scope {
        case .worldMatrix, .viewMatrix: return "mat4"
        case .normalMatrix: return "mat3"
        default: return "vec3"
        }
    }

    override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String {
        switch scope {
        case .worldMatrix:
            return builder.builtinUniform("modelMatrix", type: "mat4")
        case .viewMatrix:
            return builder.builtinUniform("modelViewMatrix", type: "mat4")
        case .normalMatrix:
            return builder.builtinUniform("normalMatrix", type: "mat3")
        case .position:
            return "nWorldPosition"
        case .direction:
            return "normalize((u.modelMatrix * float4(0.0f, 0.0f, 1.0f, 0.0f)).xyz)"
        case .scale:
            return "float3(length(u.modelMatrix[0].xyz), length(u.modelMatrix[1].xyz), length(u.modelMatrix[2].xyz))"
        case .viewPosition:
            return "nViewPosition"
        }
    }
}
