---
title: "TSWSSAOPass"
sidebar_label: "TSWSSAOPass"
description: "Public class TSWSSAOPass in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSSAOPass: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithScene:camera:width:height:kernelSize:) public init(
    scene: TSWScene,
    camera: TSWPerspectiveCamera,
    width: Int,
    height: Int,
    kernelSize: Int,
)
```

## Properties

### kernelRadius

```swift title="Declaration"
@objc public var kernelRadius: CGFloat
```

### minDistance

```swift title="Declaration"
@objc public var minDistance: CGFloat
```

### maxDistance

```swift title="Declaration"
@objc public var maxDistance: CGFloat
```

### output

```swift title="Declaration"
@objc public var output: Int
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

