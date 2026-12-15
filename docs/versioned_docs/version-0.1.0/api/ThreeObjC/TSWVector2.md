---
title: "TSWVector2"
sidebar_label: "TSWVector2"
description: "Public class TSWVector2 in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVector2: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc public init(x: Float, y: Float)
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

## Methods

### set

```swift title="Declaration"
@objc(setX:y:) public func set(_ x: Float, _ y: Float)
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWVector2
```

### add

```swift title="Declaration"
@objc public func add(_ other: TSWVector2) -> TSWVector2
```

### sub

```swift title="Declaration"
@objc public func sub(_ other: TSWVector2) -> TSWVector2
```

### multiplyScalar

```swift title="Declaration"
@objc public func multiplyScalar(_ scalar: Float) -> TSWVector2
```

### length

```swift title="Declaration"
@objc public func length() -> Float
```

### dot

```swift title="Declaration"
@objc public func dot(_ other: TSWVector2) -> Float
```

### distanceTo

```swift title="Declaration"
@objc public func distanceTo(_ other: TSWVector2) -> Float
```

Defined in `Sources/ThreeObjC/TSWMath.swift` and module `ThreeObjC`.

