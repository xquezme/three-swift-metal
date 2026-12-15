---
title: "TSWCompressedTextureLoader"
sidebar_label: "TSWCompressedTextureLoader"
description: "Public class TSWCompressedTextureLoader in ThreeObjC."
---

```swift title="Declaration"
public class TSWCompressedTextureLoader: NSObject
```

## Initializers

### init

```swift title="Declaration"
public override init()
```

## Methods

### parseData

```swift title="Declaration"
public func parseData(_ data: Data, loadMipmaps: Bool) throws -> TSWCompressedTextureTexData
```

### loadURL

```swift title="Declaration"
public func loadURL(_ url: String, onLoad: @escaping (TSWTexture) -> Void, onError: @escaping (NSError) -> Void)
```

Defined in `Sources/ThreeObjC/Loaders/TSWLoaderFacades.swift` and module `ThreeObjC`.

