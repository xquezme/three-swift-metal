import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeTextures

// MARK: - Converters and constructors

/// Converts a value or node to a float node.
@MainActor
public func float(_ value: CGFloat) -> ConstNode {
    let node = ConstNode(value, nodeType: "float")
    node.assignable = true
    return node
}

/// Converts a value or node to a float node.
@MainActor
public func float(_ value: Double) -> ConstNode {
    let node = ConstNode(CGFloat(value), nodeType: "float")
    node.assignable = true
    return node
}

/// Converts a value or node to a float node.
@MainActor
public func float(_ value: Int) -> ConstNode {
    let node = ConstNode(CGFloat(value), nodeType: "float")
    node.assignable = true
    return node
}

/// Converts a node to float.
@MainActor
public func float(_ node: Node) -> Node {
    let result = ConvertNode(node, convertTo: "float")
    result.assignable = true
    return result
}

/// Returns a zero float node.
@MainActor
public func float() -> ConstNode {
    let node = ConstNode(CGFloat(0), nodeType: "float")
    node.assignable = true
    return node
}

/// Converts a value or node to an int node.
@MainActor
public func int(_ value: Int) -> ConstNode {
    let node = ConstNode(value, nodeType: "int")
    node.assignable = true
    return node
}

/// Converts a node to int.
@MainActor
public func int(_ node: Node) -> Node {
    let result = ConvertNode(node, convertTo: "int")
    result.assignable = true
    return result
}

/// Returns a zero int node.
@MainActor
public func int() -> ConstNode {
    let node = ConstNode(0, nodeType: "int")
    node.assignable = true
    return node
}

/// Converts a value or node to an unsigned int node.
@MainActor
public func uint(_ value: UInt) -> ConstNode {
    let node = ConstNode(value, nodeType: "uint")
    node.assignable = true
    return node
}

/// Converts a value to an unsigned int node.
@MainActor
public func uint(_ value: Int) -> ConstNode {
    let node = ConstNode(UInt(max(0, value)), nodeType: "uint")
    node.assignable = true
    return node
}

/// Converts a node to unsigned int.
@MainActor
public func uint(_ node: Node) -> Node {
    let result = ConvertNode(node, convertTo: "uint")
    result.assignable = true
    return result
}

/// Returns a zero unsigned int node.
@MainActor
public func uint() -> ConstNode {
    let node = ConstNode(UInt(0), nodeType: "uint")
    node.assignable = true
    return node
}

/// Returns a boolean node.
@MainActor
public func bool(_ value: Bool) -> ConstNode {
    let node = ConstNode(value, nodeType: "bool")
    node.assignable = true
    return node
}

/// Converts a node to boolean.
@MainActor
public func bool(_ node: Node) -> Node {
    let result = ConvertNode(node, convertTo: "bool")
    result.assignable = true
    return result
}

/// Returns a false boolean node.
@MainActor
public func bool() -> ConstNode {
    let node = ConstNode(false, nodeType: "bool")
    node.assignable = true
    return node
}

/// Creates a vec2 node from a value.
@MainActor
public func vec2(_ value: Vector2) -> Vector2Node {
    Vector2Node(value)
}

/// Creates a vec2 node from scalar components.
@MainActor
public func vec2(_ x: CGFloat, _ y: CGFloat) -> Vector2Node {
    Vector2Node(Vector2(x, y))
}

/// Creates a vec2 node from component nodes.
@MainActor
public func vec2(_ x: Node, _ y: Node) -> Vector2Node {
    Vector2Node([x, y])
}

/// Creates a vec2 node from a node and a scalar component.
@MainActor
public func vec2(_ x: Node, _ y: CGFloat) -> Vector2Node {
    Vector2Node([x, float(y)])
}

/// Creates a vec2 node from a scalar and a node component.
@MainActor
public func vec2(_ x: CGFloat, _ y: Node) -> Vector2Node {
    Vector2Node([float(x), y])
}

/// Broadcasts a scalar node to vec2.
@MainActor
public func vec2(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "vec2")
}

/// Returns a zero vec2 node.
@MainActor
public func vec2() -> Vector2Node {
    Vector2Node(Vector2(0, 0))
}

/// Creates a vec3 node from a value.
@MainActor
public func vec3(_ value: Vector3) -> Vector3Node {
    Vector3Node(value)
}

/// Creates a vec3 node from scalar components.
@MainActor
public func vec3(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Vector3Node {
    Vector3Node(Vector3(x, y, z))
}

/// Creates a vec3 node from component nodes.
@MainActor
public func vec3(_ x: Node, _ y: Node, _ z: Node) -> Vector3Node {
    Vector3Node([x, y, z])
}

/// Creates a vec3 node from two nodes and a scalar.
@MainActor
public func vec3(_ x: Node, _ y: Node, _ z: CGFloat) -> Vector3Node {
    Vector3Node([x, y, float(z)])
}

/// Creates a vec3 node from a node, a scalar, and a node.
@MainActor
public func vec3(_ x: Node, _ y: CGFloat, _ z: Node) -> Vector3Node {
    Vector3Node([x, float(y), z])
}

/// Creates a vec3 node from a scalar, a node, and a node.
@MainActor
public func vec3(_ x: CGFloat, _ y: Node, _ z: Node) -> Vector3Node {
    Vector3Node([float(x), y, z])
}

/// Creates a vec3 node from a node, two scalars.
@MainActor
public func vec3(_ x: Node, _ y: CGFloat, _ z: CGFloat) -> Vector3Node {
    Vector3Node([x, float(y), float(z)])
}

/// Creates a vec3 node from a scalar, a node, and a scalar.
@MainActor
public func vec3(_ x: CGFloat, _ y: Node, _ z: CGFloat) -> Vector3Node {
    Vector3Node([float(x), y, float(z)])
}

/// Creates a vec3 node from two scalars and a node.
@MainActor
public func vec3(_ x: CGFloat, _ y: CGFloat, _ z: Node) -> Vector3Node {
    Vector3Node([float(x), float(y), z])
}

/// Broadcasts a scalar node to vec3.
@MainActor
public func vec3(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "vec3")
}

/// Returns a zero vec3 node.
@MainActor
public func vec3() -> Vector3Node {
    Vector3Node(Vector3(0, 0, 0))
}

/// Creates a vec4 node from a value.
@MainActor
public func vec4(_ value: Vector4) -> Vector4Node {
    Vector4Node(value)
}

/// Creates a vec4 node from a color.
@MainActor
public func vec4(_ color: Color, _ alpha: CGFloat = 1) -> Vector4Node {
    Vector4Node(Vector4(color.r, color.g, color.b, alpha))
}

