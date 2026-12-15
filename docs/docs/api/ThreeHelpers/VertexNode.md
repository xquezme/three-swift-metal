---
title: "VertexNode"
sidebar_label: "VertexNode"
description: "A vertex node in a convex hull doubly linked list."
---

```swift title="Declaration"
public final class VertexNode
```

A vertex node in a convex hull doubly linked list.

## Initializers

### init

```swift title="Declaration"
public init(point: Vector3 = Vector3(0, 0, 0))
```

## Properties

### point

```swift title="Declaration"
public var point: Vector3
```

### prev

```swift title="Declaration"
public var prev: VertexNode?
```

### next

```swift title="Declaration"
public var next: VertexNode?
```

### face

```swift title="Declaration"
public var face: Face?
```

Defined in `Sources/ThreeHelpers/Pipeline/ConvexHullTypes.swift` and module `ThreeHelpers`.

