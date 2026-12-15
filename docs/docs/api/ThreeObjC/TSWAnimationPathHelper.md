---
title: "TSWAnimationPathHelper"
sidebar_label: "TSWAnimationPathHelper"
description: "Public class TSWAnimationPathHelper in ThreeObjC."
---

```swift title="Declaration"
public class TSWAnimationPathHelper: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithRoot:clip:object:) public init(root: TSWObject3D, clip: TSWAnimationClip, object: TSWObject3D)
```

## Properties

### isAnimationPathHelper

```swift title="Declaration"
@objc public var isAnimationPathHelper: Bool
```

### root

```swift title="Declaration"
@objc public var root: TSWObject3D
```

### clip

```swift title="Declaration"
@objc public var clip: TSWAnimationClip
```

### object

```swift title="Declaration"
@objc public var object: TSWObject3D
```

### divisions

```swift title="Declaration"
@objc public var divisions: Int
```

### points

```swift title="Declaration"
@objc public var points: TSWPoints?
```

## Methods

### updateMatrixWorld

```swift title="Declaration"
@objc(updateMatrixWorld:) public func updateMatrixWorld(_ force: Bool)
```

### setColor

```swift title="Declaration"
@objc(setColor:) public func setColor(_ color: TSWColor)
```

### setMarkerColor

```swift title="Declaration"
@objc(setMarkerColor:) public func setMarkerColor(_ color: TSWColor)
```

### dispose

```swift title="Declaration"
@objc(dispose) public func dispose()
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades1.swift` and module `ThreeObjC`.