/// Creates a vec4 node from scalar components.
@MainActor
public func vec4(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> Vector4Node {
    Vector4Node(Vector4(x, y, z, w))
}

/// Creates a vec4 node from component nodes.
@MainActor
public func vec4(_ x: Node, _ y: Node, _ z: Node, _ w: Node) -> Vector4Node {
    Vector4Node([x, y, z, w])
}

/// Creates a vec4 node from a vec3 node and a scalar alpha.
@MainActor
public func vec4(_ xyz: Node, _ w: CGFloat) -> Vector4Node {
    Vector4Node([xyz, float(w)])
}

/// Creates a vec4 node from a vec3 node and an alpha node.
@MainActor
public func vec4(_ xyz: Node, _ w: Node) -> Vector4Node {
    Vector4Node([xyz, w])
}

/// Broadcasts a scalar node to vec4.
@MainActor
public func vec4(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "vec4")
}

/// Returns a zero vec4 node.
@MainActor
public func vec4() -> Vector4Node {
    Vector4Node(Vector4(0, 0, 0, 0))
}

/// Creates an ivec2 node from integer components.
@MainActor
public func ivec2(_ x: Int, _ y: Int) -> Node {
    TypedVectorNode("ivec2", [int(x), int(y)])
}

/// Broadcasts an integer node to ivec2.
@MainActor
public func ivec2(_ x: Node) -> Node {
    TypedVectorNode("ivec2", [x])
}

/// Broadcasts an integer scalar to ivec2.
@MainActor
public func ivec2(_ x: Int) -> Node {
    ivec2(int(x))
}

/// Creates an ivec3 node from integer components.
@MainActor
public func ivec3(_ x: Int, _ y: Int, _ z: Int) -> Node {
    TypedVectorNode("ivec3", [int(x), int(y), int(z)])
}

/// Broadcasts an integer node to ivec3.
@MainActor
public func ivec3(_ x: Node) -> Node {
    TypedVectorNode("ivec3", [x])
}

/// Broadcasts an integer scalar to ivec3.
@MainActor
public func ivec3(_ x: Int) -> Node {
    ivec3(int(x))
}

/// Creates an ivec4 node from integer components.
@MainActor
public func ivec4(_ x: Int, _ y: Int, _ z: Int, _ w: Int) -> Node {
    TypedVectorNode("ivec4", [int(x), int(y), int(z), int(w)])
}

/// Broadcasts an integer node to ivec4.
@MainActor
public func ivec4(_ x: Node) -> Node {
    TypedVectorNode("ivec4", [x])
}

/// Broadcasts an integer scalar to ivec4.
@MainActor
public func ivec4(_ x: Int) -> Node {
    ivec4(int(x))
}

/// Creates a uvec2 node from unsigned components.
@MainActor
public func uvec2(_ x: UInt, _ y: UInt) -> Node {
    TypedVectorNode("uvec2", [uint(x), uint(y)])
}

/// Creates a uvec2 node from component nodes.
@MainActor
public func uvec2(_ x: Node, _ y: Node) -> Node {
    TypedVectorNode("uvec2", [x, y])
}

/// Broadcasts an unsigned integer node to uvec2.
@MainActor
public func uvec2(_ x: Node) -> Node {
    TypedVectorNode("uvec2", [x])
}

/// Broadcasts an unsigned integer scalar to uvec2.
@MainActor
public func uvec2(_ x: UInt) -> Node {
    uvec2(uint(x))
}

/// Creates a uvec3 node from unsigned components.
@MainActor
public func uvec3(_ x: UInt, _ y: UInt, _ z: UInt) -> Node {
    TypedVectorNode("uvec3", [uint(x), uint(y), uint(z)])
}

/// Broadcasts an unsigned integer node to uvec3.
@MainActor
public func uvec3(_ x: Node) -> Node {
    TypedVectorNode("uvec3", [x])
}

/// Broadcasts an unsigned integer scalar to uvec3.
@MainActor
public func uvec3(_ x: UInt) -> Node {
    uvec3(uint(x))
}

/// Creates a uvec4 node from unsigned components.
@MainActor
public func uvec4(_ x: UInt, _ y: UInt, _ z: UInt, _ w: UInt) -> Node {
    TypedVectorNode("uvec4", [uint(x), uint(y), uint(z), uint(w)])
}

/// Broadcasts an unsigned integer node to uvec4.
@MainActor
public func uvec4(_ x: Node) -> Node {
    TypedVectorNode("uvec4", [x])
}

/// Broadcasts an unsigned integer scalar to uvec4.
@MainActor
public func uvec4(_ x: UInt) -> Node {
    uvec4(uint(x))
}

/// Creates a bvec2 node from boolean components.
@MainActor
public func bvec2(_ x: Bool, _ y: Bool) -> Node {
    bvec2(bool(x), bool(y))
}

/// Creates a bvec2 node from boolean nodes.
@MainActor
public func bvec2(_ x: Node, _ y: Node) -> Node {
    TypedVectorNode("bvec2", [x, y])
}

/// Broadcasts a boolean node to bvec2.
@MainActor
public func bvec2(_ x: Node) -> Node {
    TypedVectorNode("bvec2", [x])
}

/// Broadcasts a boolean scalar to bvec2.
@MainActor
public func bvec2(_ x: Bool) -> Node {
    bvec2(bool(x))
}

/// Returns a zero bvec2 node.
@MainActor
public func bvec2() -> Node {
    TypedVectorNode("bvec2", [bool(false), bool(false)])
}

/// Creates a bvec3 node from boolean components.
@MainActor
public func bvec3(_ x: Bool, _ y: Bool, _ z: Bool) -> Node {
    bvec3(bool(x), bool(y), bool(z))
}

/// Creates a bvec3 node from boolean nodes.
@MainActor
public func bvec3(_ x: Node, _ y: Node, _ z: Node) -> Node {
    TypedVectorNode("bvec3", [x, y, z])
}

/// Broadcasts a boolean node to bvec3.
@MainActor
public func bvec3(_ x: Node) -> Node {
    TypedVectorNode("bvec3", [x])
}

/// Broadcasts a boolean scalar to bvec3.
@MainActor
public func bvec3(_ x: Bool) -> Node {
    bvec3(bool(x))
}

/// Returns a zero bvec3 node.
@MainActor
public func bvec3() -> Node {
    TypedVectorNode("bvec3", [bool(false), bool(false), bool(false)])
}

/// Creates a bvec4 node from boolean components.
@MainActor
public func bvec4(_ x: Bool, _ y: Bool, _ z: Bool, _ w: Bool) -> Node {
    bvec4(bool(x), bool(y), bool(z), bool(w))
}

/// Creates a bvec4 node from boolean nodes.
@MainActor
public func bvec4(_ x: Node, _ y: Node, _ z: Node, _ w: Node) -> Node {
    TypedVectorNode("bvec4", [x, y, z, w])
}

/// Broadcasts a boolean node to bvec4.
@MainActor
public func bvec4(_ x: Node) -> Node {
    TypedVectorNode("bvec4", [x])
}

/// Broadcasts a boolean scalar to bvec4.
@MainActor
public func bvec4(_ x: Bool) -> Node {
    bvec4(bool(x))
}

