---
title: "NodeUniformLayout"
sidebar_label: "NodeUniformLayout"
description: "Layout of a generated Metal uniform structure."
---

```swift title="Declaration"
public struct NodeUniformLayout: Sendable, Equatable
```

Layout of a generated Metal uniform structure.

## Initializers

### init

```swift title="Declaration"
public init(types: [(name: String, type: String)])
```

Creates a layout from field specifications.

## Properties

### fields

```swift title="Declaration"
public let fields: [NodeUniformField]
```

The fields in declaration order.

### size

```swift title="Declaration"
public let size: Int
```

The total byte size including tail padding.

Defined in `Sources/ThreeNodes/Core/NodeBuilder.swift` and module `ThreeNodes`.

