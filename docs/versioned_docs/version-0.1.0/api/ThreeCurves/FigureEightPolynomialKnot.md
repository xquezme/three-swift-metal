---
title: "FigureEightPolynomialKnot"
sidebar_label: "FigureEightPolynomialKnot"
description: "A figure-eight knot defined by a polynomial parameterization."
---

```swift title="Declaration"
open class FigureEightPolynomialKnot: Curve<Vector3>
```

A figure-eight knot defined by a polynomial parameterization.

```js
const curve = new FigureEightPolynomialKnot( 1 );
const points = curve.getPoints( 50 );
```

```swift
let curve = FigureEightPolynomialKnot(1)
let points = curve.getPoints(50)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ scale: Float = 1)
```

## Properties

### scale

```swift title="Declaration"
public var scale: Float
```

## Methods

### getPoint

```swift title="Declaration"
public override func getPoint(_ t: Float) -> Vector3
```

Defined in `Sources/ThreeCurves/CurveExtras.swift` and module `ThreeCurves`.

