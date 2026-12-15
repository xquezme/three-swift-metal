---
title: "DiscardNode"
sidebar_label: "DiscardNode"
description: "Discards the current fragment."
---

```swift title="Declaration"
public final class DiscardNode: Node
```

Discards the current fragment.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a discard node.

## Methods

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/MathNodes.swift` and module `ThreeNodes`.

