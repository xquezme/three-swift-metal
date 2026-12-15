---
title: "NRRDLoader"
sidebar_label: "NRRDLoader"
description: "Loads NRRD medical volume files into Volume objects."
---

```swift title="Declaration"
open class NRRDLoader: Loader
```

Loads NRRD medical volume files into `Volume` objects.

```js
const loader = new NRRDLoader();
const volume = loader.parse( data );
```

```swift
let loader = NRRDLoader()
let volume = try loader.parse(data)
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### segmentation

```swift title="Declaration"
public var segmentation: Bool = false
```

Marks parsed volumes as segmentation volumes.

## Methods

### setSegmentation

```swift title="Declaration"
public func setSegmentation(_ segmentation: Bool)
```

Marks future parsed volumes as segmentation volumes.

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((Volume) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Loads an NRRD file from a URL.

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
public func parse(_ data: Data) throws -> Volume
```

Parses NRRD bytes into a `Volume`.

Defined in `Sources/ThreeHelpers/Utilities/NRRDLoader.swift` and module `ThreeHelpers`.

