---
title: "TSWBitonicSort"
sidebar_label: "TSWBitonicSort"
description: "Public class TSWBitonicSort in ThreeObjC."
---

```swift title="Declaration"
public final class TSWBitonicSort: NSObject
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: TSWRenderer?, dataBuffer: TSWBufferAttribute, options: TSWBitonicSortOptions)
```

### init (2)

```swift title="Declaration"
public convenience init(dataBuffer: TSWBufferAttribute, options: TSWBitonicSortOptions)
```

## Properties

### renderer

```swift title="Declaration"
@objc public var renderer: TSWRenderer?
```

### dataBuffer

```swift title="Declaration"
@objc public var dataBuffer: TSWBufferAttribute
```

### count

```swift title="Declaration"
@objc public var count: Int
```

### dispatchSize

```swift title="Declaration"
@objc public var dispatchSize: Int
```

### workgroupSize

```swift title="Declaration"
@objc public var workgroupSize: Int
```

### localStorage

```swift title="Declaration"
@objc public var localStorage: TSWBufferAttribute
```

### tempBuffer

```swift title="Declaration"
@objc public var tempBuffer: TSWBufferAttribute
```

### infoStorage

```swift title="Declaration"
@objc public var infoStorage: TSWBufferAttribute
```

### swapOpCount

```swift title="Declaration"
@objc public var swapOpCount: Int
```

### stepCount

```swift title="Declaration"
@objc public var stepCount: Int
```

### readBufferName

```swift title="Declaration"
@objc public var readBufferName: String
```

### currentDispatch

```swift title="Declaration"
@objc public var currentDispatch: Int
```

### globalOpsRemaining

```swift title="Declaration"
@objc public var globalOpsRemaining: Int
```

### globalOpsInSpan

```swift title="Declaration"
@objc public var globalOpsInSpan: Int
```

## Methods

### computeStep

```swift title="Declaration"
@objc(computeStepWithRenderer:) public func computeStep(renderer: TSWRenderer?)
```

### compute

```swift title="Declaration"
@objc(computeWithRenderer:) public func compute(renderer: TSWRenderer?)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

