---
title: "ColorConverter"
sidebar_label: "ColorConverter"
description: "Utility helpers for converting colors between HSV and linear working color space."
---

```swift title="Declaration"
public enum ColorConverter
```

Utility helpers for converting colors between HSV and linear working color space.

```js
import { ColorConverter } from 'three/addons/math/ColorConverter.js';
ColorConverter.setHSV( color, 0.5, 1, 1 );
```

```swift
ColorConverter.setHSV(&color, 0.5, 1, 1)
```

## Nested Types

### HSV

```swift title="Declaration"
public struct HSV: Sendable, Equatable, Hashable
```

A hue, saturation and value triple.

#### Initializers

##### init

```swift title="Declaration"
public init(h: Float = 0, s: Float = 0, v: Float = 0)
```

Creates an HSV triple.

#### Properties

##### h

```swift title="Declaration"
public var h: Float
```

The hue in the range `0...1`.

##### s

```swift title="Declaration"
public var s: Float
```

The saturation in the range `0...1`.

##### v

```swift title="Declaration"
public var v: Float
```

The value in the range `0...1`.

## Methods

### setHSV

```swift title="Declaration"
public static func setHSV(
    _ color: inout Color,
    _ h: Float,
    _ s: Float,
    _ v: Float
) -> Color
```

Sets a color from hue, saturation, and value components.

### getHSV

```swift title="Declaration"
public static func getHSV(_ color: Color, _ target: inout HSV) -> HSV
```

Reads hue, saturation, and value components from a color.

Defined in `Sources/ThreeMath/ColorConverter.swift` and module `ThreeMath`.

