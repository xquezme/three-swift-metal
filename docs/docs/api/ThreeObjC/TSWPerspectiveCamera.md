---
title: "TSWPerspectiveCamera"
sidebar_label: "TSWPerspectiveCamera"
description: "An Objective-C compatible perspective camera."
---

```swift title="Declaration"
public final class TSWPerspectiveCamera: TSWObject3D
```

An Objective-C compatible perspective camera.

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(fov: CGFloat, aspect: CGFloat, near: CGFloat, far: CGFloat)
```

## Properties

### fov

```swift title="Declaration"
@objc public var fov: CGFloat
```

The camera vertical field of view in degrees.

### aspect

```swift title="Declaration"
@objc public var aspect: CGFloat
```

The camera aspect ratio.

### near

```swift title="Declaration"
@objc public var near: CGFloat
```

The near clipping plane.

### far

```swift title="Declaration"
@objc public var far: CGFloat
```

The far clipping plane.

### zoom

```swift title="Declaration"
@objc public var zoom: CGFloat
```

### focus

```swift title="Declaration"
@objc public var focus: CGFloat
```

### filmGauge

```swift title="Declaration"
@objc public var filmGauge: CGFloat
```

### filmOffset

```swift title="Declaration"
@objc public var filmOffset: CGFloat
```

## Methods

### lookAt

```swift title="Declaration"
public func lookAt(x: CGFloat, y: CGFloat, z: CGFloat)
```

Looks at a point in world space.

### updateProjectionMatrix

```swift title="Declaration"
@objc public func updateProjectionMatrix()
```

Defined in `Sources/ThreeObjC/Helpers/ThreeObjC.swift` and module `ThreeObjC`.

