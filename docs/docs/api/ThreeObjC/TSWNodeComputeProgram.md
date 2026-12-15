---
title: "TSWNodeComputeProgram"
sidebar_label: "TSWNodeComputeProgram"
description: "Objective-C facade for NodeComputeProgram."
---

```swift title="Declaration"
@MainActor @objc(TSWNodeComputeProgram) public final class TSWNodeComputeProgram: NSObject
```

Objective-C facade for NodeComputeProgram.

## Initializers

### init

```swift title="Declaration"
public init(_ program: NodeComputeProgram)
```

## Properties

### program

```swift title="Declaration"
public let program: NodeComputeProgram
```

### source

```swift title="Declaration"
@objc public var source: String
```

### functionName

```swift title="Declaration"
@objc public var functionName: String
```

### workgroupSize

```swift title="Declaration"
@objc public var workgroupSize: [Int]
```

### dispatchSize

```swift title="Declaration"
@objc public var dispatchSize: [Int]
```

### gridSize

```swift title="Declaration"
@objc public var gridSize: [Int]
```

### usesSubgroups

```swift title="Declaration"
@objc public var usesSubgroups: Bool
```

### storageBuffers

```swift title="Declaration"
@objc public var storageBuffers: [TSWNodeComputeStorageBufferBinding]
```

### storageTextures

```swift title="Declaration"
@objc public var storageTextures: [TSWNodeComputeStorageTextureBinding]
```

Defined in `Sources/ThreeObjC/Nodes/TSWComputeNodesFacades.swift` and module `ThreeObjC`.

