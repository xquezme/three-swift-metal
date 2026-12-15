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
@objc public init(x: Float, y: Float, z: Float, w: Float)
```

## Properties

### x

```swift title="Declaration"
@objc public var x: Float
```

### y

```swift title="Declaration"
@objc public var y: Float
```

### z

```swift title="Declaration"
@objc public var z: Float
```

### w

```swift title="Declaration"
@objc public var w: Float
```

## Methods

### set

```swift title="Declaration"
@objc(setX:y:z:w:) public func set(_ x: Float, _ y: Float, _ z: Float, _ w: Float)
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
@objc(setFromAxisAngle:angle:) public func setFromAxisAngle(_ axis: TSWVector3, _ angle: Float)
```

### setFromEuler

```swift title="Declaration"
@objc(setFromEuler:) public func setFromEuler(_ euler: TSWEuler)
```

Defined in `Sources/ThreeObjC/TSWMath.swift` and module `ThreeObjC`.

