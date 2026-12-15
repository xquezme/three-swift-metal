---
title: "Color"
sidebar_label: "Color"
description: "A Color instance is represented by RGB components in the linear working color space, which defaults to LinearSRGBColorSpace."
---

```swift title="Declaration"
public struct Color: Sendable, Equatable, Hashable, Sequence
```

A Color instance is represented by RGB components in the linear working color space, which defaults to `LinearSRGBColorSpace`.

```js
const color = new THREE.Color();
color.setHex( 0x112233 );
const style = color.getStyle();
```

```swift
var color = Color()
color.setHex(0x112233)
let style = color.getStyle()
```

## Nested Types

### HSL

```swift title="Declaration"
public struct HSL: Sendable, Equatable, Hashable
```

A hue, saturation and lightness triple.

```js
const hsl = { h: 0, s: 0, l: 0 };
color.getHSL( hsl );
```

```swift
var hsl = Color.HSL()
color.getHSL(&hsl)
```

#### Initializers

##### init

```swift title="Declaration"
public init(h: Float = 0, s: Float = 0, l: Float = 0)
```

#### Properties

##### h

```swift title="Declaration"
public var h: Float
```

##### s

```swift title="Declaration"
public var s: Float
```

##### l

```swift title="Declaration"
public var l: Float
```

## Initializers

### init

```swift title="Declaration"
public init()
```

### init (2)

```swift title="Declaration"
public init(_ r: Float, _ g: Float, _ b: Float)
```

### init (3)

```swift title="Declaration"
public init(_ hex: Int)
```

### init (4)

```swift title="Declaration"
public init(_ style: String)
```

### init (5)

```swift title="Declaration"
public init(_ color: Color)
```

## Properties

### NAMES

```swift title="Declaration"
public static let NAMES: [String: Int] = colorKeywords
```

A dictionary with X11 color names.

### r

```swift title="Declaration"
public var r: Float
```

The red component.

### g

```swift title="Declaration"
public var g: Float
```

The green component.

### b

```swift title="Declaration"
public var b: Float
```

The blue component.

### isColor

```swift title="Declaration"
public var isColor: Bool
```

The type flag corresponding to Three.js `isColor`.

## Methods

### set

```swift title="Declaration"
public mutating func set() -> Self
```

Sets the color components from another color, a hexadecimal value, a CSS-style string, or RGB values.

### set (2)

```swift title="Declaration"
public mutating func set(_ r: Float, _ g: Float, _ b: Float) -> Self
```

### set (3)

```swift title="Declaration"
public mutating func set(_ color: Color) -> Self
```

### set (4)

```swift title="Declaration"
public mutating func set(_ hex: Int) -> Self
```

### set (5)

```swift title="Declaration"
public mutating func set(_ style: String) -> Self
```

### setScalar

```swift title="Declaration"
public mutating func setScalar(_ scalar: Float) -> Self
```

### setHex

```swift title="Declaration"
public mutating func setHex(_ hex: Int, _ colorSpace: ColorSpace = SRGBColorSpace) -> Self
```

### setRGB

```swift title="Declaration"
public mutating func setRGB(
    _ r: Float,
    _ g: Float,
    _ b: Float,
    _ colorSpace: ColorSpace = ColorManagement.workingColorSpace
) -> Self
```

### setHSL

```swift title="Declaration"
public mutating func setHSL(
    _ h: Float,
    _ s: Float,
    _ l: Float,
    _ colorSpace: ColorSpace = ColorManagement.workingColorSpace
) -> Self
```

### setStyle

```swift title="Declaration"
public mutating func setStyle(_ style: String, _ colorSpace: ColorSpace = SRGBColorSpace) -> Self
```

### setColorName

```swift title="Declaration"
public mutating func setColorName(_ style: String, _ colorSpace: ColorSpace = SRGBColorSpace) -> Self
```

### clone

```swift title="Declaration"
public func clone() -> Color
```

### copy

```swift title="Declaration"
public mutating func copy(_ color: Color) -> Self
```

### copySRGBToLinear

```swift title="Declaration"
public mutating func copySRGBToLinear(_ color: Color) -> Self
```

### copyLinearToSRGB

```swift title="Declaration"
public mutating func copyLinearToSRGB(_ color: Color) -> Self
```

### convertSRGBToLinear

```swift title="Declaration"
public mutating func convertSRGBToLinear() -> Self
```

### convertLinearToSRGB

```swift title="Declaration"
public mutating func convertLinearToSRGB() -> Self
```

### getHex

```swift title="Declaration"
public func getHex(_ colorSpace: ColorSpace = SRGBColorSpace) -> Int
```

### getHexString

```swift title="Declaration"
public func getHexString(_ colorSpace: ColorSpace = SRGBColorSpace) -> String
```

### getHSL

```swift title="Declaration"
public func getHSL(_ target: inout HSL, _ colorSpace: ColorSpace = ColorManagement.workingColorSpace) -> HSL
```

### getRGB

```swift title="Declaration"
public func getRGB(_ target: inout Color, _ colorSpace: ColorSpace = ColorManagement.workingColorSpace) -> Color
```

### getStyle

```swift title="Declaration"
public func getStyle(_ colorSpace: ColorSpace = SRGBColorSpace) -> String
```

### offsetHSL

```swift title="Declaration"
public mutating func offsetHSL(_ h: Float, _ s: Float, _ l: Float) -> Self
```

### add

```swift title="Declaration"
public mutating func add(_ color: Color) -> Self
```

### addColors

```swift title="Declaration"
public mutating func addColors(_ color1: Color, _ color2: Color) -> Self
```

### addScalar

```swift title="Declaration"
public mutating func addScalar(_ s: Float) -> Self
```

### sub

```swift title="Declaration"
public mutating func sub(_ color: Color) -> Self
```

### multiply

```swift title="Declaration"
public mutating func multiply(_ color: Color) -> Self
```

### multiplyScalar

```swift title="Declaration"
public mutating func multiplyScalar(_ s: Float) -> Self
```

### lerp

```swift title="Declaration"
public mutating func lerp(_ color: Color, _ alpha: Float) -> Self
```

### lerpColors

```swift title="Declaration"
public mutating func lerpColors(_ color1: Color, _ color2: Color, _ alpha: Float) -> Self
```

### lerpHSL

```swift title="Declaration"
public mutating func lerpHSL(_ color: Color, _ alpha: Float) -> Self
```

### setFromVector3

```swift title="Declaration"
public mutating func setFromVector3(_ v: Vector3) -> Self
```

### applyMatrix3

```swift title="Declaration"
public mutating func applyMatrix3(_ m: Matrix3) -> Self
```

### equals

```swift title="Declaration"
public func equals(_ c: Color) -> Bool
```

### fromArray

```swift title="Declaration"
public mutating func fromArray(_ array: [Float], _ offset: Int = 0) -> Self
```

### toArray

```swift title="Declaration"
public func toArray(_ array: inout [Float], _ offset: Int = 0) -> [Float]
```

### toArray (2)

```swift title="Declaration"
public func toArray() -> [Float]
```

### fromBufferAttribute

```swift title="Declaration"
public mutating func fromBufferAttribute(_ attribute: BufferAttributeReadable, _ index: Int) -> Self
```

### toJSON

```swift title="Declaration"
public func toJSON() -> Int
```

### makeIterator

```swift title="Declaration"
public func makeIterator() -> IndexingIterator<[Float]>
```

Defined in `Sources/ThreeMath/Color.swift` and module `ThreeMath`.

