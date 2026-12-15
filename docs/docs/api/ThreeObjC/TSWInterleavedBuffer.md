---
title: "TSWInterleavedBuffer"
sidebar_label: "TSWInterleavedBuffer"
description: "Public class TSWInterleavedBuffer in ThreeObjC."
---

```swift title="Declaration"
public class TSWInterleavedBuffer: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithValues:stride:) public init(values: [CGFloat], stride: Int)
```

## Properties

### stride

```swift title="Declaration"
@objc public var stride: Int
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### version

```swift title="Declaration"
@objc public var version: Int
```

### needsUpdate

```swift title="Declaration"
@objc public var needsUpdate: Bool
```

## Methods

### setUsage

```swift title="Declaration"
@objc(setUsage:) public func setUsage(_ usage: Int)
```

### addUpdateRange

```swift title="Declaration"
@objc(addUpdateRangeStart:count:) public func addUpdateRange(start: Int, count: Int)
```

### clearUpdateRanges

```swift title="Declaration"
@objc public func clearUpdateRanges()
```

### float32

```swift title="Declaration"
@MainActor public static func float32(_ values: [CGFloat]) -> TypedArray
```

Defined in `Sources/ThreeObjC/Core/TSWCoreBufferAndRaycastFacades.swift` and module `ThreeObjC`.

