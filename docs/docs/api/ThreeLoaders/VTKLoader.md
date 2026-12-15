---
title: "VTKLoader"
sidebar_label: "VTKLoader"
description: "Loads legacy ASCII VTK geometry into BufferGeometry."
---

```swift title="Declaration"
open class VTKLoader: Loader
```

Loads legacy ASCII VTK geometry into `BufferGeometry`.

```js
const loader = new VTKLoader();
const geometry = loader.parse( data );
```

```swift
let loader = VTKLoader()
let geometry = try loader.parse(data)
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

Loads a VTK file from a URL.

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

Parses a legacy ASCII VTK geometry payload.

### parse (2)

```swift title="Declaration"
public func parse(_ text: String) throws -> BufferGeometry
```

Parses legacy ASCII VTK text into a geometry.

Defined in `Sources/ThreeLoaders/Models/VTKLoader.swift` and module `ThreeLoaders`.

