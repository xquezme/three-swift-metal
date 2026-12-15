---
title: "TSWMeshoptDecoder"
sidebar_label: "TSWMeshoptDecoder"
description: "Public class TSWMeshoptDecoder in ThreeObjC."
---

```swift title="Declaration"
public final class TSWMeshoptDecoder: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override convenience init()
```

## Properties

### shared

```swift title="Declaration"
@objc public static var shared: TSWMeshoptDecoder
```

### supported

```swift title="Declaration"
@objc public var supported: Bool
```

## Methods

### ready

```swift title="Declaration"
public func ready(completion: @escaping (NSError?) -> Void)
```

### decodeVertexBuffer

```swift title="Declaration"
public func decodeVertexBuffer(source: Data, count: Int, size: Int, filter: String) throws -> Data
```

### decodeIndexBuffer

```swift title="Declaration"
public func decodeIndexBuffer(source: Data, count: Int, size: Int) throws -> Data
```

### decodeIndexSequence

```swift title="Declaration"
public func decodeIndexSequence(source: Data, count: Int, size: Int) throws -> Data
```

### decodeGltfBuffer

```swift title="Declaration"
public func decodeGltfBuffer(source: Data, count: Int, size: Int, mode: String, filter: String) throws -> Data
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

