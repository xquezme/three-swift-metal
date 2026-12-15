---
title: "TSWShadowMapViewer"
sidebar_label: "TSWShadowMapViewer"
description: "Public class TSWShadowMapViewer in ThreeObjC."
---

```swift title="Declaration"
public final class TSWShadowMapViewer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithLight:viewportWidth:viewportHeight:) public init(
    light: TSWObject3D,
    viewportWidth: CGFloat,
    viewportHeight: CGFloat,
)
```

## Properties

### enabled

```swift title="Declaration"
@objc public var enabled: Bool
```

### viewportWidth

```swift title="Declaration"
@objc public var viewportWidth: CGFloat
```

### viewportHeight

```swift title="Declaration"
@objc public var viewportHeight: CGFloat
```

## Methods

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(width: CGFloat, height: CGFloat)
```

### setPosition

```swift title="Declaration"
@objc(setPositionX:y:) public func setPosition(x: CGFloat, y: CGFloat)
```

### update

```swift title="Declaration"
@objc public func update()
```

### updateForWindowResize

```swift title="Declaration"
@objc(updateForWindowResizeWidth:height:) public func updateForWindowResize(width: CGFloat, height: CGFloat)
```

Defined in `Sources/ThreeObjC/Render/TSWVolumeOctreeCurveFacades.swift` and module `ThreeObjC`.

