---
title: "TSWRenderer"
sidebar_label: "TSWRenderer"
description: "Public class TSWRenderer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWRenderer: NSObject
```

## Properties

### toneMapping

```swift title="Declaration"
@objc public var toneMapping: Int
```

### toneMappingExposure

```swift title="Declaration"
@objc public var toneMappingExposure: CGFloat
```

### shadowMapEnabled

```swift title="Declaration"
@objc public var shadowMapEnabled: Bool
```

### clearColorHex

```swift title="Declaration"
@objc public var clearColorHex: UInt32
```

### clearAlpha

```swift title="Declaration"
@objc public var clearAlpha: CGFloat
```

### deviceName

```swift title="Declaration"
@objc public var deviceName: String
```

### isCapturing

```swift title="Declaration"
@objc public var isCapturing: Bool
```

## Methods

### setSize

```swift title="Declaration"
@objc(sizeWidth:height:) public func setSize(width: Int, height: Int)
```

### setClearColor

```swift title="Declaration"
@objc(setClearColorHex:alpha:) public func setClearColor(_ hex: UInt32, alpha: CGFloat)
```

### render

```swift title="Declaration"
@objc(renderScene:camera:) public func render(_ scene: TSWScene, camera: TSWObject3D)
```

### clear

```swift title="Declaration"
@objc public func clear()
```

### stopCapture

```swift title="Declaration"
@objc public func stopCapture()
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### compute

```swift title="Declaration"
@objc(computeNode:) public func compute(_ node: TSWComputeNode) -> Bool
```

Defined in `Sources/ThreeObjC/Render/TSWRenderer.swift` and module `ThreeObjC`.

