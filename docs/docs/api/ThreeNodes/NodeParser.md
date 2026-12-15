---
title: "NodeParser"
sidebar_label: "NodeParser"
description: "Parses node function source into a NodeFunction."
---

```swift title="Declaration"
open class NodeParser
```

Parses node function source into a `NodeFunction`.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a parser.

## Methods

### parseFunction

```swift title="Declaration"
open func parseFunction(_ source: String) throws -> NodeFunction
```

Parses the source into a node function.

Defined in `Sources/ThreeNodes/Core/NodeCore.swift` and module `ThreeNodes`.

