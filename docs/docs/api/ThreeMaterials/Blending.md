---
title: "Blending"
sidebar_label: "Blending"
description: "The blending mode of a material."
---

```swift title="Declaration"
public enum Blending: Int, Sendable, Hashable
```

The blending mode of a material.

```js
material.blending = THREE.AdditiveBlending;
```

```swift
material.blending = AdditiveBlending
```

## Enumeration Cases

### noBlending

```swift title="Declaration"
case noBlending = 0
```

### normalBlending

```swift title="Declaration"
case normalBlending = 1
```

### additiveBlending

```swift title="Declaration"
case additiveBlending = 2
```

### subtractiveBlending

```swift title="Declaration"
case subtractiveBlending = 3
```

### multiplyBlending

```swift title="Declaration"
case multiplyBlending = 4
```

### customBlending

```swift title="Declaration"
case customBlending = 5
```

### materialBlending

```swift title="Declaration"
case materialBlending = 6
```

## Properties

### none

```swift title="Declaration"
public static let none: Blending = .noBlending
```

Disables blending.

### normal

```swift title="Declaration"
public static let normal: Blending = .normalBlending
```

Uses normal alpha blending.

### additive

```swift title="Declaration"
public static let additive: Blending = .additiveBlending
```

Adds source and destination colors.

### subtractive

```swift title="Declaration"
public static let subtractive: Blending = .subtractiveBlending
```

Subtracts source from destination colors.

### multiply

```swift title="Declaration"
public static let multiply: Blending = .multiplyBlending
```

Multiplies source and destination colors.

### custom

```swift title="Declaration"
public static let custom: Blending = .customBlending
```

Uses custom blend factors and equations.

### material

```swift title="Declaration"
public static let material: Blending = .materialBlending
```

Uses the material's own blend settings.

Defined in `Sources/ThreeMaterials/Core/Blending.swift` and module `ThreeMaterials`.

