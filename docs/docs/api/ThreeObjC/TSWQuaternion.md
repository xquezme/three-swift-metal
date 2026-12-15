---
title: "TSWQuaternion"
sidebar_label: "TSWQuaternion"
description: "Public class TSWQuaternion in ThreeObjC."
---

```swift title="Declaration"
public final class TSWQuaternion: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(x: CGFloat, y: CGFloat, z: CGFloat, w: CGFloat)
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

### w

```swift title="Declaration"
@objc public var w: CGFloat
```

## Methods

### set

```swift title="Declaration"
@objc(setX:y:z:w:) public func set(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat)
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWQuaternion
```

### copy

```swift title="Declaration"
@objc public func copy(_ other: TSWQuaternion) -> TSWQuaternion
```

### multiply

```swift title="Declaration"
@objc public func multiply(_ other: TSWQuaternion) -> TSWQuaternion
```

### normalize

```swift title="Declaration"
@objc public func normalize() -> TSWQuaternion
```

### setFromAxisAngle

```swift title="Declaration"
@objc(setFromAxisAngle:angle:) public func setFromAxisAngle(_ axis: TSWVector3, _ angle: CGFloat)
```

### setFromEuler

```swift title="Declaration"
@objc(setFromEuler:) public func setFromEuler(_ euler: TSWEuler)
```

Defined in `Sources/ThreeObjC/Core/TSWMath.swift` and module `ThreeObjC`.

