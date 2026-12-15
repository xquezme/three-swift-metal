---
title: "SPZLoader"
sidebar_label: "SPZLoader"
description: "Loads compressed 3D Gaussian splat .spz files into geometry."
---

```swift title="Declaration"
open class SPZLoader: Loader
```

Loads compressed 3D Gaussian splat `.spz` files into geometry.

```js
const loader = new SPZLoader();
const geometry = await loader.loadAsync( 'scene.spz' );
```

```swift
let loader = SPZLoader()
let geometry = try await loader.loadAsync("scene.spz")
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### spzMagic

```swift title="Declaration"
public static let spzMagic: UInt32 = 0x5053_474E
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

Loads an SPZ file from a URL.

### load (2)

```swift title="Declaration"
open override func load(
    _ url: String,
    _ onLoad: ((Any) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> BufferGeometry
```

Parses raw or gzip-compressed SPZ v1-v3 data.

Defined in `Sources/ThreeLoaders/Core/SPZLoader.swift` and module `ThreeLoaders`.

