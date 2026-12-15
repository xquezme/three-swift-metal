---
title: "TSWProgressiveLightMap"
sidebar_label: "TSWProgressiveLightMap"
description: "Public class TSWProgressiveLightMap in ThreeObjC."
---

```swift title="Declaration"
public final class TSWProgressiveLightMap: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithRenderer:resolution:) public init(renderer: TSWOffscreenRenderer, resolution: Int)
```

## Properties

### resolution

```swift title="Declaration"
@objc public var resolution: Int
```

### firstUpdate

```swift title="Declaration"
@objc public var firstUpdate: Bool
```

### buffer1Active

```swift title="Declaration"
@objc public var buffer1Active: Bool
```

### containerCount

```swift title="Declaration"
@objc public var containerCount: Int
```

## Methods

### addObjectsToLightMap

```swift title="Declaration"
@objc(addObjectsToLightMap:) public func addObjectsToLightMap(_ objects: [TSWObject3D])
```

### update

```swift title="Declaration"
@objc(updateCamera:) public func update(camera: TSWPerspectiveCamera)
```

### showDebugLightmap

```swift title="Declaration"
@objc(showDebugLightmapVisible:) public func showDebugLightmap(_ visible: Bool)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWProgressiveLightMap.swift` and module `ThreeObjC`.

