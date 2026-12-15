---
title: "WebGLNodeValueNode"
sidebar_label: "WebGLNodeValueNode"
description: "A node value backed by an already-generated MSL snippet."
---

```swift title="Declaration"
public final class WebGLNodeValueNode: Node
```

A node value backed by an already-generated MSL snippet.

## Initializers

### init

```swift title="Declaration"
public init(_ snippet: String, nodeType: String = "vec4")
```

Creates a value node.

## Properties

### snippet

```swift title="Declaration"
public let snippet: String
```

The MSL expression.

### valueNodeType

```swift title="Declaration"
public let valueNodeType: String
```

The node type.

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

