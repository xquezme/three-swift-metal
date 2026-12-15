---
title: "Precision"
sidebar_label: "Precision"
description: "The shader precision override for a material."
---

```swift title="Declaration"
public enum Precision: String, Sendable, Hashable, ExpressibleByStringLiteral
```

The shader precision override for a material.

```js
material.precision = 'highp';
```

```swift
material.precision = .highp
```

## Enumeration Cases

### highp

```swift title="Declaration"
case highp = "highp"
case mediump = "mediump"
case lowp = "lowp"
```

## Initializers

### init

```swift title="Declaration"
public init(stringLiteral value: String)
```

Creates a value from a string literal.

Defined in `Sources/ThreeMaterials/Core/Precision.swift` and module `ThreeMaterials`.

