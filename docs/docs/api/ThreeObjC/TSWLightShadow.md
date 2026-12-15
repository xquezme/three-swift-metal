---
title: "TSWLightShadow"
sidebar_label: "TSWLightShadow"
description: "Public class TSWLightShadow in ThreeObjC."
---

```swift title="Declaration"
public class TSWLightShadow: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### camera

```swift title="Declaration"
@objc public var camera: TSWCamera
```

### intensity

```swift title="Declaration"
@objc public var intensity: CGFloat
```

### bias

```swift title="Declaration"
@objc public var bias: CGFloat
```

### biasNode

```swift title="Declaration"
@objc public var biasNode: AnyObject?
```

### normalBias

```swift title="Declaration"
@objc public var normalBias: CGFloat
```

### radius

```swift title="Declaration"
@objc public var radius: CGFloat
```

### blurSamples

```swift title="Declaration"
@objc public var blurSamples: Int
```

### mapSize

```swift title="Declaration"
@objc public var mapSize: TSWVector2
```

### mapType

```swift title="Declaration"
@objc public var mapType: Int
```

### map

```swift title="Declaration"
@objc public var map: TSWRenderTarget?
```

### mapPass

```swift title="Declaration"
@objc public var mapPass: TSWRenderTarget?
```

### matrix

```swift title="Declaration"
@objc public var matrix: TSWMatrix4
```

### autoUpdate

```swift title="Declaration"
@objc public var autoUpdate: Bool
```

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

## Methods

### getViewportCount

```swift title="Declaration"
@objc public func getViewportCount() -> Int
```

### getCamera

```swift title="Declaration"
@objc(cameraAt:) public func getCamera(_ viewportIndex: Int) -> TSWCamera
```

### getFrustum

```swift title="Declaration"
@objc public func getFrustum() -> TSWFrustum
```

### updateMatrices

```swift title="Declaration"
public func updateMatrices(_ light: TSWObject3D)
```

### getViewport

```swift title="Declaration"
@objc(viewportAt:) public func getViewport(_ viewportIndex: Int) -> TSWVector4?
```

### getFrameExtents

```swift title="Declaration"
@objc public func getFrameExtents() -> TSWVector2
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

### copy

```swift title="Declaration"
public func copy(_ source: TSWLightShadow) -> TSWLightShadow
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWLightShadow
```

Defined in `Sources/ThreeObjC/Helpers/TSWObjectFacades.swift` and module `ThreeObjC`.

