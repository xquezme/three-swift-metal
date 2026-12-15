---
title: "NodeMaterial"
sidebar_label: "NodeMaterial"
description: "A material whose shading is authored as a node graph."
---

```swift title="Declaration"
open class NodeMaterial: Material
```

A material whose shading is authored as a node graph.

The node graph is lowered to Metal Shading Language by `NodeBuilder` at render time.

```js
const material = new THREE.NodeMaterial();
material.colorNode = THREE.color( 0xff0000 );
```

```swift
let material = NodeMaterial()
material.colorNode = color(0xff0000)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

Creates a node material with default values.

### init (2)

```swift title="Declaration"
public convenience init(colorNode: Node? = nil, opacityNode: Node? = nil)
```

Creates a node material with default values.

## Properties

### isNodeMaterial

```swift title="Declaration"
public var isNodeMaterial: Bool
```

Whether this material is a node material.

### fog

```swift title="Declaration"
public var fog: Bool = true
```

Whether the material is affected by fog. Fog blending is not applied to node materials yet.

### lights

```swift title="Declaration"
public var lights: Bool = false
```

Whether the material is affected by lights.

### colorNode

```swift title="Declaration"
public var colorNode: Node?
```

The node providing the diffuse color. When `nil`, `color` and `map` are used.

### opacityNode

```swift title="Declaration"
public var opacityNode: Node?
```

The node providing the opacity. When `nil`, `opacity` is used.

### normalNode

```swift title="Declaration"
public var normalNode: Node?
```

The node providing the surface normal.

### positionNode

```swift title="Declaration"
public var positionNode: Node?
```

The node overriding the local vertex position.

### fragmentNode

```swift title="Declaration"
public var fragmentNode: Node?
```

The node replacing the complete fragment output as a vec4.

### vertexNode

```swift title="Declaration"
public var vertexNode: Node?
```

The node replacing the clip-space vertex position as a vec4.

### contextNode

```swift title="Declaration"
public var contextNode: ContextNode?
```

An optional context node applied to the material graph.

### alphaTestNode

```swift title="Declaration"
public var alphaTestNode: Node?
```

The node overriding alpha testing threshold.

### maskNode

```swift title="Declaration"
public var maskNode: Node?
```

The node overriding the fragment mask.

### aoNode

```swift title="Declaration"
public var aoNode: Node?
```

The node overriding ambient occlusion.

### color

```swift title="Declaration"
public var color: Color = Color(0xffffff)
```

The default diffuse color used when `colorNode` is `nil`.

### map

```swift title="Declaration"
public var map: Texture?
```

The default color map used when `colorNode` is `nil`.

### latestBuilder

```swift title="Declaration"
public var latestBuilder: NodeBuilder?
```

The most recent node builder created for this material.

### _latestBuilder

```swift title="Declaration"
public var _latestBuilder: NodeBuilder?
```

Three.js-compatible alias for `latestBuilder`.

### uniformsGroups

```swift title="Declaration"
public var uniformsGroups: [UniformsGroup]
```

Uniforms groups created for the active node program.

## Methods

### customProgramCacheKey

```swift title="Declaration"
open override func customProgramCacheKey() -> String
```

Returns a cache key derived from the node graph structure.

### setup

```swift title="Declaration"
open func setup(_ builder: NodeBuilder)
```

Prepares the node material with the given builder.

### build

```swift title="Declaration"
open func build(_ builder: NodeBuilder)
```

Builds the node material with the given builder.

### buildShaderProgram

```swift title="Declaration"
public func buildShaderProgram(geometry: BufferGeometry? = nil) throws -> NodeShaderProgram
```

Builds the Metal shader program for this material.

- Parameter geometry: The geometry that will be rendered, used to detect vertex attributes.
- Returns: The generated shader program, uniform layout, and texture bindings.
- Throws: The first `NodeError` recorded while generating shader code.

Defined in `Sources/ThreeNodes/Materials/NodeMaterial.swift` and module `ThreeNodes`.

