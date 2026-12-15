---
title: "XYZLoader"
sidebar_label: "XYZLoader"
description: "A loader for XYZ point cloud files."
---

```swift title="Declaration"
open class XYZLoader: Loader
```

A loader for XYZ point cloud files.

Supports `XYZ` point layouts and `XYZRGB` point-and-color layouts.

```js
const loader = new XYZLoader();
const geometry = await loader.loadAsync( 'models/xyz/helix_201.xyz' );
```

```swift
let loader = XYZLoader()
let geometry = try await loader.loadAsync("models/xyz/helix_201.xyz") as! BufferGeometry
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((BufferGeometry) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Loads an XYZ file from a URL.

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### loadAsync

```swift title="Declaration"
open override func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> Any
```

Loads an XYZ file asynchronously.

### parse

```swift title="Declaration"
public func parse(_ text: String) -> BufferGeometry
```

Parses XYZ text into a point cloud geometry.

Defined in `Sources/ThreeLoaders/Models/XYZLoader.swift` and module `ThreeLoaders`.

