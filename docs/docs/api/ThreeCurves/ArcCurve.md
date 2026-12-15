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
    _ aX: CGFloat = 0,
    _ aY: CGFloat = 0,
    _ aRadius: CGFloat = 1,
    _ aStartAngle: CGFloat = 0,
    _ aEndAngle: CGFloat = CGFloat.pi * 2,
    _ aClockwise: Bool = false,
)
```

Defined in `Sources/ThreeCurves/2D/ArcCurve.swift` and module `ThreeCurves`.

