---
title: "KnotCurve"
sidebar_label: "KnotCurve"
description: "A closed knot curve with a rotating circular cross-section."
---

```swift title="Declaration"
open class KnotCurve: Curve<Vector3>
```

A closed knot curve with a rotating circular cross-section.

```js
const curve = new KnotCurve();
const points = curve.getPoints( 50 );
```

```swift
let curve = KnotCurve()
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

