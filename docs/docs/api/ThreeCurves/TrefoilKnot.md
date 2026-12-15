---
title: "TrefoilKnot"
sidebar_label: "TrefoilKnot"
description: "A trefoil knot parameterized as a torus knot."
---

```swift title="Declaration"
open class TrefoilKnot: Curve<Vector3>
```

A trefoil knot parameterized as a torus knot.

```js
const curve = new TrefoilKnot( 10 );
const points = curve.getPoints( 50 );
```

```swift
let curve = TrefoilKnot(10)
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

