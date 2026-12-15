---
title: "SubgroupFunctionNode"
sidebar_label: "SubgroupFunctionNode"
description: "Represents a subgroup or warp intrinsic."
---

```swift title="Declaration"
public final class SubgroupFunctionNode: Node
```

Represents a subgroup or warp intrinsic.

```js
const sum = subgroupAdd( value );
```

```swift
let sum = subgroupAdd(value)
```

## Initializers

### init

```swift title="Declaration"
public init(_ method: String, _ aNode: Node? = nil, _ bNode: Node? = nil)
```

Creates a subgroup function node.

## Properties

### method

```swift title="Declaration"
public let method: String
```

The subgroup method name.

### aNode

```swift title="Declaration"
public let aNode: Node?
```

The first argument, when present.

### bNode

```swift title="Declaration"
public let bNode: Node?
```

The second argument, when present.

### subgroupElect

```swift title="Declaration"
public static let subgroupElect = "subgroupElect"
/// The subgroup ballot method name.
```

The subgroup elect method name.

### subgroupBallot

```swift title="Declaration"
public static let subgroupBallot = "subgroupBallot"
/// The subgroup add method name.
```

### subgroupAdd

```swift title="Declaration"
public static let subgroupAdd = "subgroupAdd"
/// The subgroup inclusive add method name.
```

### subgroupInclusiveAdd

```swift title="Declaration"
public static let subgroupInclusiveAdd = "subgroupInclusiveAdd"
/// The subgroup exclusive add method name.
```

### subgroupExclusiveAdd

```swift title="Declaration"
public static let subgroupExclusiveAdd = "subgroupExclusiveAdd"
/// The subgroup multiply method name.
```

### subgroupMul

```swift title="Declaration"
public static let subgroupMul = "subgroupMul"
/// The subgroup inclusive multiply method name.
```

### subgroupInclusiveMul

```swift title="Declaration"
public static let subgroupInclusiveMul = "subgroupInclusiveMul"
/// The subgroup exclusive multiply method name.
```

### subgroupExclusiveMul

```swift title="Declaration"
public static let subgroupExclusiveMul = "subgroupExclusiveMul"
/// The subgroup bitwise and method name.
```

### subgroupAnd

```swift title="Declaration"
public static let subgroupAnd = "subgroupAnd"
/// The subgroup bitwise or method name.
```

### subgroupOr

```swift title="Declaration"
public static let subgroupOr = "subgroupOr"
/// The subgroup bitwise xor method name.
```

### subgroupXor

```swift title="Declaration"
public static let subgroupXor = "subgroupXor"
/// The subgroup minimum method name.
```

### subgroupMin

```swift title="Declaration"
public static let subgroupMin = "subgroupMin"
/// The subgroup maximum method name.
```

### subgroupMax

```swift title="Declaration"
public static let subgroupMax = "subgroupMax"
/// The subgroup all method name.
```

### subgroupAll

```swift title="Declaration"
public static let subgroupAll = "subgroupAll"
/// The subgroup any method name.
```

### subgroupAny

```swift title="Declaration"
public static let subgroupAny = "subgroupAny"
/// The subgroup broadcast first method name.
```

### subgroupBroadcastFirst

```swift title="Declaration"
public static let subgroupBroadcastFirst = "subgroupBroadcastFirst"
/// The subgroup broadcast method name.
```

### subgroupBroadcast

```swift title="Declaration"
public static let subgroupBroadcast = "subgroupBroadcast"
/// The subgroup shuffle method name.
```

### subgroupShuffle

```swift title="Declaration"
public static let subgroupShuffle = "subgroupShuffle"
/// The subgroup shuffle xor method name.
```

### subgroupShuffleXor

```swift title="Declaration"
public static let subgroupShuffleXor = "subgroupShuffleXor"
/// The subgroup shuffle up method name.
```

### subgroupShuffleUp

```swift title="Declaration"
public static let subgroupShuffleUp = "subgroupShuffleUp"
/// The subgroup shuffle down method name.
```

### subgroupShuffleDown

```swift title="Declaration"
public static let subgroupShuffleDown = "subgroupShuffleDown"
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

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

