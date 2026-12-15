---
title: "TSWSimplexNoise"
sidebar_label: "TSWSimplexNoise"
description: "Public class TSWSimplexNoise in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSimplexNoise: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### noise

```swift title="Declaration"
@objc(noiseX:y:) public func noise(_ x: CGFloat, _ y: CGFloat) -> CGFloat
```

### noise3d

```swift title="Declaration"
@objc(noise3dX:y:z:) public func noise3d(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGFloat
```

### noise4d

```swift title="Declaration"
@objc(noise4dX:y:z:w:) public func noise4d(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> CGFloat
```

Defined in `Sources/ThreeObjC/Core/TSWMath.swift` and module `ThreeObjC`.

