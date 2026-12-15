---
title: "ColorSpace"
sidebar_label: "ColorSpace"
description: "A color space identifier."
---

```swift title="Declaration"
public enum ColorSpace: RawRepresentable, Sendable, Hashable
```

A color space identifier.

The built-in cases and top-level constants match the color-space constants in Three.js. Custom spaces registered through `ColorManagement.define(_:)` use the `custom` case.

```js
color.setRGB( 0.5, 0.5, 0.5, THREE.SRGBColorSpace );
```

```swift
color.setRGB(0.5, 0.5, 0.5, SRGBColorSpace)
```

## Enumeration Cases

### noColorSpace

```swift title="Declaration"
case noColorSpace
```

### srgb

```swift title="Declaration"
case srgb
```

### srgbLinear

```swift title="Declaration"
case srgbLinear
```

### custom

```swift title="Declaration"
case custom(String)
```

## Initializers

### init

```swift title="Declaration"
public init?(rawValue: String)
```

## Properties

### rawValue

```swift title="Declaration"
public var rawValue: String
```

Defined in `Sources/ThreeMath/Math/ColorSpace.swift` and module `ThreeMath`.

