---
title: "Lut"
sidebar_label: "Lut"
description: "A color lookup table converting scalar values to interpolated colors."
---

```swift title="Declaration"
public struct Lut: Sendable
```

A color lookup table converting scalar values to interpolated colors.

```js
const lut = new Lut( 'blackbody', 32 );
const color = lut.getColor( 0.5 );
```

```swift
var lut = Lut("blackbody", 32)
let color = lut.getColor(0.5)
```

## Initializers

### init

```swift title="Declaration"
public init(_ colormap: String = "rainbow", _ count: Int = 32)
```

## Properties

### isLut

```swift title="Declaration"
public let isLut = true
```

Whether this value is a lookup table.

### lut

```swift title="Declaration"
public var lut: [Color]
```

The generated color table.

### map

```swift title="Declaration"
public var map: [ColorMapStop]
```

The stops of the active color map.

### n

```swift title="Declaration"
public var n: Int
```

The number of color samples.

### minV

```swift title="Declaration"
public var minV: CGFloat
```

The minimum input value.

### maxV

```swift title="Declaration"
public var maxV: CGFloat
```

The maximum input value.

## Methods

### set

```swift title="Declaration"
public mutating func set(_ value: Lut) -> Self
```

Copies another lookup table when passed a `Lut`-converted value.

### setMin

```swift title="Declaration"
public mutating func setMin(_ min: CGFloat) -> Self
```

### setMax

```swift title="Declaration"
public mutating func setMax(_ max: CGFloat) -> Self
```

### setColorMap

```swift title="Declaration"
public mutating func setColorMap(_ colormap: String, _ count: Int = 32) -> Self
```

### copy

```swift title="Declaration"
public mutating func copy(_ lut: Lut) -> Self
```

### getColor

```swift title="Declaration"
public func getColor(_ alpha: CGFloat) -> Color
```

Returns the color for the given scalar value.

### addColorMap

```swift title="Declaration"
public mutating func addColorMap(_ name: String, _ arrayOfColors: [ColorMapStop]) -> Self
```

Registers a named color map for subsequent `setColorMap` calls.

Defined in `Sources/ThreeMath/Math/Lut.swift` and module `ThreeMath`.

