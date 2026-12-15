---
title: "TSWBufferAttribute"
sidebar_label: "TSWBufferAttribute"
description: "Public class TSWBufferAttribute in ThreeObjC."
---

```swift title="Declaration"
public class TSWBufferAttribute: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(values: [CGFloat], itemSize: Int, normalized: Bool)
```

## Properties

### name

```swift title="Declaration"
@objc public var name: String
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### itemSize

```swift title="Declaration"
@objc public var itemSize: Int
```

### normalized

```swift title="Declaration"
@objc public var normalized: Bool
```

### isPacked

```swift title="Declaration"
@objc public var isPacked: Bool
```

### packingMethod

```swift title="Declaration"
@objc public var packingMethod: String?
```

### bytes

```swift title="Declaration"
@objc public var bytes: Int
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

### setX

```swift title="Declaration"
@objc(setX:atIndex:) public func setX(_ value: CGFloat, at index: Int)
```

### setY

```swift title="Declaration"
@objc(setY:atIndex:) public func setY(_ value: CGFloat, at index: Int)
```

### setZ

```swift title="Declaration"
@objc(setZ:atIndex:) public func setZ(_ value: CGFloat, at index: Int)
```

Defined in `Sources/ThreeObjC/Helpers/TSWExtras2.swift` and module `ThreeObjC`.

