---
title: "NodeBuilder"
sidebar_label: "NodeBuilder"
description: "Base node builder that lowers a node graph into Metal Shading Language."
---

```swift title="Declaration"
public final class NodeBuilder
```

Base node builder that lowers a node graph into Metal Shading Language.

## Initializers

### init

```swift title="Declaration"
public init(material: Material? = nil, geometry: BufferGeometry? = nil)
```

Creates a builder for a material and geometry.

## Properties

### material

```swift title="Declaration"
public var material: Material?
```

The material being built.

### geometry

```swift title="Declaration"
public var geometry: BufferGeometry?
```

The geometry being rendered, when available.

### object

```swift title="Declaration"
public var object: Object3D?
```

The object being rendered, when available.

### context

```swift title="Declaration"
public var context = WebGLNodeBuilderContext()
```

The builder context.

### shaderStage

```swift title="Declaration"
public private(set) var shaderStage: NodeShaderStage = .vertex
```

The shader stage currently being generated.

### buildStage

```swift title="Declaration"
public var buildStage: NodeBuildStage = .generate
```

The build stage marker.

### errors

```swift title="Declaration"
public private(set) var errors: [NodeError] = []
```

Compiler diagnostics recorded during generation.

### codeLines

```swift title="Declaration"
public var codeLines: [String]
```

Returns the current statement lines.

### hasColorAttribute

```swift title="Declaration"
public var hasColorAttribute: Bool
```

Whether the vertex input includes a color attribute.

### scene

```swift title="Declaration"
public var scene: Object3D?
```

The scene used by this build.

### camera

```swift title="Declaration"
public var camera: Object3D?
```

The camera used by this build.

### fogNode

```swift title="Declaration"
public var fogNode: Node?
```

The scene fog node used by this build.

### environmentNode

```swift title="Declaration"
public var environmentNode: Node?
```

The scene environment node used by this build.

### lightsNode

```swift title="Declaration"
public var lightsNode: Node?
```

The scene lights node used by this build.

### uniforms

```swift title="Declaration"
public var uniforms: WebGLNodeBuilderUniforms
```

Stage-separated uniform entries.

### uniformGroups

```swift title="Declaration"
public var uniformGroups: [String: WebGLNodeBuilderUniformGroup]
```

Uniform groups collected by key.

### updateNodes

```swift title="Declaration"
public var updateNodes: [Node]
```

Nodes updated when the material renders.

### updateBeforeNodes

```swift title="Declaration"
public var updateBeforeNodes: [Node]
```

Nodes updated before the material renders.

### bufferAttributes

```swift title="Declaration"
public var bufferAttributes: [WebGLNodeBufferAttribute]
```

Geometry attributes applied by the build.

### program

```swift title="Declaration"
public internal(set) var program: NodeShaderProgram?
```

The generated Metal program.

### programWrapper

```swift title="Declaration"
public var programWrapper: WebGLNodeProgram?
```

The native program wrapper for the generated program.

### outputNode

```swift title="Declaration"
public var outputNode: Node?
```

The generated material output node.

### metalSource

```swift title="Declaration"
public var metalSource: String
```

The complete Metal source. This alias keeps the Three.js builder property name.

### vertexShader

```swift title="Declaration"
public var vertexShader: String
```

The vertex-stage Metal source.

### fragmentShader

```swift title="Declaration"
public var fragmentShader: String
```

The fragment-stage Metal source.

## Methods

### mslType

```swift title="Declaration"
public func mslType(_ type: String) -> String?
```

Returns the MSL spelling of a node type.

### getTypeLength

```swift title="Declaration"
public func getTypeLength(_ type: String) -> Int
```

Returns the number of components of a type.

### isVector

```swift title="Declaration"
public func isVector(_ type: String) -> Bool
```

Whether a type is a vector or color.

### isMatrix

```swift title="Declaration"
public func isMatrix(_ type: String) -> Bool
```

Whether a type is a matrix.

### isScalar

