---
title: "WorkgroupInfoElementNode"
sidebar_label: "WorkgroupInfoElementNode"
description: "Accesses one element of a workgroup array node."
---

```swift title="Declaration"
public final class WorkgroupInfoElementNode: ArrayElementNode
```

Accesses one element of a workgroup array node.

```js
const value = shared.element( invocationLocalIndex );
```

```swift
let value = shared.element(invocationLocalIndex)
```

## Properties

### workgroupInfoNode

```swift title="Declaration"
public var workgroupInfoNode: WorkgroupInfoNode
```

The workgroup array node.

### isWorkgroupInfoElementNode

```swift title="Declaration"
public var isWorkgroupInfoElementNode: Bool
```

Whether this object is a workgroup info element node.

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

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

