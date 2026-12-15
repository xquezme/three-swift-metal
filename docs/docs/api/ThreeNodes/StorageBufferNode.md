---
title: "StorageBufferNode"
sidebar_label: "StorageBufferNode"
description: "A storage buffer used by compute nodes."
---

```swift title="Declaration"
public final class StorageBufferNode: Node
```

A storage buffer used by compute nodes.

```js
const counter = instancedArray( 1, 'uint' ).toAtomic();
```

```swift
let counter = instancedArray(1, "uint").toAtomic()
```

## Initializers

### init

```swift title="Declaration"
public init(_ value: StorageBufferAttribute, bufferType: String? = nil, bufferCount: Int? = nil)
```

Creates a storage buffer node.

### init (2)

```swift title="Declaration"
public convenience init(count: Int, type: String = "float", instanced: Bool = true)
```

Creates a storage buffer node from a count and type.

## Properties

### value

```swift title="Declaration"
public var value: StorageBufferAttribute
```

The backing buffer attribute.

### bufferType

```swift title="Declaration"
public var bufferType: String
```

The element type.

### bufferCount

```swift title="Declaration"
public var bufferCount: Int
```

The element count.

### access

```swift title="Declaration"
public var access: NodeAccess = .readWrite
```

The buffer access mode.

### isAtomic

```swift title="Declaration"
public var isAtomic: Bool = false
```

Whether the buffer elements are accessed as atomics.

### isStorageBufferNode

```swift title="Declaration"
public var isStorageBufferNode: Bool
```

Whether this object is a storage buffer node.

## Methods

### isCacheable

```swift title="Declaration"
override public func isCacheable(_ builder: NodeBuilder) -> Bool
```

### getNodeType

```swift title="Declaration"
override public func getNodeType(_ builder: NodeBuilder) -> String
```

### getElementType

```swift title="Declaration"
override public func getElementType(_ builder: NodeBuilder) -> String
```

### setAccess

```swift title="Declaration"
public func setAccess(_ value: NodeAccess) -> Self
```

Sets the buffer access mode.

### toReadOnly

```swift title="Declaration"
public func toReadOnly() -> Self
```

Sets the buffer to read-only access.

### setAtomic

```swift title="Declaration"
public func setAtomic(_ value: Bool) -> Self
```

Marks the buffer elements as atomic.

### toAtomic

```swift title="Declaration"
public func toAtomic() -> Self
```

Marks the buffer elements as atomic.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

### element

```swift title="Declaration"
public override func element(_ index: Node) -> StorageArrayElementNode
```

Accesses one buffer element by node index.

### element (2)

```swift title="Declaration"
public override func element(_ index: Int) -> StorageArrayElementNode
```

Accesses one buffer element by a constant index.

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

