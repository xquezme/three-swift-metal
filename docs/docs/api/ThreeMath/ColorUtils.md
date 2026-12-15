---
title: "ColorUtils"
sidebar_label: "ColorUtils"
description: "Color utilities for physically based lighting color temperatures."
---

```swift title="Declaration"
public enum ColorUtils: Sendable
```

Color utilities for physically based lighting color temperatures.

```js
import * as ColorUtils from 'three/addons/utils/ColorUtils.js';
ColorUtils.setKelvin( color, 3200 );
```

```swift
ColorUtils.setKelvin(&color, 3200)
```

## Methods

### setKelvin

```swift title="Declaration"
public static func setKelvin(_ color: inout Color, _ kelvin: CGFloat) -> Color
```

Sets a color from a correlated color temperature in Kelvin.

Uses Tanner Helland's approximate sRGB color-temperature algorithm and clamps
values to the range `1000...40000` K.

Defined in `Sources/ThreeMath/Math/ColorUtils.swift` and module `ThreeMath`.

