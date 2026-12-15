---
title: "TorusKnot"
sidebar_label: "TorusKnot"
description: "A (3, 4) torus knot curve."
---

```swift title="Declaration"
open class TorusKnot: Curve<Vector3>
```

A (3, 4) torus knot curve.

```js
const curve = new TorusKnot( 10 );
const points = curve.getPoints( 50 );
```

```swift
let curve = TorusKnot(10)
let points = curve.getPoints(50)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ scale: CGFloat = 10)
```

## Properties

### scale

```swift title="Declaration"
public var scale: CGFloat
```

## Methods

### getPoint

```swift title="Declaration"
public override func getPoint(_ t: CGFloat) -> Vector3
```

Defined in `Sources/ThreeCurves/Core/CurveExtras.swift` and module `ThreeCurves`.

