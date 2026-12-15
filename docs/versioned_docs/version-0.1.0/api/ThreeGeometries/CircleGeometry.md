---
title: "CircleGeometry"
sidebar_label: "CircleGeometry"
description: "A circle geometry built from triangular segments around a central point."
---

```swift title="Declaration"
public final class CircleGeometry: BufferGeometry
```

A circle geometry built from triangular segments around a central point.

```js
const geometry = new THREE.CircleGeometry( 5, 32 );
const material = new THREE.MeshBasicMaterial( { color: 0xffff00 } );
const circle = new THREE.Mesh( geometry, material );
scene.add( circle );
```

```swift
let geometry = CircleGeometry(5, 32)
geometry.computeBoundingBox()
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
public init(radius: Float = 1, segments: Float = 32, thetaStart: Float = 0, thetaLength: Float = .pi * 2)
```

#### Properties

##### radius

```swift title="Declaration"
public var radius: Float
```

##### segments

```swift title="Declaration"
public var segments: Float
```

##### thetaStart

```swift title="Declaration"
public var thetaStart: Float
```

##### thetaLength

```swift title="Declaration"
public var thetaLength: Float
```

## Initializers

### init

```swift title="Declaration"
public init(_ radius: Float = 1, _ segments: Float = 32, _ thetaStart: Float = 0, _ thetaLength: Float = .pi * 2)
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
public override func clone() -> CircleGeometry
```

Defined in `Sources/ThreeGeometries/CircleGeometry.swift` and module `ThreeGeometries`.

