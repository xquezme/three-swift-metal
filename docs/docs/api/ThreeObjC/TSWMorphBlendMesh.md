---
title: "TSWMorphBlendMesh"
sidebar_label: "TSWMorphBlendMesh"
description: "Public class TSWMorphBlendMesh in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMorphBlendMesh: TSWObject3D
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Properties

### firstAnimation

```swift title="Declaration"
@objc public var firstAnimation: String?
```

## Methods

### createAnimation

```swift title="Declaration"
@objc(createAnimation:start:end:fps:) public func createAnimation(
    _ name: String,
    start: Int,
    end: Int,
    fps: CGFloat,
)
```

### autoCreateAnimations

```swift title="Declaration"
@objc(autoCreateAnimations:) public func autoCreateAnimations(_ fps: CGFloat)
```

### setAnimationDirectionForward

```swift title="Declaration"
@objc public func setAnimationDirectionForward(_ name: String)
```

### setAnimationDirectionBackward

```swift title="Declaration"
@objc public func setAnimationDirectionBackward(_ name: String)
```

### setAnimationFPS

```swift title="Declaration"
@objc(setAnimationFPS:to:) public func setAnimationFPS(_ name: String, _ fps: CGFloat)
```

### setAnimationDuration

```swift title="Declaration"
@objc(setAnimationDuration:to:) public func setAnimationDuration(_ name: String, _ duration: CGFloat)
```

### setAnimationWeight

```swift title="Declaration"
@objc(setAnimationWeight:to:) public func setAnimationWeight(_ name: String, _ weight: CGFloat)
```

### setAnimationTime

```swift title="Declaration"
@objc(setAnimationTime:to:) public func setAnimationTime(_ name: String, _ time: CGFloat)
```

### getAnimationTime

```swift title="Declaration"
@objc public func getAnimationTime(_ name: String) -> CGFloat
```

### getAnimationDuration

```swift title="Declaration"
@objc public func getAnimationDuration(_ name: String) -> CGFloat
```

### playAnimation

```swift title="Declaration"
@objc public func playAnimation(_ name: String)
```

### stopAnimation

```swift title="Declaration"
@objc public func stopAnimation(_ name: String)
```

### update

```swift title="Declaration"
@objc public func update(_ delta: CGFloat)
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelpers.swift` and module `ThreeObjC`.

