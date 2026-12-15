---
title: "AtomicFunctionNode"
sidebar_label: "AtomicFunctionNode"
description: "Represents an atomic operation on a storage or workgroup buffer element."
---

```swift title="Declaration"
public final class AtomicFunctionNode: Node
```

Represents an atomic operation on a storage or workgroup buffer element.

```js
atomicAdd( counter.element( uint( 0 ) ), uint( 1 ) );
```

```swift
_ = builder.build(atomicAdd(counter.element(uint(0)), uint(1)), "void")
```

## Initializers

### init

```swift title="Declaration"
public init(method: String, pointerNode: Node, valueNode: Node? = nil)
```

Creates an atomic function node.

## Properties

### method

```swift title="Declaration"
public let method: String
```

The atomic method name, such as `atomicAdd`.

### pointerNode

```swift title="Declaration"
public let pointerNode: Node
```

The pointer node that references the atomic element.

### valueNode

```swift title="Declaration"
public let valueNode: Node?
```

The value node, or `nil` for a load.

### atomicLoad

```swift title="Declaration"
public static let atomicLoad = "atomicLoad"
/// The atomic store method name.
```

The atomic load method name.

### atomicStore

```swift title="Declaration"
public static let atomicStore = "atomicStore"
/// The atomic add method name.
```

### atomicAdd

```swift title="Declaration"
public static let atomicAdd = "atomicAdd"
/// The atomic subtract method name.
```

### atomicSub

```swift title="Declaration"
public static let atomicSub = "atomicSub"
/// The atomic maximum method name.
```

### atomicMax

```swift title="Declaration"
public static let atomicMax = "atomicMax"
/// The atomic minimum method name.
```

### atomicMin

```swift title="Declaration"
public static let atomicMin = "atomicMin"
/// The atomic bitwise and method name.
```

### atomicAnd

```swift title="Declaration"
public static let atomicAnd = "atomicAnd"
/// The atomic bitwise or method name.
```

### atomicOr

```swift title="Declaration"
public static let atomicOr = "atomicOr"
/// The atomic bitwise xor method name.
```

### atomicXor

```swift title="Declaration"
public static let atomicXor = "atomicXor"
```

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### childNodes

```swift title="Declaration"
override public func childNodes() -> [Node]
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### getInputType

```swift title="Declaration"
public func getInputType(_ builder: NodeBuilder) -> String
```

Returns the pointer element type.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

