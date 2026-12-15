---
title: "NodeMaterialInstance"
sidebar_label: "NodeMaterialInstance"
description: "A material instance that reuses the shader of a node material with its own properties."
---

```swift title="Declaration"
public final class NodeMaterialInstance: Material
```

A material instance that reuses the shader of a node material with its own properties.

All instances created from the same node material share one shader build. Instance values
are stored on the instance and read in the shared node graph with `materialReference`.
Node properties are read-only and always read from the node material.

## Initializers

### init

```swift title="Declaration"
public required init(nodeMaterial: NodeMaterial)
```

Creates an instance from a node material.

### init (2)

```swift title="Declaration"
public convenience init(_ nodeMaterial: NodeMaterial)
```

Creates an instance from a node material.

### init (3)

```swift title="Declaration"
public convenience init(_ material: Material) throws
```

Creates an instance from a material, validating that it is a node material.

### init (4)

```swift title="Declaration"
public convenience init(_ material: Material?) throws
```

Creates an instance from an optional material, validating that it is a node material.

Pass `nil` to model `new NodeMaterialInstance()` in Three.js. Swift cannot make the
required no-argument initializer throw, so this overload provides the throwing path.

- Parameter material: The source material, or `nil`.
- Throws: `NodeMaterialInstanceError.requiresNodeMaterial` when the material is `nil`
  or is not a node material.

### init (5)

```swift title="Declaration"
public required convenience init()
```

## Properties

### nodeMaterial

```swift title="Declaration"
public let nodeMaterial: NodeMaterial
```

The node material that defines the shared shader.

### isNodeMaterialInstance

```swift title="Declaration"
public var isNodeMaterialInstance: Bool
```

Whether this material is a node material instance.

### isNodeMaterial

```swift title="Declaration"
public var isNodeMaterial: Bool
```

Whether this material is a node material.

Node material instances delegate their shader to the node material and report `true`,
matching the copied flag on the Three.js instance.

### colorNode

```swift title="Declaration"
public var colorNode: Node?
```

Reads a node property from the node material.

### opacityNode

```swift title="Declaration"
public var opacityNode: Node?
```

Reads the opacity node property from the node material.

### normalNode

```swift title="Declaration"
public var normalNode: Node?
```

Reads the normal node property from the node material.

### positionNode

```swift title="Declaration"
public var positionNode: Node?
```

Reads the position node property from the node material.

### fragmentNode

```swift title="Declaration"
public var fragmentNode: Node?
```

Reads the fragment node property from the node material.

### vertexNode

```swift title="Declaration"
public var vertexNode: Node?
```

Reads the vertex node property from the node material.

### contextNode

```swift title="Declaration"
public var contextNode: ContextNode?
```

Reads the context node property from the node material.

### alphaTestNode

```swift title="Declaration"
public var alphaTestNode: Node?
```

Reads the alpha test node property from the node material.

### maskNode

```swift title="Declaration"
public var maskNode: Node?
```

Reads the mask node property from the node material.

### aoNode

```swift title="Declaration"
public var aoNode: Node?
```

Reads the ambient occlusion node property from the node material.

### version

```swift title="Declaration"
public override var version: Int
```

The version of the shared node material.

## Methods

### create

```swift title="Declaration"
public static func create(_ material: Material? = nil) throws -> NodeMaterialInstance
```

Creates an instance from an optional material, validating that it is a node material.

Omit the argument or pass `nil` to model `new NodeMaterialInstance()` in Three.js.
Swift cannot make the required no-argument initializer throw, so this factory
provides the throwing path.

- Parameter material: The source material, or `nil`.
- Returns: A node material instance.
- Throws: `NodeMaterialInstanceError.requiresNodeMaterial` when the material is `nil`
  or is not a node material.

### customProgramCacheKey

```swift title="Declaration"
public override func customProgramCacheKey() -> String
```

Returns the cache key of the shared node material shader.

### build

```swift title="Declaration"
public func build(_ builder: NodeBuilder)
```

Builds the shared shader with this instance as the builder material.

### buildShaderProgram

```swift title="Declaration"
public func buildShaderProgram(geometry: BufferGeometry? = nil) throws -> NodeShaderProgram
```

Builds the Metal shader program while keeping this instance as the builder material.

### instanceValue

```swift title="Declaration"
public func instanceValue(for name: String) -> Any?
```

Returns an instance-local value used by `MaterialReferenceNode`.

### copy

```swift title="Declaration"
public override func copy(_ source: Material) -> Self
```

Copies the values of the given material instance to this instance.

### clone

```swift title="Declaration"
public override func clone() -> Self
```

Returns a new node material instance that shares the same node material.

## Subscripts

### subscript

```swift title="Declaration"
public subscript(dynamicMember member: String) -> Any?
```

Reads or writes an instance-local value by property name.

Defined in `Sources/ThreeNodes/Materials/NodeMaterialInstance.swift` and module `ThreeNodes`.

