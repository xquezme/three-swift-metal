---
title: "TSWForestGenerator"
sidebar_label: "TSWForestGenerator"
description: "Public class TSWForestGenerator in ThreeObjC."
---

```swift title="Declaration"
public final class TSWForestGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWForestGeneratorOptions)
```

## Methods

### build

```swift title="Declaration"
@objc(buildWithTerrain:) public func build(terrain: TSWTerrainGenerator) -> TSWGroup
```

### setCameraPosition

```swift title="Declaration"
@objc(setCameraPosition:) public func setCameraPosition(_ position: TSWVector3)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWForestGenerator.swift` and module `ThreeObjC`.

