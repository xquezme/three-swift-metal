---
title: "TSWSAOPass"
sidebar_label: "TSWSAOPass"
description: "Public class TSWSAOPass in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSAOPass: NSObject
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

### saoIntensity

```swift title="Declaration"
@objc public var saoIntensity: CGFloat
```

### kernelRadius

```swift title="Declaration"
@objc public var kernelRadius: CGFloat
```

### blur

```swift title="Declaration"
@objc public var blur: Bool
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

