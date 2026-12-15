---
title: "Wireframe"
sidebar_label: "Wireframe"
description: "A fat wireframe mesh generated from a source geometry."
---

```swift title="Declaration"
public final class Wireframe: LineSegments2
```

A fat wireframe mesh generated from a source geometry.

```js
const wireframe = new Wireframe( geometry );
```

```swift
let wireframe = Wireframe(geometry: geometry)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public override init(geometry: BufferGeometry, material: LineMaterial = LineMaterial())
```

Creates a wireframe from an arbitrary mesh geometry.

## Properties

### isWireframe

```swift title="Declaration"
public let isWireframe: Bool = true
```

Whether this object is a fat wireframe.

Defined in `Sources/ThreeHelpers/Geometry/FatLineObjects.swift` and module `ThreeHelpers`.

