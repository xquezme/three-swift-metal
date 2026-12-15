---
title: "CylinderGeometry"
sidebar_label: "CylinderGeometry"
description: "A geometry for a cylinder."
---

```swift title="Declaration"
open class CylinderGeometry: BufferGeometry
```

A geometry for a cylinder.

```js
const geometry = new THREE.CylinderGeometry( 5, 5, 20, 32 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const cylinder = new THREE.Mesh( geometry, material );
scene.add( cylinder );
```

```swift
let geometry = CylinderGeometry(5, 5, 20, 32)
geometry.computeBoundingBox()
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

The constructor parameters used to generate the geometry.

#### Properties

##### radiusTop

```swift title="Declaration"
public var radiusTop: CGFloat
```

##### radiusBottom

```swift title="Declaration"
public var radiusBottom: CGFloat
```

##### height

```swift title="Declaration"
public var height: CGFloat
```

##### radialSegments

```swift title="Declaration"
public var radialSegments: CGFloat
```

##### heightSegments

```swift title="Declaration"
public var heightSegments: CGFloat
```

##### openEnded

```swift title="Declaration"
public var openEnded: Bool
```

##### thetaStart

```swift title="Declaration"
public var thetaStart: CGFloat
```

##### thetaLength

```swift title="Declaration"
public var thetaLength: CGFloat
```

##### radius

```swift title="Declaration"
public var radius: CGFloat
```

The top radius, or the base radius for a cone.

## Initializers

### init

```swift title="Declaration"
public init(
    _ radiusTop: CGFloat = 1,
    _ radiusBottom: CGFloat = 1,
    _ height: CGFloat = 1,
    _ radialSegments: CGFloat = 32,
    _ heightSegments: CGFloat = 1,
    _ openEnded: Bool = false,
    _ thetaStart: CGFloat = 0,
    _ thetaLength: CGFloat = .pi * 2,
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
public override func clone() -> CylinderGeometry
```

Defined in `Sources/ThreeGeometries/Primitives/CylinderGeometry.swift` and module `ThreeGeometries`.

