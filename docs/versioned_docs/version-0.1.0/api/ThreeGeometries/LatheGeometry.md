---
title: "LatheGeometry"
sidebar_label: "LatheGeometry"
description: "Creates meshes with axial symmetry like vases. The lathe rotates around the Y axis."
---

```swift title="Declaration"
public final class LatheGeometry: BufferGeometry
```

Creates meshes with axial symmetry like vases. The lathe rotates around the Y axis.

```js
const points = [];
for ( let i = 0; i < 10; i ++ ) {
	points.push( new THREE.Vector2( Math.sin( i * 0.2 ) * 10 + 5, ( i - 5 ) * 2 ) );
}
const geometry = new THREE.LatheGeometry( points );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const lathe = new THREE.Mesh( geometry, material );
scene.add( lathe );
```

```swift
var points: [Vector2] = []
for i in 0..<10 {
    points.append(Vector2(sin(Float(i) * 0.2) * 10 + 5, Float(i - 5) * 2))
}
let geometry = LatheGeometry(points)
geometry.computeBoundingSphere()
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

The constructor parameters used to generate the geometry.

#### Initializers

##### init

```swift title="Declaration"
public init(
    points: [Vector2] = [
        Vector2(0, -0.5),
        Vector2(0.5, 0),
        Vector2(0, 0.5),
    ],
    segments: Float = 12,
    phiStart: Float = 0,
    phiLength: Float = .pi * 2
)
```

#### Properties

##### points

```swift title="Declaration"
public var points: [Vector2]
```

##### segments

```swift title="Declaration"
public var segments: Float
```

##### phiStart

```swift title="Declaration"
public var phiStart: Float
```

##### phiLength

```swift title="Declaration"
public var phiLength: Float
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ points: [Vector2] = [
        Vector2(0, -0.5),
        Vector2(0.5, 0),
        Vector2(0, 0.5),
    ],
    _ segments: Float = 12,
    _ phiStart: Float = 0,
    _ phiLength: Float = .pi * 2
)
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
public override func clone() -> LatheGeometry
```

Defined in `Sources/ThreeGeometries/LatheGeometry.swift` and module `ThreeGeometries`.

