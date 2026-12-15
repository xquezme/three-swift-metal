---
title: "VOXResult"
sidebar_label: "VOXResult"
description: "The result of parsing a MagicaVoxel file."
---

```swift title="Declaration"
public final class VOXResult
```

The result of parsing a MagicaVoxel file.

`chunks` contains each `SIZE`/`XYZI` model chunk, and `scene` is the object
graph assembled from the file's `nTRN`, `nGRP`, and `nSHP` nodes when present.

```js
const loader = new VOXLoader();
const result = await loader.loadAsync( 'models/vox/monu10.vox' );
scene.add( result.scene );
```

```swift
let loader = VOXLoader()
let result = try await loader.loadAsync("models/vox/monu10.vox") as? VOXResult
if let model = result?.scene {
    scene.add(model)
}
```

## Initializers

### init

```swift title="Declaration"
public init(chunks: [VOXChunk], scene: Object3D? = nil)
```

## Properties

### chunks

```swift title="Declaration"
public let chunks: [VOXChunk]
```

The model chunks in file order.

### scene

```swift title="Declaration"
public var scene: Object3D?
```

The scene graph built from the file's node chunks, or `nil` when none exist.

Defined in `Sources/ThreeLoaders/Models/VOXLoader.swift` and module `ThreeLoaders`.

