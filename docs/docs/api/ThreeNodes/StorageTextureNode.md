---
title: "StorageTextureNode"
sidebar_label: "StorageTextureNode"
description: "A texture node that loads from or stores to a storage texture."
---

```swift title="Declaration"
public final class StorageTextureNode: TextureNode
```

A texture node that loads from or stores to a storage texture.

```js
const texel = storageTexture( storageTex, uvec2( 0, 0 ) ).toReadWrite().r;
```

```swift
let texel = storageTexture(storageTex, uvec2(0, 0)).toReadWrite().r
```

## Initializers

### init

```swift title="Declaration"
public init(_ texture: StorageTexture, uvNode: Node? = nil, storeNode: Node? = nil)
```

Creates a storage texture node.

## Properties

### storeNode

```swift title="Declaration"
public var storeNode: Node?
```

The value node stored by this node, or `nil` for a load.

### mipLevel

```swift title="Declaration"
public var mipLevel: Int = 0
```

The mip level used by the storage access.

### access

```swift title="Declaration"
public var access: NodeAccess = .writeOnly
```

The storage access mode.

### samplerEnabled

```swift title="Declaration"
public var samplerEnabled: Bool = false
```

Whether a sampler is requested for the access. Storage textures ignore samplers.

### isStorageTextureNode

```swift title="Declaration"
public var isStorageTextureNode: Bool
```

Whether this object is a storage texture node.

### storageTexture

```swift title="Declaration"
public var storageTexture: StorageTexture?
```

The backing storage texture.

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

### setAccess

```swift title="Declaration"
public func setAccess(_ value: NodeAccess) -> Self
```

Sets the storage access mode.

### toReadWrite

```swift title="Declaration"
public func toReadWrite() -> Self
```

Sets the storage texture to read-write access.

### toReadOnly

```swift title="Declaration"
public func toReadOnly() -> Self
```

Sets the storage texture to read-only access.

### toWriteOnly

```swift title="Declaration"
public func toWriteOnly() -> Self
```

Sets the storage texture to write-only access.

### setMipLevel

```swift title="Declaration"
public func setMipLevel(_ level: Int) -> Self
```

Sets the mip level for the storage access.

### setSampler

```swift title="Declaration"
public func setSampler(_ enabled: Bool) -> Self
```

Controls sampler use. Storage textures ignore samplers; the call mirrors the TSL API.

### store

```swift title="Declaration"
public func store(_ uvNode: Node, _ storeNode: Node?) -> StorageTextureNode
```

Returns a new storage texture node that stores a value at the given coordinates.

### generate

```swift title="Declaration"
override public func generate(_ builder: NodeBuilder, _ outputType: String? = nil) -> String
```

Defined in `Sources/ThreeNodes/Compute/ComputeNodes.swift` and module `ThreeNodes`.

