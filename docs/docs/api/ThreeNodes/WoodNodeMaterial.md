---
title: "WoodNodeMaterial"
sidebar_label: "WoodNodeMaterial"
description: "A procedural node material with selectable wood genus and finish."
---

```swift title="Declaration"
public final class WoodNodeMaterial: NodeMaterial
```

A procedural node material with selectable wood genus and finish.

```js
const material = WoodNodeMaterial.fromPreset( 'cherry', 'gloss' );
```

```swift
let material = WoodNodeMaterial.fromPreset("cherry", "gloss")
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

### init (2)

```swift title="Declaration"
public convenience init(genus: String = "teak", finish: String = "raw")
```

### init (3)

```swift title="Declaration"
public convenience init(preset: WoodPreset)
```

## Properties

### isWoodNodeMaterial

```swift title="Declaration"
public let isWoodNodeMaterial = true
```

### genus

```swift title="Declaration"
public var genus: String
```

### finish

```swift title="Declaration"
public var finish: String
```

### transformationMatrix

```swift title="Declaration"
public var transformationMatrix: Matrix4
```

### centerSize

```swift title="Declaration"
public var centerSize: CGFloat
```

### largeWarpScale

```swift title="Declaration"
public var largeWarpScale: CGFloat
```

### largeGrainStretch

```swift title="Declaration"
public var largeGrainStretch: CGFloat
```

### smallWarpStrength

```swift title="Declaration"
public var smallWarpStrength: CGFloat
```

### smallWarpScale

```swift title="Declaration"
public var smallWarpScale: CGFloat
```

### fineWarpStrength

```swift title="Declaration"
public var fineWarpStrength: CGFloat
```

### fineWarpScale

```swift title="Declaration"
public var fineWarpScale: CGFloat
```

### ringThickness

```swift title="Declaration"
public var ringThickness: CGFloat
```

### ringBias

```swift title="Declaration"
public var ringBias: CGFloat
```

### ringSizeVariance

```swift title="Declaration"
public var ringSizeVariance: CGFloat
```

### ringVarianceScale

```swift title="Declaration"
public var ringVarianceScale: CGFloat
```

### barkThickness

```swift title="Declaration"
public var barkThickness: CGFloat
```

### splotchScale

```swift title="Declaration"
public var splotchScale: CGFloat
```

### splotchIntensity

```swift title="Declaration"
public var splotchIntensity: CGFloat
```

### cellScale

```swift title="Declaration"
public var cellScale: CGFloat
```

### cellSize

```swift title="Declaration"
public var cellSize: CGFloat
```

### darkGrainColor

```swift title="Declaration"
public var darkGrainColor: Color
```

### lightGrainColor

```swift title="Declaration"
public var lightGrainColor: Color
```

### clearcoat

```swift title="Declaration"
public var clearcoat: CGFloat
```

### clearcoatRoughness

```swift title="Declaration"
public var clearcoatRoughness: CGFloat
```

### clearcoatDarken

```swift title="Declaration"
public var clearcoatDarken: CGFloat
```

## Methods

### fromPreset

```swift title="Declaration"
public static func fromPreset(_ genus: String = "teak", _ finish: String = "raw") -> WoodNodeMaterial
```

Defined in `Sources/ThreeNodes/Materials/WoodNodeMaterial.swift` and module `ThreeNodes`.

