---
title: "WebGLNodeOutputNode"
sidebar_label: "WebGLNodeOutputNode"
description: "A node that applies tone mapping and output color-space conversion in native MSL."
---

```swift title="Declaration"
public final class WebGLNodeOutputNode: Node
```

A node that applies tone mapping and output color-space conversion in native MSL.

```js
outputNode = outputNode.toneMapping( toneMapping );
outputNode = workingToColorSpace( outputNode, outputColorSpace );
```

```swift
let output = WebGLNodeOutputNode(node: node, toneMapping: "acesFilmic", outputColorSpace: "srgb")
```

## Initializers

### init

```swift title="Declaration"
public init(node: Node, toneMapping: String, outputColorSpace: String, exposure: CGFloat = 1)
```

Creates an output node.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The wrapped color node.

### toneMapping

```swift title="Declaration"
public let toneMapping: String
```

The tone mapping operator name.

### outputColorSpace

```swift title="Declaration"
public let outputColorSpace: String
```

The output color space name.

### exposure

```swift title="Declaration"
public let exposure: CGFloat
```

The exposure multiplier.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### customCacheKey

```swift title="Declaration"
override public func customCacheKey() -> Int
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

