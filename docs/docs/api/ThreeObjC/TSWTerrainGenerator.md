---
title: "TSWTerrainGenerator"
sidebar_label: "TSWTerrainGenerator"
description: "Public class TSWTerrainGenerator in ThreeObjC."
---

```swift title="Declaration"
public final class TSWTerrainGenerator: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### seed

```swift title="Declaration"
@objc public var seed: CGFloat
```

### size

```swift title="Declaration"
@objc public var size: CGFloat
```

### segments

```swift title="Declaration"
@objc public var segments: Int
```

### heightScale

```swift title="Declaration"
@objc public var heightScale: CGFloat
```

### octaves

```swift title="Declaration"
@objc public var octaves: Int
```

### talusPasses

```swift title="Declaration"
@objc public var talusPasses: Int
```

### minY

```swift title="Declaration"
@objc public var minY: CGFloat
```

### maxY

```swift title="Declaration"
@objc public var maxY: CGFloat
```

## Methods

### build

```swift title="Declaration"
@objc public func build() -> TSWGroup
```

### sampleHeight

```swift title="Declaration"
@objc(sampleHeightX:z:) public func sampleHeight(_ x: CGFloat, _ z: CGFloat) -> CGFloat
```

### sampleSlope

```swift title="Declaration"
@objc(sampleSlopeX:z:) public func sampleSlope(_ x: CGFloat, _ z: CGFloat) -> CGFloat
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWTerrainGenerator.swift` and module `ThreeObjC`.

