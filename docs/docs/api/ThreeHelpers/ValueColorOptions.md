---
title: "ValueColorOptions"
sidebar_label: "ValueColorOptions"
description: "Options for a color control."
---

```swift title="Declaration"
public struct ValueColorOptions: Equatable, Sendable
```

Options for a color control.

## Initializers

### init

```swift title="Declaration"
public init(value: InspectorColorValue = .string("#ffffff"))
```

Creates color options.

### init (2)

```swift title="Declaration"
public init(value: Color)
```

Creates color options from a Color value.

### init (3)

```swift title="Declaration"
public init(value: Int)
```

Creates color options from an integer hex value.

### init (4)

```swift title="Declaration"
public init(value: String)
```

Creates color options from a CSS string.

## Properties

### value

```swift title="Declaration"
public var value: InspectorColorValue
```

The initial color value.

Defined in `Sources/ThreeHelpers/Inspector/InspectorUI.swift` and module `ThreeHelpers`.