/// Returns a zero bvec4 node.
@MainActor
public func bvec4() -> Node {
    TypedVectorNode("bvec4", [bool(false), bool(false), bool(false), bool(false)])
}

/// Creates a mat2 node from a matrix value.
@MainActor
public func mat2(_ value: Matrix2) -> ConstNode {
    ConstNode(value, nodeType: "mat2")
}

/// Creates a mat3 node from a matrix value.
@MainActor
public func mat3(_ value: Matrix3) -> Matrix3Node {
    Matrix3Node(value)
}

/// Creates a mat3 node from three column vector nodes.
@MainActor
public func mat3(_ column0: Node, _ column1: Node, _ column2: Node) -> Node {
    MatrixConstructorNode("mat3", columns: [column0, column1, column2])
}

/// Creates a mat3 node from a node.
@MainActor
public func mat3(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "mat3")
}

/// Returns an identity mat3 node.
@MainActor
public func mat3() -> Matrix3Node {
    Matrix3Node(Matrix3())
}

/// Creates a mat4 node from a matrix value.
@MainActor
public func mat4(_ value: Matrix4) -> Matrix4Node {
    Matrix4Node(value)
}

/// Creates a mat4 node from a node.
@MainActor
public func mat4(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "mat4")
}

/// Returns an identity mat4 node.
@MainActor
public func mat4() -> Matrix4Node {
    Matrix4Node(Matrix4())
}

/// Creates a color node from a hexadecimal sRGB color.
@MainActor
public func color(_ hex: Int) -> ColorNode {
    ColorNode(hex)
}

/// Creates a color node from a color value.
@MainActor
public func color(_ value: Color) -> ColorNode {
    ColorNode(value)
}

/// Creates a color node from linear RGB components.
@MainActor
public func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> ColorNode {
    ColorNode(r: r, g: g, b: b)
}

/// Converts a node to color.
@MainActor
public func color(_ node: Node) -> Node {
    ConvertNode(node, convertTo: "color")
}

// MARK: - Uniforms, attributes, accessors

/// Creates a uniform node backed by a Swift value.
@MainActor
public func uniform(_ value: Any, _ nodeType: String? = nil) -> Node {
    if let texture = value as? Texture, nodeType == nil {
        return TextureNode(texture)
    }
    return UniformNode(value, nodeType: nodeType)
}

/// Creates a vertex attribute node.
@MainActor
public func attribute(_ name: String, _ nodeType: String? = nil) -> AttributeNode {
    AttributeNode(name, nodeType: nodeType)
}

/// Creates a UV node for a channel.
@MainActor
public func uv(_ index: Int = 0) -> UVNode {
    UVNode(index)
}

/// Creates a node for the local-space vertex position.
@MainActor
public func positionLocal() -> PositionNode { PositionNode(.local) }

/// Creates a node for the geometry position attribute.
@MainActor
public func positionGeometry() -> PositionNode { PositionNode(.geometry) }

/// Creates a node for the world-space vertex position.
@MainActor
public func positionWorld() -> PositionNode { PositionNode(.world) }

/// Creates a node for the view-space vertex position.
@MainActor
public func positionView() -> PositionNode { PositionNode(.view) }

/// Creates a node for the normalized world-space position direction.
@MainActor
public func positionWorldDirection() -> PositionNode { PositionNode(.worldDirection) }

/// Creates a node for the normalized view-space position direction.
@MainActor
public func positionViewDirection() -> PositionNode { PositionNode(.viewDirection) }

/// Creates a node for the geometry normal attribute.
@MainActor
public func normalGeometry() -> NormalNode { NormalNode(.geometry) }

/// Creates a node for the local-space normal.
@MainActor
public func normalLocal() -> NormalNode { NormalNode(.local) }

/// Creates a node for the view-space normal.
@MainActor
public func normalView() -> NormalNode { NormalNode(.view) }

/// Creates a node for the world-space normal.
@MainActor
public func normalWorld() -> NormalNode { NormalNode(.world) }

/// Creates a node for the flat view-space normal derived from derivatives.
@MainActor
public func normalFlat() -> Node {
    positionView().dFdx().cross(positionView().dFdy()).normalize()
}

/// Creates a node that reports whether the fragment is front-facing.
@MainActor
public func frontFacing() -> FrontFacingNode {
    FrontFacingNode()
}

/// Creates a node for the camera world position.
@MainActor
public func cameraPosition() -> CameraNode { CameraNode(.position) }

/// Creates a node for the camera view matrix.
@MainActor
public func cameraViewMatrix() -> CameraNode { CameraNode(.viewMatrix) }

/// Creates a node for the camera projection matrix.
@MainActor
public func cameraProjectionMatrix() -> CameraNode { CameraNode(.projectionMatrix) }

/// Creates a node for the camera normal matrix.
@MainActor
public func cameraNormalMatrix() -> CameraNode { CameraNode(.normalMatrix) }

/// Creates a node for the model world matrix.
@MainActor
public func modelWorldMatrix() -> ModelNode { ModelNode(.worldMatrix) }

/// Creates a node for the model view matrix.
@MainActor
public func modelViewMatrix() -> ModelNode { ModelNode(.viewMatrix) }

/// Creates a node for the model normal matrix.
@MainActor
public func modelNormalMatrix() -> ModelNode { ModelNode(.normalMatrix) }

/// Creates a node for the model world position.
@MainActor
public func modelPosition() -> ModelNode { ModelNode(.position) }

/// Creates a node for the model direction.
@MainActor
public func modelDirection() -> ModelNode { ModelNode(.direction) }

/// Creates a node for the model scale.
@MainActor
public func modelScale() -> ModelNode { ModelNode(.scale) }

/// Creates a node for the model view position.
@MainActor
public func modelViewPosition() -> ModelNode { ModelNode(.viewPosition) }

/// Creates a node for the projection matrix.
@MainActor
public func projectionMatrix() -> CameraNode { CameraNode(.projectionMatrix) }

/// Creates a node for the view matrix.
@MainActor
public func viewMatrix() -> CameraNode { CameraNode(.viewMatrix) }

/// Creates a texture node sampling a texture with optional coordinates.
@MainActor
public func texture(_ texture: Texture, _ uvNode: Node? = nil) -> TextureNode {
    TextureNode(texture, uvNode: uvNode)
}

/// Creates a texture node without a texture value; assign one before rendering.
@MainActor
public func texture(_ uvNode: Node) -> TextureNode {
    TextureNode(nil, uvNode: uvNode)
}

/// Creates a sampler node for a texture.
@MainActor
public func sampler(_ texture: Texture) -> TextureNode {
    TextureNode(texture)
}

/// Returns a sampler node for an existing texture node.
@MainActor
public func sampler(_ node: TextureNode) -> TextureNode {
    node
}

/// Creates a varying node.
@MainActor
public func varying(_ node: Node, _ name: String = "") -> VaryingNode {
    VaryingNode(node, name: name)
}

