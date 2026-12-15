---
title: "HelixCurve"
sidebar_label: "HelixCurve"
description: "A cylindrical helix curve."
---

```swift title="Declaration"
open class HelixCurve: Curve<Vector3>
```

A cylindrical helix curve.

```js
const curve = new HelixCurve();
const points = curve.getPoints( 50 );
```

```swift
let curve = HelixCurve()
let points = curve.getPoints(50)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Methods

### getPoint

```swift title="Declaration"
public override func getPoint(_ t: CGFloat) -> Vector3
```

Defined in `Sources/ThreeCurves/Core/CurveExtras.swift` and module `ThreeCurves`.

