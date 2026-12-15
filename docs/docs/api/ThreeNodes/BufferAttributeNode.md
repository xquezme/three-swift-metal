---
title: "BufferAttributeNode"
sidebar_label: "BufferAttributeNode"
description: "A vertex attribute node that supplies geometry attribute data during a node build."
---

```swift title="Declaration"
public final class BufferAttributeNode: Node
```

A vertex attribute node that supplies geometry attribute data during a node build.

```js
const node = bufferAttribute( new THREE.Float32BufferAttribute( colors, 4 ) );
```

```swift
let node = BufferAttributeNode("color", attribute: Float32BufferAttribute([1, 1, 1, 1], 4))
```

## Initializers

### init

```swift title="Declaration"
public init(_ attributeName: String, attribute: any GeometryAttribute, nodeType: String? = nil)
```

Creates a buffer attribute node.

## Properties

### attributeName

```swift title="Declaration"
public let attributeName: String
```

The geometry attribute name.

### attribute

```swift title="Declaration"
public let attribute: any GeometryAttribute
```

The attribute data.

### attributeNodeType

```swift title="Declaration"
public let attributeNodeType: String?
```

The optional explicit node type.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

