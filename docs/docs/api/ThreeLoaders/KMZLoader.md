---
title: "KMZLoader"
sidebar_label: "KMZLoader"
description: "Loads KMZ archives that contain a Collada model."
---

```swift title="Declaration"
open class KMZLoader: Loader
```

Loads KMZ archives that contain a Collada model.

```js
const loader = new KMZLoader();
const kmz = await loader.loadAsync( './models/kmz/Box.kmz' );
scene.add( kmz.scene );
```

```swift
let kmz = try await KMZLoader().loadAsync("models/kmz/Box.kmz")
scene.add(kmz.scene)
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
    _ onLoad: ((KMZResult) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

### loadAsync

```swift title="Declaration"
public func loadAsync(
    _ url: String,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
) async throws -> KMZResult
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> KMZResult
```

Parses KMZ archive bytes and returns the Collada scene.

Defined in `Sources/ThreeLoaders/Data/KMZLoader.swift` and module `ThreeLoaders`.

