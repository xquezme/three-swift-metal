---
title: "TSWWoodNodeMaterial"
sidebar_label: "TSWWoodNodeMaterial"
description: "Public class TSWWoodNodeMaterial in ThreeObjC."
---

```swift title="Declaration"
public final class TSWWoodNodeMaterial: TSWMaterial
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithGenus:finish:) public init(genus: String, finish: String)
```

### init (3)

```swift title="Declaration"
@objc(initWithPreset:) public init(preset: TSWWoodPreset)
```

## Properties

### isWoodNodeMaterial

```swift title="Declaration"
@objc public var isWoodNodeMaterial: Bool
```

### genus

```swift title="Declaration"
@objc public var genus: String
```

### finish

```swift title="Declaration"
@objc public var finish: String
```

### clearcoat

```swift title="Declaration"
@objc public var clearcoat: CGFloat
```

### clearcoatRoughness

```swift title="Declaration"
@objc public var clearcoatRoughness: CGFloat
```

## Methods

### fromPreset

```swift title="Declaration"
@objc(fromPresetGenus:finish:) public static func fromPreset(genus: String, finish: String) -> TSWWoodNodeMaterial
```

Defined in `Sources/ThreeObjC/Materials/TSWWoodNodeMaterial.swift` and module `ThreeObjC`.

