---
title: "TempNode"
sidebar_label: "TempNode"
description: "Base class for nodes that generate a default value when nothing else is set."
---

```swift title="Declaration"
open class TempNode: Node
```

Base class for nodes that generate a default value when nothing else is set.

## Initializers

### init

```swift title="Declaration"
public override init(_ nodeType: String? = nil)
```

Creates a temporary node.

## Methods

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Nodes/InputNodes.swift` and module `ThreeNodes`.

