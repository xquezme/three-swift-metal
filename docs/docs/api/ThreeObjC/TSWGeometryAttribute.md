---
title: "TSWGeometryAttribute"
sidebar_label: "TSWGeometryAttribute"
description: "Public class TSWGeometryAttribute in ThreeObjC."
---

```swift title="Declaration"
public final class TSWGeometryAttribute: NSObject
```

## Initializers

### init

```swift title="Declaration"
public convenience init(bufferAttribute: TSWBufferAttribute)
```

### init (2)

```swift title="Declaration"
public convenience init(interleavedBufferAttribute: TSWInterleavedBufferAttribute)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### itemSize

```swift title="Declaration"
@objc public var itemSize: Int
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### normalized

```swift title="Declaration"
@objc public var normalized: Bool
```

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

### arrayLength

```swift title="Declaration"
@objc public var arrayLength: Int
```

### arrayKind

```swift title="Declaration"
@objc public var arrayKind: String
```

## Methods

### getX

```swift title="Declaration"
@objc(getX:) public func getX(_ index: Int) -> CGFloat
```

### getY

```swift title="Declaration"
@objc(getY:) public func getY(_ index: Int) -> CGFloat
```

### getZ

```swift title="Declaration"
@objc(getZ:) public func getZ(_ index: Int) -> CGFloat
```

### getW

```swift title="Declaration"
@objc(getW:) public func getW(_ index: Int) -> CGFloat
```

### clone

```swift title="Declaration"
@objc public func clone() -> TSWBufferAttribute
```

### toJSON

```swift title="Declaration"
@objc public func toJSON() -> [String: Any]
```

Defined in `Sources/ThreeObjC/Geometry/TSWGeometryFacades.swift` and module `ThreeObjC`.