/// Creates a property node.
@MainActor
public func property(_ type: String, _ name: String, _ placeholderNode: Node? = nil) -> PropertyNode {
    PropertyNode(nodeType: type, name: name, placeholderNode: placeholderNode)
}

/// Creates a varying property node.
@MainActor
public func varyingProperty(_ type: String, _ name: String, _ placeholderNode: Node? = nil) -> PropertyNode {
    PropertyNode(nodeType: type, name: name, varying: true, placeholderNode: placeholderNode)
}

/// Creates a structure type node.
@MainActor
public func structType(_ layout: [StructType.StructMember], _ name: String? = nil) -> StructTypeNode {
    StructTypeNode(layout, name: name)
}

/// Builds a structure value node.
@MainActor
public func structValue(_ type: StructTypeNode, _ values: [String: Node]) -> StructNode {
    StructNode(type, values: values)
}

/// Creates an output struct node.
@MainActor
public func outputStruct(_ members: Node...) -> OutputStructNode {
    OutputStructNode(members)
}

/// Creates a split node extracting vector components.
@MainActor
public func split(_ node: Node, _ components: String) -> SplitNode {
    SplitNode(node, components: components)
}

/// Converts a node to another type.
@MainActor
public func convert(_ node: Node, _ types: String) -> ConvertNode {
    ConvertNode(node, convertTo: types)
}

/// Adds a node to the evaluation graph for its side effects and returns it.
@MainActor
public func stack(_ node: Node) -> Node {
    node
}

/// Discards the current fragment.
@MainActor
public func discard() -> DiscardNode {
    DiscardNode()
}

// MARK: - Conditions, loops, and functions

/// Selects between two nodes based on a condition.
@MainActor
public func select(_ condition: Node, _ ifNode: Node, _ elseNode: Node? = nil) -> ConditionalNode {
    ConditionalNode(condition, ifNode, elseNode)
}

/// Selects between two nodes based on a condition.
@MainActor
public func cond(_ condition: Node, _ ifNode: Node, _ elseNode: Node? = nil) -> ConditionalNode {
    ConditionalNode(condition, ifNode, elseNode)
}

/// Creates an if statement node.
@MainActor
public func If(
    _ condition: Node,
    _ body: @escaping @MainActor (NodeBuilder) -> Void,
) -> IfNode {
    IfNode(condition, body)
}

/// Creates an if statement node with an else block.
@MainActor
public func If(
    _ condition: Node,
    _ body: @escaping @MainActor (NodeBuilder) -> Void,
    else elseBody: @escaping @MainActor (NodeBuilder) -> Void,
) -> IfNode {
    IfNode(condition, body, else: elseBody)
}

/// Creates a count-based loop node.
@MainActor
public func Loop(
    _ count: Int,
    _ body: @escaping @MainActor (Node, NodeBuilder) -> Void,
) -> LoopNode {
    LoopNode(count, body: body)
}

/// Creates a count-based loop node with a custom index name.
@MainActor
public func Loop(
    _ count: Int,
    name: String,
    _ body: @escaping @MainActor (Node, NodeBuilder) -> Void,
) -> LoopNode {
    LoopNode(count, name: name, body: body)
}

/// Creates a range-based loop node.
@MainActor
public func Loop(
    start: Int,
    end: Int,
    name: String = "i",
    _ body: @escaping @MainActor (Node, NodeBuilder) -> Void,
) -> LoopNode {
    LoopNode(start: start, end: end, name: name, body: body)
}

/// Creates a while-style loop node.
@MainActor
public func Loop(
    while condition: Node,
    _ body: @escaping @MainActor (NodeBuilder) -> Void,
) -> LoopNode {
    LoopNode(while: condition, body: body)
}

/// Creates a node function.
@MainActor
public func Fn(
    _ name: String,
    inputs: [(String, String)],
    returnType: String = "float",
    _ body: @escaping @MainActor ([Node], NodeBuilder) -> Node,
) -> FunctionNode {
    FunctionNode(name, inputs: inputs, returnType: returnType, body: body)
}

/// Creates a node function without inputs.
@MainActor
public func Fn(
    _ name: String,
    returnType: String = "float",
    _ body: @escaping @MainActor ([Node], NodeBuilder) -> Node,
) -> FunctionNode {
    FunctionNode(name: name, inputs: [], returnType: returnType, bodyBuilder: body)
}

/// Creates an automatically named node function.
@MainActor
public func Fn(
    inputs: [(String, String)],
    returnType: String = "float",
    _ body: @escaping @MainActor ([Node], NodeBuilder) -> Node,
) -> FunctionNode {
    let index = TSLFunctionCounter.next
    TSLFunctionCounter.next += 1
    return FunctionNode("fn\(index)", inputs: inputs, returnType: returnType, body: body)
}

/// Creates an automatically named node function without inputs.
@MainActor
public func Fn(
    returnType: String = "float",
    _ body: @escaping @MainActor ([Node], NodeBuilder) -> Node,
) -> FunctionNode {
    let index = TSLFunctionCounter.next
    TSLFunctionCounter.next += 1
    return FunctionNode(name: "fn\(index)", inputs: [], returnType: returnType, bodyBuilder: body)
}

@MainActor
enum TSLFunctionCounter {
    static var next = 0
}

// MARK: - Math functions

/// Returns the absolute value.
@MainActor
public func abs(_ node: Node) -> Node { MathNode(MathNode.abs, node) }

/// Returns the sign of a value.
@MainActor
public func sign(_ node: Node) -> Node { MathNode(MathNode.sign, node) }

/// Returns the floor of a value.
@MainActor
public func floor(_ node: Node) -> Node { MathNode(MathNode.floor, node) }

/// Returns the ceiling of a value.
@MainActor
public func ceil(_ node: Node) -> Node { MathNode(MathNode.ceil, node) }

/// Returns the fractional part of a value.
@MainActor
public func fract(_ node: Node) -> Node { MathNode(MathNode.fract, node) }

/// Returns the square root.
@MainActor
public func sqrt(_ node: Node) -> Node { MathNode(MathNode.sqrt, node) }

/// Returns the inverse square root.
@MainActor
public func inverseSqrt(_ node: Node) -> Node { MathNode(MathNode.inverseSqrt, node) }

/// Returns the sine.
@MainActor
public func sin(_ node: Node) -> Node { MathNode(MathNode.sin, node) }

/// Returns the cosine.
@MainActor
public func cos(_ node: Node) -> Node { MathNode(MathNode.cos, node) }

/// Returns the tangent.
@MainActor
public func tan(_ node: Node) -> Node { MathNode(MathNode.tan, node) }

/// Returns the arc sine.
@MainActor
public func asin(_ node: Node) -> Node { MathNode(MathNode.asin, node) }

/// Returns the arc cosine.
@MainActor
public func acos(_ node: Node) -> Node { MathNode(MathNode.acos, node) }

