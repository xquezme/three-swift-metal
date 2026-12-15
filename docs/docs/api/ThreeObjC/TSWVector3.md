---
title: "TSWVector3"
sidebar_label: "TSWVector3"
description: "Public class TSWVector3 in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVector3: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(x: CGFloat, y: CGFloat, z: CGFloat)
```

## Properties

### x

```swift title="Declaration"
@objc public var x: CGFloat
```

### y

```swift title="Declaration"
@objc public var y: CGFloat
```

### z

```swift title="Declaration"
@objc public var z: CGFloat
```

## Methods

### set

```swift title="Declaration"
@objc(setX:y:z:) public func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat)
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWVector3
```

### copy

```swift title="Declaration"
@objc public func copy(_ other: TSWVector3) -> TSWVector3
```

### add

```swift title="Declaration"
@objc public func add(_ other: TSWVector3) -> TSWVector3
```

### sub

```swift title="Declaration"
@objc public func sub(_ other: TSWVector3) -> TSWVector3
```

### addScalar

```swift title="Declaration"
@objc public func addScalar(_ scalar: CGFloat) -> TSWVector3
```

### subScalar

```swift title="Declaration"
@objc public func subScalar(_ scalar: CGFloat) -> TSWVector3
```

### multiplyScalar

```swift title="Declaration"
@objc public func multiplyScalar(_ scalar: CGFloat) -> TSWVector3
```

### divideScalar

```swift title="Declaration"
@objc public func divideScalar(_ scalar: CGFloat) -> TSWVector3
```

### normalize

```swift title="Declaration"
@objc public func normalize() -> TSWVector3
```

### negate

```swift title="Declaration"
@objc public func negate() -> TSWVector3
```

### length

```swift title="Declaration"
@objc public func length() -> CGFloat
```

### lengthSq

```swift title="Declaration"
@objc public func lengthSq() -> CGFloat
```

### dot

```swift title="Declaration"
@objc public func dot(_ other: TSWVector3) -> CGFloat
```

### distanceTo

```swift title="Declaration"
@objc public func distanceTo(_ other: TSWVector3) -> CGFloat
```

### cross

```swift title="Declaration"
@objc public func cross(_ other: TSWVector3) -> TSWVector3
```

### lerpVectors

```swift title="Declaration"
@objc(lerpVectors:v:t:) public func lerpVectors(_ a: TSWVector3, _ b: TSWVector3, _ t: CGFloat)
```

### applyQuaternion

```swift title="Declaration"
@objc public func applyQuaternion(_ quaternion: TSWQuaternion) -> TSWVector3
```

### applyMatrix4

```swift title="Declaration"
@objc public func applyMatrix4(_ matrix: TSWMatrix4) -> TSWVector3
```

Defined in `Sources/ThreeObjC/Core/TSWMath.swift` and module `ThreeObjC`.

