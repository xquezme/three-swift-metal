---
title: "SubBuildNode"
sidebar_label: "SubBuildNode"
description: "Names a sub-build region for debugging and caching boundaries."
---

```swift title="Declaration"
public final class SubBuildNode: Node
```

Names a sub-build region for debugging and caching boundaries.

## Initializers

### init

```swift title="Declaration"
public init(_ node: Node, name: String, nodeType: String? = nil)
```

Creates a sub-build node.

## Properties

### node

```swift title="Declaration"
public let node: Node
```

The wrapped node.

### subBuildName

```swift title="Declaration"
public let subBuildName: String
```

The sub-build name.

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

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

