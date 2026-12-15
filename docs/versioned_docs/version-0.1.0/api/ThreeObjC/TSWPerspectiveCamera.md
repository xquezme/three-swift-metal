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
@objc public init(fov: Float, aspect: Float, near: Float, far: Float)
```

## Properties

### fov

```swift title="Declaration"
@objc public var fov: Float
```

The camera vertical field of view in degrees.

### aspect

```swift title="Declaration"
@objc public var aspect: Float
```

The camera aspect ratio.

### near

```swift title="Declaration"
@objc public var near: Float
```

The near clipping plane.

### far

```swift title="Declaration"
@objc public var far: Float
```

The far clipping plane.

### zoom

```swift title="Declaration"
@objc public var zoom: Float
```

### focus

```swift title="Declaration"
@objc public var focus: Float
```

### filmGauge

```swift title="Declaration"
@objc public var filmGauge: Float
```

### filmOffset

```swift title="Declaration"
@objc public var filmOffset: Float
```

## Methods

### lookAt

```swift title="Declaration"
public func lookAt(x: Float, y: Float, z: Float)
```

Looks at a point in world space.

### updateProjectionMatrix

```swift title="Declaration"
@objc public func updateProjectionMatrix()
```

Defined in `Sources/ThreeObjC/ThreeObjC.swift` and module `ThreeObjC`.

