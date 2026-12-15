---
title: "OutputStructNode"
sidebar_label: "OutputStructNode"
description: "Packs multiple fragment outputs into an output structure."
---

```swift title="Declaration"
public final class OutputStructNode: Node
```

Packs multiple fragment outputs into an output structure.

## Initializers

### init

```swift title="Declaration"
public init(_ members: [Node])
```

Creates an output struct node.

### init (2)

```swift title="Declaration"
public convenience init(_ members: Node...)
```

Creates an output struct node with variadic members.

## Properties

### members

```swift title="Declaration"
public let members: [Node]
```

The output member nodes.

### isOutputStructNode

```swift title="Declaration"
public var isOutputStructNode: Bool
```

Whether this object is an output struct node.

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

