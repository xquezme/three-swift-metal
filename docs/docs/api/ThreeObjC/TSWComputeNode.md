---
title: "TSWComputeNode"
sidebar_label: "TSWComputeNode"
description: "Objective-C facade for ComputeNode."
---

```swift title="Declaration"
@MainActor @objc(TSWComputeNode) public final class TSWComputeNode: NSObject
```

Objective-C facade for ComputeNode.

## Initializers

### init

```swift title="Declaration"
public init(_ node: ComputeNode)
```

## Properties

### node

```swift title="Declaration"
public let node: ComputeNode
```

### isComputeNode

```swift title="Declaration"
@objc public var isComputeNode: Bool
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

### name

```swift title="Declaration"
@objc public var name: String
```

## Methods

### setName

```swift title="Declaration"
@objc public func setName(_ name: String) -> TSWComputeNode
```

### buildProgram

```swift title="Declaration"
@objc public func buildProgram() -> TSWNodeComputeProgram?
```

### executeOnCPU

```swift title="Declaration"
@objc public func executeOnCPU() -> Bool
```

Defined in `Sources/ThreeObjC/Nodes/TSWComputeNodesFacades.swift` and module `ThreeObjC`.

