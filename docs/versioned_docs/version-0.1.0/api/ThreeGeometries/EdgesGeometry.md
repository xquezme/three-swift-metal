---
title: "EdgesGeometry"
sidebar_label: "EdgesGeometry"
description: "A helper geometry that contains the edges of a source geometry."
---

```swift title="Declaration"
public final class EdgesGeometry: BufferGeometry
```

A helper geometry that contains the edges of a source geometry.

```js
const geometry = new THREE.BoxGeometry();
const edges = new THREE.EdgesGeometry( geometry );
const line = new THREE.LineSegments( edges );
scene.add( line );
```

```swift
let geometry = BoxGeometry()
let edges = EdgesGeometry(geometry)
edges.getAttribute("position")?.count
```

Serialization of this geometry is not supported.

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters
```

The constructor parameters used to generate the geometry.

#### Initializers

##### init

```swift title="Declaration"
public init(geometry: BufferGeometry? = nil, thresholdAngle: Float = 1)
```

#### Properties

##### geometry

```swift title="Declaration"
public var geometry: BufferGeometry?
```

The source geometry.

##### thresholdAngle

```swift title="Declaration"
public var thresholdAngle: Float
```

The minimum angle in degrees between adjoining face normals.

## Initializers

### init

```swift title="Declaration"
public init(_ geometry: BufferGeometry? = nil, _ thresholdAngle: Float = 1)
```

## Properties

### parameters

```swift title="Declaration"
public var parameters: Parameters
```

The constructor parameters used to generate the geometry.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: BufferGeometry) -> Self
```

### clone

```swift title="Declaration"
public override func clone() -> EdgesGeometry
```

Defined in `Sources/ThreeGeometries/EdgesGeometry.swift` and module `ThreeGeometries`.

