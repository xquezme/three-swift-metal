---
title: "TSWBufferAttributeReadable"
sidebar_label: "TSWBufferAttributeReadable"
description: "Public class TSWBufferAttributeReadable in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBufferAttributeReadable: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
public convenience init(bufferAttribute: TSWBufferAttribute)
```

## Properties

### count

```swift title="Declaration"
@objc public var count: Int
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

### getW

```swift title="Declaration"
@objc(getWAtIndex:) public func getW(_ index: Int) -> CGFloat
```

Defined in `Sources/ThreeObjC/Core/TSWMathFacades.swift` and module `ThreeObjC`.

