---
title: "TSWMeshletOcclusion"
sidebar_label: "TSWMeshletOcclusion"
description: "Public class TSWMeshletOcclusion in ThreeObjC."
---

```swift title="Declaration"
public class TSWMeshletOcclusion: NSObject
```

## Properties

### maxLevels

```swift title="Declaration"
@objc public static var maxLevels: Int
```

### width

```swift title="Declaration"
@objc public var width: Int
```

### height

```swift title="Declaration"
@objc public var height: Int
```

### target

```swift title="Declaration"
@objc public var target: TSWRenderTarget
```

### scene

```swift title="Declaration"
@objc public var scene: TSWScene
```

### depthTexture

```swift title="Declaration"
@objc public var depthTexture: TSWRenderTargetTexture
```

### levels

```swift title="Declaration"
@objc public var levels: [TSWMeshletHZBLevel]
```

### hzbLevels

```swift title="Declaration"
@objc public var hzbLevels: [TSWVector4]
```

### hzbLevelCount

```swift title="Declaration"
@objc public var hzbLevelCount: Int
```

### hzbSize

```swift title="Declaration"
@objc public var hzbSize: TSWVector2
```

### hzb

```swift title="Declaration"
@objc public var hzb: [CGFloat]
```

### computeNodes

```swift title="Declaration"
@objc public var computeNodes: [TSWMeshletHZBComputeNode]
```

### isDisposed

```swift title="Declaration"
@objc public var isDisposed: Bool
```

## Methods

### update

```swift title="Declaration"
@objc(updateFromDepth:) public func update(fromDepth depth: [CGFloat])
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades3.swift` and module `ThreeObjC`.

