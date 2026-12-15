---
title: "InspectorColorValue"
sidebar_label: "InspectorColorValue"
description: "A color value representation."
---

```swift title="Declaration"
public enum InspectorColorValue: Equatable, Sendable
```

A color value representation.

## Enumeration Cases

### color

```swift title="Declaration"
case color(Color)
```

A Three.js color value.

### hex

```swift title="Declaration"
case hex(Int)
```

An integer hex color.

### string

```swift title="Declaration"
case string(String)
```

A CSS color string.

## Properties

### hexString

```swift title="Declaration"
public var hexString: String
```

Returns the six-digit CSS hex string.

### hexInt

```swift title="Declaration"
public var hexInt: Int
```

Returns the integer hex value.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

