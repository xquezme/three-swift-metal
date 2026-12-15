---
title: "ArcCurve"
sidebar_label: "ArcCurve"
description: "A curve representing a circular arc."
---

```swift title="Declaration"
open class ArcCurve: EllipseCurve
```

A curve representing a circular arc.

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(
    _ aX: Float = 0,
    _ aY: Float = 0,
    _ aRadius: Float = 1,
    _ aStartAngle: Float = 0,
    _ aEndAngle: Float = Float.pi * 2,
    _ aClockwise: Bool = false
)
```

Defined in `Sources/ThreeCurves/ArcCurve.swift` and module `ThreeCurves`.

