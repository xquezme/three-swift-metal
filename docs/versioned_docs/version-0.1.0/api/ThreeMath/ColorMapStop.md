---
title: "ColorMapStop"
sidebar_label: "ColorMapStop"
description: "One stop of a color map: a normalized position and an sRGB hex color."
---

```swift title="Declaration"
public struct ColorMapStop: Sendable, Equatable, Hashable
```

One stop of a color map: a normalized position and an sRGB hex color.

## Initializers

### init

```swift title="Declaration"
public init(_ value: Float, _ color: Int)
```

## Properties

### value

```swift title="Declaration"
public var value: Float
```

The normalized color-map position.

### color

```swift title="Declaration"
public var color: Int
```

The sRGB hex color value.

Defined in `Sources/ThreeMath/Lut.swift` and module `ThreeMath`.

