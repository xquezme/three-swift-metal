---
title: "TSWOutlinePass"
sidebar_label: "TSWOutlinePass"
description: "Public class TSWOutlinePass in ThreeObjC."
---

```swift title="Declaration"
public final class TSWOutlinePass: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithWidth:height:scene:camera:) public init(
    width: CGFloat,
    height: CGFloat,
    scene: TSWScene,
    camera: TSWPerspectiveCamera,
)
```

## Properties

### edgeStrength

```swift title="Declaration"
@objc public var edgeStrength: CGFloat
```

### edgeThickness

```swift title="Declaration"
@objc public var edgeThickness: CGFloat
```

### edgeGlow

```swift title="Declaration"
@objc public var edgeGlow: CGFloat
```

### pulsePeriod

```swift title="Declaration"
@objc public var pulsePeriod: CGFloat
```

### downSampleRatio

```swift title="Declaration"
@objc public var downSampleRatio: CGFloat
```

### usePatternTexture

```swift title="Declaration"
@objc public var usePatternTexture: Bool
```

## Methods

### setSelectedObjects

```swift title="Declaration"
@objc(setSelectedObjects:) public func setSelectedObjects(_ objects: [TSWObject3D])
```

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(width: Int, height: Int)
```

### dispose

```swift title="Declaration"
@objc public func dispose()
```

Defined in `Sources/ThreeObjC/Render/TSWOutlinePass.swift` and module `ThreeObjC`.

