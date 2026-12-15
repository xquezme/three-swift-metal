---
title: "TSWSkyscraperGenerator"
sidebar_label: "TSWSkyscraperGenerator"
description: "Public class TSWSkyscraperGenerator in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSkyscraperGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:material:) public init(options: TSWSkyscraperGeneratorOptions, material: TSWMaterial?)
```

## Properties

### buildingPalette

```swift title="Declaration"
@objc public static var buildingPalette: [NSNumber]
```

## Methods

### build

```swift title="Declaration"
@objc public func build() -> TSWMesh
```

### rebuild

```swift title="Declaration"
@objc public func rebuild() -> TSWMesh
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### pickBuildingColor

```swift title="Declaration"
@objc(pickBuildingColorWithSeed:) public static func pickBuildingColor(_ seed: CGFloat) -> Int
```

Defined in `Sources/ThreeObjC/Helpers/TSWSkyscraperGenerator.swift` and module `ThreeObjC`.

