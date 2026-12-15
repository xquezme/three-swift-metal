---
title: "GrannyKnot"
sidebar_label: "GrannyKnot"
description: "A knot curve with a layered sinusoidal silhouette."
---

```swift title="Declaration"
open class GrannyKnot: Curve<Vector3>
```

A knot curve with a layered sinusoidal silhouette.

```js
const curve = new GrannyKnot();
const points = curve.getPoints( 50 );
```

```swift
let curve = GrannyKnot()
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

