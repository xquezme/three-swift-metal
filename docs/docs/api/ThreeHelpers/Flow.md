---
title: "Flow"
sidebar_label: "Flow"
description: "Moves a cloned object along one or more spline curves."
---

```swift title="Declaration"
open class Flow
```

Moves a cloned object along one or more spline curves.

```js
const flow = new Flow( mesh, 2 );
flow.updateCurve( 0, curve );
flow.moveAlongCurve( 0.5 );
```

```swift
let flow = Flow(mesh: mesh, numberOfCurves: 2)
flow.updateCurve(0, curve: curve)
flow.moveAlongCurve(0.5)
```

## Initializers

### init

```swift title="Declaration"
public init(mesh: Object3D, numberOfCurves: Int = 1)
```

## Properties

### object3D

```swift title="Declaration"
public var object3D: Object3D
```

### curveArray

```swift title="Declaration"
public var curveArray: [Curve<Vector3>?]
```

### curveLengthArray

```swift title="Declaration"
public var curveLengthArray: [CGFloat]
```

### splineTexture

```swift title="Declaration"
public var splineTexture: DataTexture?
```

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

### numberOfCurves

```swift title="Declaration"
public var numberOfCurves: Int
```

## Methods

### updateCurve

```swift title="Declaration"
public func updateCurve(_ index: Int, curve: Curve<Vector3>)
```

Stores a curve at the given index and updates its length.

### moveAlongCurve

```swift title="Declaration"
public func moveAlongCurve(_ amount: CGFloat)
```

Advances the path offset for all flows.

Defined in `Sources/ThreeHelpers/Effects/CurveModifier.swift` and module `ThreeHelpers`.

