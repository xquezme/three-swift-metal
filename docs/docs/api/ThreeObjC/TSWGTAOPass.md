---
title: "TSWGTAOPass"
sidebar_label: "TSWGTAOPass"
description: "Public class TSWGTAOPass in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGTAOPass: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithScene:camera:width:height:) public init(
    scene: TSWScene,
    camera: TSWPerspectiveCamera,
    width: Int,
    height: Int,
)
```

## Properties

### output

```swift title="Declaration"
@objc public var output: Int
```

### blendIntensity

```swift title="Declaration"
@objc public var blendIntensity: CGFloat
```

### pdRings

```swift title="Declaration"
@objc public var pdRings: CGFloat
```

### pdSamples

```swift title="Declaration"
@objc public var pdSamples: Int
```

## Methods

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Render/TSWAOPasses.swift` and module `ThreeObjC`.