/// Returns the arc tangent.
@MainActor
public func atan(_ node: Node) -> Node { MathNode(MathNode.atan, node) }

/// Returns the two-argument arc tangent.
@MainActor
public func atan(_ y: Node, _ x: Node) -> Node { MathNode(MathNode.atan, y, x) }

/// Returns the hyperbolic sine.
@MainActor
public func sinh(_ node: Node) -> Node { MathNode(MathNode.sinh, node) }

/// Returns the hyperbolic cosine.
@MainActor
public func cosh(_ node: Node) -> Node { MathNode(MathNode.cosh, node) }

/// Returns the hyperbolic tangent.
@MainActor
public func tanh(_ node: Node) -> Node { MathNode(MathNode.tanh, node) }

/// Returns the inverse hyperbolic sine.
@MainActor
public func asinh(_ node: Node) -> Node { MathNode(MathNode.asinh, node) }

/// Returns the inverse hyperbolic cosine.
@MainActor
public func acosh(_ node: Node) -> Node { MathNode(MathNode.acosh, node) }

/// Returns the inverse hyperbolic tangent.
@MainActor
public func atanh(_ node: Node) -> Node { MathNode(MathNode.atanh, node) }

/// Returns the cube root with sign handling for negative values.
@MainActor
public func cbrt(_ node: Node) -> Node {
    mul(sign(node), pow(abs(node), float(1.0 / 3.0)))
}

/// Multiplies two nodes.
@MainActor
public func mul(_ a: Node, _ b: Node) -> Node { OperatorNode("*", a, b) }

/// Multiplies a node by a scalar.
@MainActor
public func mul(_ a: Node, _ b: CGFloat) -> Node { OperatorNode("*", a, float(b)) }

/// Multiplies a scalar by a node.
@MainActor
public func mul(_ a: CGFloat, _ b: Node) -> Node { OperatorNode("*", float(a), b) }

/// Returns the pre-mutation value of a variable node after incrementing it.
@MainActor
public func increment(_ node: Node) -> Node {
    IncrementNode(node, isIncrement: true, isPrefix: false)
}

/// Returns the post-mutation value of a variable node after incrementing it.
@MainActor
public func incrementBefore(_ node: Node) -> Node {
    IncrementNode(node, isIncrement: true, isPrefix: true)
}

/// Returns the pre-mutation value of a variable node after decrementing it.
@MainActor
public func decrement(_ node: Node) -> Node {
    IncrementNode(node, isIncrement: false, isPrefix: false)
}

/// Returns the post-mutation value of a variable node after decrementing it.
@MainActor
public func decrementBefore(_ node: Node) -> Node {
    IncrementNode(node, isIncrement: false, isPrefix: true)
}

/// Returns e raised to the power of the input.
@MainActor
public func exp(_ node: Node) -> Node { MathNode(MathNode.exp, node) }

/// Returns 2 raised to the power of the input.
@MainActor
public func exp2(_ node: Node) -> Node { MathNode(MathNode.exp2, node) }

/// Returns the natural logarithm.
@MainActor
public func log(_ node: Node) -> Node { MathNode(MathNode.log, node) }

/// Returns the base-2 logarithm.
@MainActor
public func log2(_ node: Node) -> Node { MathNode(MathNode.log2, node) }

/// Returns the rounded value.
@MainActor
public func round(_ node: Node) -> Node { MathNode(MathNode.round, node) }

/// Returns the truncated value.
@MainActor
public func trunc(_ node: Node) -> Node { MathNode(MathNode.trunc, node) }

/// Returns the reciprocal.
@MainActor
public func reciprocal(_ node: Node) -> Node { MathNode(MathNode.reciprocal, node) }

/// Returns one minus the value.
@MainActor
public func oneMinus(_ node: Node) -> Node { MathNode(MathNode.oneMinus, node) }

/// Returns the negated value.
@MainActor
public func negate(_ node: Node) -> Node { MathNode(MathNode.negate, node) }

/// Converts radians to degrees.
@MainActor
public func degrees(_ node: Node) -> Node { MathNode(MathNode.degrees, node) }

/// Converts degrees to radians.
@MainActor
public func radians(_ node: Node) -> Node { MathNode(MathNode.radians, node) }

/// Normalizes a vector.
@MainActor
public func normalize(_ node: Node) -> Node { MathNode(MathNode.normalize, node) }

/// Returns the vector length.
@MainActor
public func length(_ node: Node) -> Node { MathNode(MathNode.length, node) }

/// Returns the squared vector length.
@MainActor
public func lengthSq(_ node: Node) -> Node { MathNode(MathNode.dot, node, node) }

/// Returns the distance between two points.
@MainActor
public func distance(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.distance, a, b) }

/// Returns the dot product.
@MainActor
public func dot(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.dot, a, b) }

/// Returns the cross product.
@MainActor
public func cross(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.cross, a, b) }

/// Raises a value to a power.
@MainActor
public func pow(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.pow, a, b) }

/// Raises a value to a power.
@MainActor
public func pow(_ a: Node, _ b: CGFloat) -> Node { MathNode(MathNode.pow, a, float(b)) }

/// Returns a number raised to the power of two.
@MainActor
public func pow2(_ a: Node) -> Node { a.mul(a) }

/// Returns a number raised to the power of three.
@MainActor
public func pow3(_ a: Node) -> Node { a.mul(a).mul(a) }

/// Returns a number raised to the power of four.
@MainActor
public func pow4(_ a: Node) -> Node {
    let sq = a.mul(a)
    return sq.mul(sq)
}

/// Mixes two values by a factor.
@MainActor
public func mix(_ a: Node, _ b: Node, _ t: Node) -> Node { MathNode(MathNode.mix, a, b, t) }

/// Mixes two values by a scalar factor.
@MainActor
public func mix(_ a: Node, _ b: Node, _ t: CGFloat) -> Node { MathNode(MathNode.mix, a, b, float(t)) }

/// Clamps a value between bounds.
@MainActor
public func clamp(_ value: Node, _ low: Node, _ high: Node) -> Node {
    MathNode(MathNode.clamp, value, low, high)
}

/// Clamps a value between scalar bounds.
@MainActor
public func clamp(_ value: Node, _ low: CGFloat, _ high: CGFloat) -> Node {
    MathNode(MathNode.clamp, value, float(low), float(high))
}

/// Clamps a value to the unit range.
@MainActor
public func saturate(_ value: Node) -> Node {
    MathNode(MathNode.saturate, value)
}

/// Returns the lesser of two values.
@MainActor
public func min(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.min, a, b) }

/// Returns the lesser of a node and a scalar.
@MainActor
public func min(_ a: Node, _ b: CGFloat) -> Node { MathNode(MathNode.min, a, float(b)) }

/// Returns the greater of two values.
@MainActor
public func max(_ a: Node, _ b: Node) -> Node { MathNode(MathNode.max, a, b) }

