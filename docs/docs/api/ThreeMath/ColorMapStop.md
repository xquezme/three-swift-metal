---
title: "ColorMapStop"
sidebar_label: "ColorMapStop"
description: "One stop of a color map: a normalized position and an sRGB hex color."
---

```swift title="Declaration"
public struct ColorMapStop: Sendable, Equatable, Hashable
```

One stop of a color map: a normalized position and an sRGB hex color.

## Properties

### value

```swift title="Declaration"
public var value: CGFloat
```

The normalized color-map position.

### color

```swift title="Declaration"
public var color: Int
```

The sRGB hex color value.

Defined in `Sources/ThreeMath/Math/Lut.swift` and module `ThreeMath`.