```swift title="Declaration"
public func isScalar(_ type: String) -> Bool
```

Whether a type is a scalar.

### getComponentType

```swift title="Declaration"
public func getComponentType(_ type: String) -> String
```

Returns the scalar component type of a type.

### getVectorType

```swift title="Declaration"
public func getVectorType(_ type: String) -> String
```

Returns the vector form of a scalar or vector type.

### changeComponentType

```swift title="Declaration"
public func changeComponentType(_ type: String, _ componentType: String) -> String
```

Promotes a type to a requested component type.

### getElementType

```swift title="Declaration"
public func getElementType(_ type: String) -> String
```

Returns the element type of a vector or scalar type.

### format

```swift title="Declaration"
public func format(_ snippet: String, from: String, to: String?) -> String
```

Formats a snippet from its source type into an output type.

### floatLiteral

```swift title="Declaration"
public func floatLiteral(_ value: CGFloat) -> String
```

Formats a float literal suitable for MSL.

### generateConst

```swift title="Declaration"
public func generateConst(_ type: String) -> String
```

Generates a default constant for a type.

### generateConst (2)

```swift title="Declaration"
public func generateConst(_ type: String, _ value: Any?) -> String
```

Generates a typed constant literal.

### recordError

```swift title="Declaration"
public func recordError(_ message: String)
```

Records a compiler diagnostic.

### addLine

```swift title="Declaration"
public func addLine(_ code: String)
```

Appends a statement line to the current function body.

### hasGeometryAttribute

```swift title="Declaration"
public func hasGeometryAttribute(_ name: String) -> Bool
```

Checks whether the geometry provides a named attribute.

### builtinUniform

```swift title="Declaration"
public func builtinUniform(_ name: String, type: String) -> String
```

Registers a built-in uniform field and returns its access snippet.

### registerUniform

```swift title="Declaration"
public func registerUniform(_ node: UniformNode) -> String
```

Registers a uniform node and returns its field name.

### attributeSnippet

```swift title="Declaration"
public func attributeSnippet(_ name: String, type: String) -> String
```

Returns the attribute snippet for a named vertex attribute in the current stage.

### sanitizeIdentifier

```swift title="Declaration"
public func sanitizeIdentifier(_ name: String) -> String
```

Returns a sanitized identifier.

### declareVariable

```swift title="Declaration"
public func declareVariable(
    key: ObjectIdentifier,
    suggestedName: String?,
    type: String,
    readOnly: Bool,
    initial: String,
) -> String
```

Declares a variable once per generated scope and returns its name.

### declareTransientVariable

```swift title="Declaration"
public func declareTransientVariable(
    suggestedName: String?,
    type: String,
    readOnly: Bool,
    initial: String,
) -> String
```

Declares a temporary variable whose identity outlives the caller.

The builder retains an internal key object so transient nodes cannot reuse an
object identifier and collide with an earlier declaration.

### propertyName

```swift title="Declaration"
public func propertyName(_ name: String, type: String) -> String
```

Returns a stable property name for a named property.

### build

```swift title="Declaration"
public func build(_ node: Node, _ outputType: String? = nil) -> String
```

Builds a node snippet for the current stage.

### build (2)

```swift title="Declaration"
public func build() -> NodeShaderProgram?
```

Builds the current material into a Metal program.

### addNode

```swift title="Declaration"
public func addNode(_ node: Node)
```

Registers a node handled specially by the native builder.

### registerBufferAttribute

```swift title="Declaration"
public func registerBufferAttribute(_ node: BufferAttributeNode)
```

Registers a buffer attribute node for geometry updates.

### getUniformBufferName

```swift title="Declaration"
public func getUniformBufferName(_ uniform: WebGLNodeBuilderUniform, _ shaderStage: NodeShaderStage) -> String
```

Returns the generated uniform block name for a uniform entry.

Defined in `Sources/ThreeNodes/Core/NodeBuilder.swift` and module `ThreeNodes`.

