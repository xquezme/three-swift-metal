---
title: "TSWStereoEffect"
sidebar_label: "TSWStereoEffect"
description: "Public class TSWStereoEffect in ThreeObjC."
---

```swift title="Declaration"
public final class TSWStereoEffect: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithRenderer:) public init(renderer: TSWOffscreenRenderer)
```

## Methods

### setEyeSeparation

```swift title="Declaration"
@objc(setEyeSeparation:) public func setEyeSeparation(_ value: CGFloat)
```

### setSize

```swift title="Declaration"
@objc(setSizeWidth:height:) public func setSize(_ width: Int, _ height: Int)
```

### render

```swift title="Declaration"
@objc(renderScene:camera:) public func render(scene: TSWScene, camera: TSWPerspectiveCamera)
```

Defined in `Sources/ThreeObjC/Render/TSWStereoEffect.swift` and module `ThreeObjC`.

