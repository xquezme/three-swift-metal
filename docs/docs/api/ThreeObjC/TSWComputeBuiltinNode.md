---
title: "TSWComputeBuiltinNode"
sidebar_label: "TSWComputeBuiltinNode"
description: "Objective-C facade for ComputeBuiltinNode."
---

```swift title="Declaration"
@MainActor @objc(TSWComputeBuiltinNode) public final class TSWComputeBuiltinNode: NSObject
```

Objective-C facade for ComputeBuiltinNode.

## Initializers

### init

```swift title="Declaration"
public init(_ node: ComputeBuiltinNode)
```

### init (2)

```swift title="Declaration"
@objc public init(builtinName: String, nodeType: String)
```

## Properties

### node

```swift title="Declaration"
public let node: ComputeBuiltinNode
```

### builtinName

```swift title="Declaration"
@objc public var builtinName: String
```

## Methods

### getBuiltinName

```swift title="Declaration"
@objc public func getBuiltinName() -> String
```

Defined in `Sources/ThreeObjC/Nodes/TSWComputeNodesFacades.swift` and module `ThreeObjC`.

