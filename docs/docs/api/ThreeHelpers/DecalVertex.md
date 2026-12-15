---
title: "DecalVertex"
sidebar_label: "DecalVertex"
description: "A vertex pair used while clipping decal geometry in projector space."
---

```swift title="Declaration"
public struct DecalVertex: Sendable, Equatable
```

A vertex pair used while clipping decal geometry in projector space.

```js
const decalVertex = new DecalVertex( position, normal );
```

```swift
let decalVertex = DecalVertex(position, normal)
```

## Properties

### position

```swift title="Declaration"
public var position: Vector3
```

The vertex position in projector space.

### normal

```swift title="Declaration"
public var normal: Vector3?
```

The vertex normal, or `nil` when the source geometry has no normals.

## Methods

### clone

```swift title="Declaration"
public func clone() -> DecalVertex
```

Returns a copy of this vertex.

Defined in `Sources/ThreeHelpers/Pipeline/DecalGeometry.swift` and module `ThreeHelpers`.

