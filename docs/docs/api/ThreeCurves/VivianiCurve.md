---
title: "VivianiCurve"
sidebar_label: "VivianiCurve"
description: "A Viviani curve on a sphere."
---

```swift title="Declaration"
open class VivianiCurve: Curve<Vector3>
```

A Viviani curve on a sphere.

```js
const curve = new VivianiCurve( 70 );
const points = curve.getPoints( 50 );
```

```swift
let curve = VivianiCurve(70)
let points = curve.getPoints(50)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ scale: CGFloat = 70)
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

