---
title: "DecoratedTorusKnot5a"
sidebar_label: "DecoratedTorusKnot5a"
description: "A decorated (3, 20) torus knot."
---

```swift title="Declaration"
open class DecoratedTorusKnot5a: Curve<Vector3>
```

A decorated (3, 20) torus knot.

```js
const curve = new DecoratedTorusKnot5a( 40 );
const points = curve.getPoints( 50 );
```

```swift
let curve = DecoratedTorusKnot5a(40)
let points = curve.getPoints(50)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(_ scale: CGFloat = 40)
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