/// Returns the greater of a node and a scalar.
@MainActor
public func max(_ a: Node, _ b: CGFloat) -> Node { MathNode(MathNode.max, a, float(b)) }

/// Steps between two values.
@MainActor
public func step(_ edge: Node, _ x: Node) -> Node { MathNode(MathNode.step, edge, x) }

/// Steps between a scalar edge and a value.
@MainActor
public func step(_ edge: CGFloat, _ x: Node) -> Node { MathNode(MathNode.step, float(edge), x) }

/// Returns a smooth Hermite interpolation between bounds.
@MainActor
public func smoothstep(_ low: Node, _ high: Node, _ x: Node) -> Node {
    MathNode(MathNode.smoothstep, low, high, x)
}

/// Reflects a vector about a normal.
@MainActor
public func reflect(_ incident: Node, _ normal: Node) -> Node {
    MathNode(MathNode.reflect, incident, normal)
}

/// Computes a refraction vector.
@MainActor
public func refract(_ incident: Node, _ normal: Node, _ eta: Node) -> Node {
    MathNode(MathNode.refract, incident, normal, eta)
}

/// Computes a refraction vector with a scalar ratio.
@MainActor
public func refract(_ incident: Node, _ normal: Node, _ eta: CGFloat) -> Node {
    MathNode(MathNode.refract, incident, normal, float(eta))
}

/// Returns the absolute difference between two values.
@MainActor
public func difference(_ a: Node, _ b: Node) -> Node {
    MathNode(MathNode.difference, a, b)
}

/// Tests whether all components are true.
@MainActor
public func all(_ node: Node) -> Node { MathNode(MathNode.all, node) }

/// Tests whether any component is true.
@MainActor
public func any(_ node: Node) -> Node { MathNode(MathNode.any, node) }

/// Returns the derivative in screen x.
@MainActor
public func dFdx(_ node: Node) -> Node { MathNode(MathNode.dFdx, node) }

/// Returns the derivative in screen y.
@MainActor
public func dFdy(_ node: Node) -> Node { MathNode(MathNode.dFdy, node) }

/// Returns the derivative width.
@MainActor
public func fwidth(_ node: Node) -> Node { MathNode(MathNode.fwidth, node) }

/// Transposes a matrix.
@MainActor
public func transpose(_ node: Node) -> Node { MathNode(MathNode.transpose, node) }

/// Returns the determinant of a matrix.
@MainActor
public func determinant(_ node: Node) -> Node { MathNode(MathNode.determinant, node) }

/// Returns the inverse of a matrix.
@MainActor
public func inverse(_ node: Node) -> Node { MathNode(MathNode.inverse, node) }

/// Faces a vector toward a reference.
@MainActor
public func faceForward(_ normal: Node, _ viewDir: Node, _ ref: Node) -> Node {
    MathNode(MathNode.faceForward, normal, viewDir, ref)
}

/// Transforms a direction by a matrix.
@MainActor
public func transformDirection(_ direction: Node, _ matrix: Node) -> Node {
    MathNode(MathNode.transformDirection, direction, matrix)
}

// MARK: - Node extension: operators and methods

@MainActor
extension Node {
    // MARK: Operators

    /// Adds another node.
    public func add(_ other: Node) -> Node { OperatorNode("+", self, other) }
    /// Adds a scalar.
    public func add(_ value: CGFloat) -> Node { add(float(value)) }
    /// Subtracts another node.
    public func sub(_ other: Node) -> Node { OperatorNode("-", self, other) }
    /// Subtracts a scalar.
    public func sub(_ value: CGFloat) -> Node { sub(float(value)) }
    /// Multiplies by another node.
    public func mul(_ other: Node) -> Node { OperatorNode("*", self, other) }
    /// Multiplies by a scalar.
    public func mul(_ value: CGFloat) -> Node { mul(float(value)) }
    /// Divides by another node.
    public func div(_ other: Node) -> Node { OperatorNode("/", self, other) }
    /// Divides by a scalar.
    public func div(_ value: CGFloat) -> Node { div(float(value)) }
    /// Computes the remainder with another node.
    public func mod(_ other: Node) -> Node { OperatorNode("%", self, other) }
    /// Computes the remainder with a scalar.
    public func mod(_ value: CGFloat) -> Node { mod(float(value)) }
    /// Negates the node.
    public func negate() -> Node { MathNode(MathNode.negate, self) }

    /// Tests equality.
    public func equal(_ other: Node) -> Node { OperatorNode("==", self, other) }
    /// Tests equality with a scalar.
    public func equal(_ value: CGFloat) -> Node { equal(float(value)) }
    /// Tests inequality.
    public func notEqual(_ other: Node) -> Node { OperatorNode("!=", self, other) }
    /// Tests inequality with a scalar.
    public func notEqual(_ value: CGFloat) -> Node { notEqual(float(value)) }
    /// Tests less-than.
    public func lessThan(_ other: Node) -> Node { OperatorNode("<", self, other) }
    /// Tests less-than with a scalar.
    public func lessThan(_ value: CGFloat) -> Node { lessThan(float(value)) }
    /// Tests greater-than.
    public func greaterThan(_ other: Node) -> Node { OperatorNode(">", self, other) }
    /// Tests greater-than with a scalar.
    public func greaterThan(_ value: CGFloat) -> Node { greaterThan(float(value)) }
    /// Tests less-than-or-equal.
    public func lessThanEqual(_ other: Node) -> Node { OperatorNode("<=", self, other) }
    /// Tests less-than-or-equal with a scalar.
    public func lessThanEqual(_ value: CGFloat) -> Node { lessThanEqual(float(value)) }
    /// Tests greater-than-or-equal.
    public func greaterThanEqual(_ other: Node) -> Node { OperatorNode(">=", self, other) }
    /// Tests greater-than-or-equal with a scalar.
    public func greaterThanEqual(_ value: CGFloat) -> Node { greaterThanEqual(float(value)) }
    /// Logical and.
    public func and(_ other: Node) -> Node { OperatorNode("&&", self, other) }
    /// Logical or.
    public func or(_ other: Node) -> Node { OperatorNode("||", self, other) }
    /// Logical not.
    public func not() -> Node { OperatorNode("!", self) }
    /// Logical exclusive-or.
    public func xor(_ other: Node) -> Node { OperatorNode("^^", self, other) }
    /// Bitwise and.
    public func bitAnd(_ other: Node) -> Node { OperatorNode("&", self, other) }
    /// Bitwise or.
    public func bitOr(_ other: Node) -> Node { OperatorNode("|", self, other) }
    /// Bitwise xor.
    public func bitXor(_ other: Node) -> Node { OperatorNode("^", self, other) }
    /// Bitwise not.
    public func bitNot() -> Node { OperatorNode("~", self) }
    /// Shifts left.
    public func shiftLeft(_ other: Node) -> Node { OperatorNode("<<", self, other) }
    /// Shifts right.
    public func shiftRight(_ other: Node) -> Node { OperatorNode(">>", self, other) }

