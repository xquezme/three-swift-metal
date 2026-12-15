---
title: "HeartCurve"
sidebar_label: "HeartCurve"
description: "A parametric heart curve."
---

```swift title="Declaration"
open class HeartCurve: Curve<Vector3>
```

A parametric heart curve.

```js
const curve = new HeartCurve( 5 );
const points = curve.getPoints( 50 );
```

```swift
let curve = HeartCurve(5)
let points = curve.getPoints(50)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ scale: CGFloat = 5)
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

