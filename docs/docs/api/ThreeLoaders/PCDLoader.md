---
title: "PCDLoader"
sidebar_label: "PCDLoader"
description: "Loads Point Cloud Data (.pcd) files into Points."
---

```swift title="Declaration"
open class PCDLoader: Loader
```

Loads Point Cloud Data (`.pcd`) files into `Points`.

`x`, `y`, `z`, `rgb`, `normal_x`, `normal_y`, `normal_z`, `intensity`, and
`label` map to geometry attributes and a `PointsMaterial` of size `0.005`
with vertex colors enabled when RGB data is present.

```js
const loader = new PCDLoader();
const points = await loader.loadAsync( './models/pcd/binary/Zaghetto.pcd' );
scene.add( points );
```

```swift
let loader = PCDLoader()
let points = try await loader.loadAsync("models/pcd/binary/Zaghetto.pcd") as? Points
scene.add(points ?? Points(BufferGeometry()))
```

## Initializers

### init

```swift title="Declaration"
public override init(_ manager: LoadingManager? = nil)
```

## Properties

### littleEndian

```swift title="Declaration"
public var littleEndian: Bool = true
```

Whether binary fields use little-endian byte order.

## Methods

### load

```swift title="Declaration"
public func load(
    _ url: String,
    _ onLoad: ((Points) -> Void)? = nil,
    _ onProgress: ((Loader.Progress) -> Void)? = nil,
    _ onError: ((Error) -> Void)? = nil,
)
```

Starts loading a PCD file from the given URL.

```js
loader.load( 'cloud.pcd', ( points ) => console.log( points ) );
```

```swift
loader.load("cloud.pcd") { points in
    print(points.geometry.attributes.keys)
}
```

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

Loads a PCD file asynchronously.

```js
const points = await loader.loadAsync( 'cloud.pcd' );
```

```swift
let points = try await loader.loadAsync("cloud.pcd") as? Points
```

### parse

```swift title="Declaration"
public func parse(_ data: Data) throws -> Points
```

Parses PCD bytes and returns a point cloud.

```js
const points = loader.parse( arrayBuffer );
```

```swift
let points = try loader.parse(data)
```

### parse (2)

```swift title="Declaration"
open override func parse(_ data: Any) -> Any?
```

Parses PCD data through the untyped `Loader` entry point.

Defined in `Sources/ThreeLoaders/Models/PCDLoader.swift` and module `ThreeLoaders`.