    // MARK: Assignment

    /// Assigns a source node to this node.
    public func assign(_ source: Node) -> AssignNode { AssignNode(self, source) }
    /// Assigns a scalar to this node.
    public func assign(_ value: CGFloat) -> AssignNode { AssignNode(self, float(value)) }
    /// Adds and assigns a node.
    public func addAssign(_ other: Node) -> AssignNode { assign(add(other)) }
    /// Adds and assigns a scalar.
    public func addAssign(_ value: CGFloat) -> AssignNode { assign(add(value)) }
    /// Subtracts and assigns a node.
    public func subAssign(_ other: Node) -> AssignNode { assign(sub(other)) }
    /// Subtracts and assigns a scalar.
    public func subAssign(_ value: CGFloat) -> AssignNode { assign(sub(value)) }
    /// Multiplies and assigns a node.
    public func mulAssign(_ other: Node) -> AssignNode { assign(mul(other)) }
    /// Multiplies and assigns a scalar.
    public func mulAssign(_ value: CGFloat) -> AssignNode { assign(mul(value)) }
    /// Divides and assigns a node.
    public func divAssign(_ other: Node) -> AssignNode { assign(div(other)) }
    /// Divides and assigns a scalar.
    public func divAssign(_ value: CGFloat) -> AssignNode { assign(div(value)) }
    /// Modulo and assign.
    public func modAssign(_ other: Node) -> AssignNode { assign(mod(other)) }
    /// Modulo and assign.
    public func modAssign(_ value: CGFloat) -> AssignNode { assign(mod(value)) }

    // MARK: Math methods

    /// Returns the absolute value.
    public func abs() -> Node { MathNode(MathNode.abs, self) }
    /// Returns the sign.
    public func sign() -> Node { MathNode(MathNode.sign, self) }
    /// Returns the floor.
    public func floor() -> Node { MathNode(MathNode.floor, self) }
    /// Returns the ceiling.
    public func ceil() -> Node { MathNode(MathNode.ceil, self) }
    /// Returns the fractional part.
    public func fract() -> Node { MathNode(MathNode.fract, self) }
    /// Returns the square root.
    public func sqrt() -> Node { MathNode(MathNode.sqrt, self) }
    /// Returns the inverse square root.
    public func inverseSqrt() -> Node { MathNode(MathNode.inverseSqrt, self) }
    /// Returns the sine.
    public func sin() -> Node { MathNode(MathNode.sin, self) }
    /// Returns the cosine.
    public func cos() -> Node { MathNode(MathNode.cos, self) }
    /// Returns the tangent.
    public func tan() -> Node { MathNode(MathNode.tan, self) }
    /// Returns the arc sine.
    public func asin() -> Node { MathNode(MathNode.asin, self) }
    /// Returns the arc cosine.
    public func acos() -> Node { MathNode(MathNode.acos, self) }
    /// Returns the arc tangent.
    public func atan() -> Node { MathNode(MathNode.atan, self) }
    /// Returns the two-argument arc tangent.
    public func atan(_ other: Node) -> Node { MathNode(MathNode.atan, self, other) }
    /// Returns the hyperbolic sine.
    public func sinh() -> Node { MathNode(MathNode.sinh, self) }
    /// Returns the hyperbolic cosine.
    public func cosh() -> Node { MathNode(MathNode.cosh, self) }
    /// Returns the hyperbolic tangent.
    public func tanh() -> Node { MathNode(MathNode.tanh, self) }
    /// Returns the inverse hyperbolic sine.
    public func asinh() -> Node { MathNode(MathNode.asinh, self) }
    /// Returns the inverse hyperbolic cosine.
    public func acosh() -> Node { MathNode(MathNode.acosh, self) }
    /// Returns the inverse hyperbolic tangent.
    public func atanh() -> Node { MathNode(MathNode.atanh, self) }
    /// Returns the cube root.
    public func cbrt() -> Node { ThreeNodes.cbrt(self) }
    /// Increments a variable node and returns its pre-mutation value.
    public func increment() -> Node { ThreeNodes.increment(self) }
    /// Increments a variable node and returns its post-mutation value.
    public func incrementBefore() -> Node { ThreeNodes.incrementBefore(self) }
    /// Decrements a variable node and returns its pre-mutation value.
    public func decrement() -> Node { ThreeNodes.decrement(self) }
    /// Decrements a variable node and returns its post-mutation value.
    public func decrementBefore() -> Node { ThreeNodes.decrementBefore(self) }
    /// Returns e raised to the input power.
    public func exp() -> Node { MathNode(MathNode.exp, self) }
    /// Returns 2 raised to the input power.
    public func exp2() -> Node { MathNode(MathNode.exp2, self) }
    /// Returns the natural logarithm.
    public func log() -> Node { MathNode(MathNode.log, self) }
    /// Returns the base-2 logarithm.
    public func log2() -> Node { MathNode(MathNode.log2, self) }
    /// Returns the rounded value.
    public func round() -> Node { MathNode(MathNode.round, self) }
    /// Returns the truncated value.
    public func trunc() -> Node { MathNode(MathNode.trunc, self) }
    /// Returns the reciprocal.
    public func reciprocal() -> Node { MathNode(MathNode.reciprocal, self) }
    /// Returns one minus the value.
    public func oneMinus() -> Node { MathNode(MathNode.oneMinus, self) }
    /// Returns the degrees value.
    public func degrees() -> Node { MathNode(MathNode.degrees, self) }
    /// Returns the radians value.
    public func radians() -> Node { MathNode(MathNode.radians, self) }
    /// Normalizes the node.
    public func normalize() -> Node { MathNode(MathNode.normalize, self) }
    /// Returns the length.
    public func length() -> Node { MathNode(MathNode.length, self) }
    /// Returns the squared length.
    public func lengthSq() -> Node { dot(self) }
    /// Returns the distance to another node.
    public func distance(_ other: Node) -> Node { MathNode(MathNode.distance, self, other) }
    /// Returns the dot product.
    public func dot(_ other: Node) -> Node { MathNode(MathNode.dot, self, other) }
    /// Returns the cross product.
    public func cross(_ other: Node) -> Node { MathNode(MathNode.cross, self, other) }
    /// Raises to a power.
    public func pow(_ other: Node) -> Node { MathNode(MathNode.pow, self, other) }
    /// Raises to a scalar power.
    public func pow(_ value: CGFloat) -> Node { MathNode(MathNode.pow, self, float(value)) }
    /// Mixes with another node by a factor.
    public func mix(_ other: Node, _ t: Node) -> Node { MathNode(MathNode.mix, self, other, t) }
    /// Mixes with another node by a scalar factor.
    public func mix(_ other: Node, _ t: CGFloat) -> Node { MathNode(MathNode.mix, self, other, float(t)) }
    /// Clamps between two nodes.
    public func clamp(_ low: Node, _ high: Node) -> Node { MathNode(MathNode.clamp, self, low, high) }
    /// Clamps between scalar bounds.
    public func clamp(_ low: CGFloat, _ high: CGFloat) -> Node {
        MathNode(MathNode.clamp, self, float(low), float(high))
    }
    /// Clamps to the unit range.
    public func saturate() -> Node { MathNode(MathNode.saturate, self) }
    /// Returns the minimum with another node.
    public func min(_ other: Node) -> Node { MathNode(MathNode.min, self, other) }
    /// Returns the minimum with a scalar.
    public func min(_ value: CGFloat) -> Node { MathNode(MathNode.min, self, float(value)) }
    /// Returns the maximum with another node.
    public func max(_ other: Node) -> Node { MathNode(MathNode.max, self, other) }
    /// Returns the maximum with a scalar.
    public func max(_ value: CGFloat) -> Node { MathNode(MathNode.max, self, float(value)) }
    /// Steps by an edge.
    public func step(_ edge: Node) -> Node { MathNode(MathNode.step, edge, self) }
    /// Steps by a scalar edge.
    public func step(_ edge: CGFloat) -> Node { MathNode(MathNode.step, float(edge), self) }
    /// Smooth-steps between bounds.
    public func smoothstep(_ low: Node, _ high: Node) -> Node { MathNode(MathNode.smoothstep, low, high, self) }
    /// Reflects about a normal.
    public func reflect(_ normal: Node) -> Node { MathNode(MathNode.reflect, self, normal) }
    /// Refracts through a normal.
    public func refract(_ normal: Node, _ eta: Node) -> Node { MathNode(MathNode.refract, self, normal, eta) }
    /// Returns the absolute difference to another node.
    public func difference(_ other: Node) -> Node { MathNode(MathNode.difference, self, other) }
    /// Tests whether all components are true.
    public func all() -> Node { MathNode(MathNode.all, self) }
    /// Tests whether any component is true.
    public func any() -> Node { MathNode(MathNode.any, self) }
    /// Returns the screen-space x derivative.
    public func dFdx() -> Node { MathNode(MathNode.dFdx, self) }
    /// Returns the screen-space y derivative.
    public func dFdy() -> Node { MathNode(MathNode.dFdy, self) }
    /// Returns the derivative width.
    public func fwidth() -> Node { MathNode(MathNode.fwidth, self) }
    /// Transposes a matrix.
    public func transpose() -> Node { MathNode(MathNode.transpose, self) }
    /// Returns the matrix determinant.
    public func determinant() -> Node { MathNode(MathNode.determinant, self) }
    /// Returns the matrix inverse.
    public func inverse() -> Node { MathNode(MathNode.inverse, self) }
    /// Faces a direction.
    public func faceForward(_ viewDir: Node, _ ref: Node) -> Node {
        MathNode(MathNode.faceForward, self, viewDir, ref)
    }
    /// Transforms a direction by a matrix.
    public func transformDirection(_ matrix: Node) -> Node {
        MathNode(MathNode.transformDirection, self, matrix)
    }

