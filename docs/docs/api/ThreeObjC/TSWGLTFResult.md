---
title: "TSWGLTFResult"
sidebar_label: "TSWGLTFResult"
description: "Public class TSWGLTFResult in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGLTFResult: NSObject
```

## Properties

### scene

```swift title="Declaration"
@objc public var scene: TSWGroup
```

### sceneCount

```swift title="Declaration"
@objc public var sceneCount: Int
```

### animationCount

```swift title="Declaration"
@objc public var animationCount: Int
```

### cameraCount

```swift title="Declaration"
@objc public var cameraCount: Int
```

## Methods

### scene

```swift title="Declaration"
@objc(sceneAt:) public func scene(at index: Int) -> TSWGroup?
```

### animation

```swift title="Declaration"
@objc(animationAt:) public func animation(at index: Int) -> TSWAnimationClip?
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaders.swift` and module `ThreeObjC`.

