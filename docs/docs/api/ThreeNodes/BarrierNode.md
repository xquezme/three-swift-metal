---
title: "BarrierNode"
sidebar_label: "BarrierNode"
description: "Represents a compute control barrier."
---

```swift title="Declaration"
public final class BarrierNode: Node
```

Represents a compute control barrier.

```js
workgroupBarrier();
```

```swift
_ = builder.build(workgroupBarrier(), "void")
```

## Initializers

### init

```swift title="Declaration"
public init(_ scope: String)
```

Creates a barrier node for a scope.

## Properties

### scope

```swift title="Declaration"
public let scope: String
```

The barrier scope: `workgroup`, `storage`, or `texture`.

### isBarrierNode

```swift title="Declaration"
public var isBarrierNode: Bool
```

Whether this object is a barrier node.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

