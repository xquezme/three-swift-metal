---
title: "TSWInterleavedBufferAttribute"
sidebar_label: "TSWInterleavedBufferAttribute"
description: "Public class TSWInterleavedBufferAttribute in ThreeObjC."
---

```swift title="Declaration"
public final class TSWInterleavedBufferAttribute: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithBuffer:itemSize:offset:normalized:) public init(
    buffer: TSWInterleavedBuffer,
    itemSize: Int,
    offset: Int,
    normalized: Bool,
)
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

### offset

```swift title="Declaration"
@objc public var offset: Int
```

### normalized

```swift title="Declaration"
@objc public var normalized: Bool
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

## Methods

### getX

```swift title="Declaration"
@objc(getXAtIndex:) public func getX(_ index: Int) -> CGFloat
```

### getY

```swift title="Declaration"
@objc(getYAtIndex:) public func getY(_ index: Int) -> CGFloat
```

### getZ

```swift title="Declaration"
@objc(getZAtIndex:) public func getZ(_ index: Int) -> CGFloat
```

### applyMatrix4

```swift title="Declaration"
@objc(applyMatrix4:) @discardableResult public func applyMatrix4(
    _ matrix: TSWMatrix4
) -> TSWInterleavedBufferAttribute
```

Defined in `Sources/ThreeObjC/Core/TSWCoreBufferAndRaycastFacades.swift` and module `ThreeObjC`.

