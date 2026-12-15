---
title: "DecoratedTorusKnot5c"
sidebar_label: "DecoratedTorusKnot5c"
description: "A decorated (4, 20) torus knot with a folded twist."
---

```swift title="Declaration"
open class DecoratedTorusKnot5c: Curve<Vector3>
```

A decorated (4, 20) torus knot with a folded twist.

```js
const curve = new DecoratedTorusKnot5c( 40 );
const points = curve.getPoints( 50 );
```

```swift
let curve = DecoratedTorusKnot5c(40)
let points = curve.getPoints(50)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ scale: Float = 40)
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

