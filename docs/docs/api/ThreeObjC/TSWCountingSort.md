---
title: "TSWCountingSort"
sidebar_label: "TSWCountingSort"
description: "Public class TSWCountingSort in ThreeObjC."
---

```swift title="Declaration"
public final class TSWCountingSort: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc(initWithCount:binCount:workgroupSize:) public init(count: Int, binCount: Int, workgroupSize: Int)
```

### init (2)

```swift title="Declaration"
@objc(initWithCount:options:) public convenience init(count: Int, options: TSWCountingSortOptions)
```

## Properties

### count

```swift title="Declaration"
@objc public var count: Int
```

### binCount

```swift title="Declaration"
@objc public var binCount: Int
```

### workgroupSize

```swift title="Declaration"
@objc public var workgroupSize: Int
```

### orderAttribute

```swift title="Declaration"
@objc public var orderAttribute: TSWBufferAttribute
```

### orderRead

```swift title="Declaration"
@objc public var orderRead: TSWBufferAttribute
```

### orderWrite

```swift title="Declaration"
@objc public var orderWrite: TSWBufferAttribute
```

### binRead

```swift title="Declaration"
@objc public var binRead: TSWBufferAttribute
```

### binWrite

```swift title="Declaration"
@objc public var binWrite: TSWBufferAttribute
```

### histogramAtomic

```swift title="Declaration"
@objc public var histogramAtomic: TSWBufferAttribute
```

### offsetAtomic

```swift title="Declaration"
@objc public var offsetAtomic: TSWBufferAttribute
```

## Methods

### setBinNode

```swift title="Declaration"
@objc(setBinNodeWithHandler:) public func setBinNode(handler: @escaping (Int) -> UInt32)
```

### setBinNode (2)

```swift title="Declaration"
@objc(setConstantBinNodeWithHandler:) public func setBinNode(constant handler: @escaping () -> UInt32)
```

### compute

```swift title="Declaration"
@objc(computeWithRenderer:) public func compute(renderer: TSWRenderer?)
```

### computeCPU

```swift title="Declaration"
@objc(computeCPUWithHandler:) public func computeCPU(handler: @escaping (Int) -> UInt32)
```

### computeCPU (2)

```swift title="Declaration"
@objc(computeCPUWithConstantHandler:) public func computeCPU(constant handler: @escaping () -> UInt32)
```

### enableWebGLBuffers

```swift title="Declaration"
@objc public func enableWebGLBuffers()
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

