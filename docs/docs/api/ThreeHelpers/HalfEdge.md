---
title: "HalfEdge"
sidebar_label: "HalfEdge"
description: "A directed half-edge linking a vertex to its face."
---

```swift title="Declaration"
public final class HalfEdge
```

A directed half-edge linking a vertex to its face.

## Initializers

### init

```swift title="Declaration"
public init(vertex: VertexNode, face: Face)
```

## Properties

### vertex

```swift title="Declaration"
public var vertex: VertexNode
```

### prev

```swift title="Declaration"
public var prev: HalfEdge?
```

### next

```swift title="Declaration"
public var next: HalfEdge?
```

### twin

```swift title="Declaration"
public var twin: HalfEdge?
```

### face

```swift title="Declaration"
public var face: Face
```

## Methods

### head

```swift title="Declaration"
public func head() -> VertexNode
```

Returns the destination vertex.

### tail

```swift title="Declaration"
public func tail() -> VertexNode?
```

Returns the origin vertex, or `nil` for an unlinked edge.

### length

```swift title="Declaration"
public func length() -> CGFloat
```

Returns the straight-line edge length, or `-1` when unlinked.

### lengthSquared

```swift title="Declaration"
public func lengthSquared() -> CGFloat
```

Returns the squared straight-line edge length, or `-1` when unlinked.

### setTwin

```swift title="Declaration"
public func setTwin(_ edge: HalfEdge) -> HalfEdge
```

Links this edge and the given edge as twins.

Defined in `Sources/ThreeHelpers/Pipeline/ConvexHullTypes.swift` and module `ThreeHelpers`.

