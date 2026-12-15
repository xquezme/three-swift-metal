---
title: "TrefoilPolynomialKnot"
sidebar_label: "TrefoilPolynomialKnot"
description: "A trefoil knot defined by a polynomial parameterization."
---

```swift title="Declaration"
open class TrefoilPolynomialKnot: Curve<Vector3>
```

A trefoil knot defined by a polynomial parameterization.

```js
const curve = new TrefoilPolynomialKnot( 10 );
const points = curve.getPoints( 50 );
```

```swift
let curve = TrefoilPolynomialKnot(10)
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

