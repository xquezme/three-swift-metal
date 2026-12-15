---
title: "TSWMemory"
sidebar_label: "TSWMemory"
description: "Public class TSWMemory in ThreeObjC."
---

```swift title="Declaration"
public class TSWMemory: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

### init (2)

```swift title="Declaration"
@objc(initWithOptions:) public init(options: TSWTabOptions)
```

## Properties

### graph

```swift title="Declaration"
@objc public var graph: TSWGraph
```

### memoryStats

```swift title="Declaration"
@objc public var memoryStats: TSWItem
```

### attributes

```swift title="Declaration"
@objc public var attributes: TSWItem
```

### geometries

```swift title="Declaration"
@objc public var geometries: TSWItem
```

### indexAttributes

```swift title="Declaration"
@objc public var indexAttributes: TSWItem
```

### indirectStorageAttributes

```swift title="Declaration"
@objc public var indirectStorageAttributes: TSWItem
```

### programs

```swift title="Declaration"
@objc public var programs: TSWItem
```

### readbackBuffers

```swift title="Declaration"
@objc public var readbackBuffers: TSWItem
```

### renderTargets

```swift title="Declaration"
@objc public var renderTargets: TSWItem
```

### storageAttributes

```swift title="Declaration"
@objc public var storageAttributes: TSWItem
```

### textures

```swift title="Declaration"
@objc public var textures: TSWItem
```

### uniformBuffers

```swift title="Declaration"
@objc public var uniformBuffers: TSWItem
```

## Methods

### updateGraph

```swift title="Declaration"
@objc(updateGraph:) public func updateGraph(_ inspector: TSWInspector)
```

### updateText

```swift title="Declaration"
@objc(updateText:) public func updateText(_ inspector: TSWInspector)
```

Defined in `Sources/ThreeObjC/Helpers/TSWHelperFacades2.swift` and module `ThreeObjC`.