    // MARK: Type conversions

    /// Converts to float.
    public func toFloat() -> Node { ConvertNode(self, convertTo: "float") }
    /// Converts to int.
    public func toInt() -> Node { ConvertNode(self, convertTo: "int") }
    /// Converts to unsigned int.
    public func toUint() -> Node { ConvertNode(self, convertTo: "uint") }
    /// Converts to bool.
    public func toBool() -> Node { ConvertNode(self, convertTo: "bool") }
    /// Converts to vec2.
    public func toVec2() -> Node { ConvertNode(self, convertTo: "vec2") }
    /// Converts to vec3.
    public func toVec3() -> Node { ConvertNode(self, convertTo: "vec3") }
    /// Converts to vec4.
    public func toVec4() -> Node { ConvertNode(self, convertTo: "vec4") }
    /// Converts to color.
    public func toColor() -> Node { ConvertNode(self, convertTo: "color") }

    // MARK: Variables and selections

    /// Declares a mutable variable holding this node.
    public func toVar(_ name: String? = nil) -> VarNode {
        VarNode(self, name: name, readOnly: false)
    }
    /// Declares a read-only variable holding this node.
    public func toConst(_ name: String? = nil) -> VarNode {
        VarNode(self, name: name, readOnly: true)
    }
    /// Interpolates this node between stages.
    public func toVarying(_ name: String = "") -> VaryingNode {
        VaryingNode(self, name: name)
    }
    /// Selects this value when the current node condition is true.
    public func select(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode {
        ConditionalNode(self, ifTrue, elseNode)
    }
    /// Alias for `select`.
    public func cond(_ ifTrue: Node, _ elseNode: Node? = nil) -> ConditionalNode {
        ConditionalNode(self, ifTrue, elseNode)
    }
    /// Extracts a swizzle from this node.
    public func split(_ components: String) -> SplitNode {
        SplitNode(self, components: components)
    }
    /// Returns a member node for a structure member name.
    public func get(_ member: String) -> MemberNode {
        MemberNode(self, member)
    }

    /// The x component.
    public var x: Node { SplitNode(self, components: "x") }
    /// The y component.
    public var y: Node { SplitNode(self, components: "y") }
    /// The z component.
    public var z: Node { SplitNode(self, components: "z") }
    /// The w component.
    public var w: Node { SplitNode(self, components: "w") }
    /// The red component.
    public var r: Node { SplitNode(self, components: "x") }
    /// The green component.
    public var g: Node { SplitNode(self, components: "y") }
    /// The blue component.
    public var b: Node { SplitNode(self, components: "z") }
    /// The alpha component.
    public var a: Node { SplitNode(self, components: "w") }
    /// The xy swizzle.
    public var xy: Node { SplitNode(self, components: "xy") }
    /// The xz swizzle.
    public var xz: Node { SplitNode(self, components: "xz") }
    /// The yz swizzle.
    public var yz: Node { SplitNode(self, components: "yz") }
    /// The xyz swizzle.
    public var xyz: Node { SplitNode(self, components: "xyz") }
    /// The rgb swizzle.
    public var rgb: Node { SplitNode(self, components: "xyz") }
    /// The rgba swizzle.
    public var rgba: Node { SplitNode(self, components: "xyzw") }
    /// The st swizzle.
    public var st: Node { SplitNode(self, components: "xy") }
}

/// Named TSL constants.
@MainActor
public enum TSL {
    /// The float constant pi.
    public static let PI = ConstNode(CGFloat.pi, nodeType: "float")
    /// The float constant two pi.
    public static let TWO_PI = ConstNode(CGFloat.pi * 2, nodeType: "float")
    /// The float constant half pi.
    public static let HALF_PI = ConstNode(CGFloat.pi * 0.5, nodeType: "float")
    /// The float epsilon constant.
    public static let EPSILON = ConstNode(CGFloat(1e-6), nodeType: "float")
    /// The float infinity constant.
    public static let INFINITY = ConstNode(CGFloat(1e6), nodeType: "float")
}
