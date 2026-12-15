---
title: "ComputeBuiltinNode"
sidebar_label: "ComputeBuiltinNode"
description: "A compute-scope builtin value exposed by the current dispatch."
---

```swift title="Declaration"
public final class ComputeBuiltinNode: Node
```

A compute-scope builtin value exposed by the current dispatch.

```js
const id = localId.x;
```

```swift
let id = localId.x
```

## Initializers

### init

```swift title="Declaration"
public init(_ builtinName: String, _ nodeType: String)
```

Creates a compute builtin node.

## Properties

### builtinName

```swift title="Declaration"
public var builtinName: String
```

The builtin name.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getHash

```swift title="Declaration"
override public func getHash(_ builder: NodeBuilder) -> String
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### setBuiltinName

```swift title="Declaration"
public func setBuiltinName(_ name: String) -> Self
```

Sets the builtin name.

### getBuiltinName

```swift title="Declaration"
public func getBuiltinName() -> String
```

Returns the builtin name.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

