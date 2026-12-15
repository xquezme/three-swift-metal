---
title: "WireframeGeometry"
sidebar_label: "WireframeGeometry"
description: "A helper geometry that visualizes a source geometry as a wireframe."
---

```swift title="Declaration"
public final class WireframeGeometry: BufferGeometry
```

A helper geometry that visualizes a source geometry as a wireframe.

```js
const geometry = new THREE.SphereGeometry();
const wireframe = new THREE.WireframeGeometry( geometry );
const line = new THREE.LineSegments( wireframe );
scene.add( line );
```

```swift
let geometry = SphereGeometry()
let wireframe = WireframeGeometry(geometry)
wireframe.getAttribute("position")?.count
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
public init(geometry: BufferGeometry? = nil)
```

#### Properties

##### geometry

```swift title="Declaration"
public var geometry: BufferGeometry?
```

The source geometry.

## Initializers

### init

```swift title="Declaration"
public init(_ geometry: BufferGeometry? = nil)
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
public override func clone() -> WireframeGeometry
```

Defined in `Sources/ThreeGeometries/WireframeGeometry.swift` and module `ThreeGeometries`.

