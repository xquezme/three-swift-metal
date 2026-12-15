---
title: "PDBLoader"
sidebar_label: "PDBLoader"
description: "A loader for Protein Data Bank (PDB) molecular files."
---

```swift title="Declaration"
open class PDBLoader: Loader
```

A loader for Protein Data Bank (PDB) molecular files.

```js
const loader = new PDBLoader();
const result = await loader.loadAsync( 'models/pdb/caffeine.pdb' );
```

```swift
let loader = PDBLoader()
let result = try await loader.loadAsync("models/pdb/caffeine.pdb") as! PDBLoaderResult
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
    _ onLoad: ((PDBLoaderResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Loads a PDB file from a URL.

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

Loads a PDB file asynchronously.

### parse

```swift title="Declaration"
public func parse(_ text: String) -> PDBLoaderResult
```

Parses PDB text into atom and bond geometries.

Defined in `Sources/ThreeLoaders/Models/PDBLoader.swift` and module `ThreeLoaders`.

