---
title: "ColorMapKeywords"
sidebar_label: "ColorMapKeywords"
description: "Built-in color maps used by Lut."
---

```swift title="Declaration"
public enum ColorMapKeywords: Sendable
```

Built-in color maps used by `Lut`.

```js
const stops = ColorMapKeywords.blackbody;
```

```swift
let stops = ColorMapKeywords.blackbody
```

## Properties

### rainbow

```swift title="Declaration"
public static let rainbow: [ColorMapStop] = [
    ColorMapStop(0.0, 0x0000FF),
    ColorMapStop(0.2, 0x00FFFF),
    ColorMapStop(0.5, 0x00FF00),
    ColorMapStop(0.8, 0xFFFF00),
    ColorMapStop(1.0, 0xFF0000),
]
```

### cooltowarm

```swift title="Declaration"
public static let cooltowarm: [ColorMapStop] = [
    ColorMapStop(0.0, 0x3C4EC2),
    ColorMapStop(0.2, 0x9BBCFF),
    ColorMapStop(0.5, 0xDCDCDC),
    ColorMapStop(0.8, 0xF6A385),
    ColorMapStop(1.0, 0xB40426),
]
```

### blackbody

```swift title="Declaration"
public static let blackbody: [ColorMapStop] = [
    ColorMapStop(0.0, 0x000000),
    ColorMapStop(0.2, 0x780000),
    ColorMapStop(0.5, 0xE63200),
    ColorMapStop(0.8, 0xFFFF00),
    ColorMapStop(1.0, 0xFFFFFF),
]
```

### grayscale

```swift title="Declaration"
public static let grayscale: [ColorMapStop] = [
    ColorMapStop(0.0, 0x000000),
    ColorMapStop(0.2, 0x404040),
    ColorMapStop(0.5, 0x7F7F80),
    ColorMapStop(0.8, 0xBFBFBF),
    ColorMapStop(1.0, 0xFFFFFF),
]
```

Defined in `Sources/ThreeMath/Math/Lut.swift` and module `ThreeMath`.

