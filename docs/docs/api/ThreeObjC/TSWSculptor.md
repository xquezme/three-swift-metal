---
title: "TSWSculptor"
sidebar_label: "TSWSculptor"
description: "Public class TSWSculptor in ThreeObjC."
---

```swift title="Declaration"
public final class TSWSculptor: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithMesh:camera:) public init(mesh: TSWMesh, camera: TSWObject3D)
```

## Properties

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### tool

```swift title="Declaration"
@objc public var tool: String
```

### size

```swift title="Declaration"
@objc public var size: CGFloat
```

### strength

```swift title="Declaration"
@objc public var strength: CGFloat
```

### negative

```swift title="Declaration"
@objc public var negative: Bool
```

### detail

```swift title="Declaration"
@objc public var detail: CGFloat
```

### isSculpting

```swift title="Declaration"
@objc public var isSculpting: Bool
```

### hasHit

```swift title="Declaration"
@objc public var hasHit: Bool
```

### worldRadius

```swift title="Declaration"
@objc public var worldRadius: CGFloat
```

## Methods

### setViewport

```swift title="Declaration"
@objc(setViewportX:y:width:height:) public func setViewport(x: Double, y: Double, width: Double, height: Double)
```

### beginStroke

```swift title="Declaration"
@objc public func beginStroke()
```

### endStroke

```swift title="Declaration"
@objc public func endStroke()
```

### disconnect

```swift title="Declaration"
@objc public func disconnect()
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWSculptor.swift` and module `ThreeObjC`.

