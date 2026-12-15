---
title: "TSWVOXLoader"
sidebar_label: "TSWVOXLoader"
description: "Public class TSWVOXLoader in ThreeObjC."
---

```swift title="Declaration"
public final class TSWVOXLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
@objc public override init()
```

## Methods

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWVOXResult) -> Void, onError: @escaping (NSError) -> Void)
```

### parseData

```swift title="Declaration"
@objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWVOXResult
```

### buildMesh

```swift title="Declaration"
@objc(buildMesh:) public static func buildMesh(_ chunk: TSWVOXChunk) -> TSWObject3D
```

### buildData3DTexture

```swift title="Declaration"
@objc(buildData3DTexture:) public static func buildData3DTexture(_ chunk: TSWVOXChunk) -> TSWTexture
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

