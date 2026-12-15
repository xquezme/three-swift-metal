---
title: "GLTF"
sidebar_label: "GLTF"
description: "The result of loading a glTF 2.0 asset."
---

```swift title="Declaration"
public final class GLTF
```

The result of loading a glTF 2.0 asset.

The `scene` property is the selected scene (or an empty group when the asset
has no scenes). `scenes`, `cameras`, and `animations` contain every entry
defined by the asset.

```js
const gltf = await loader.loadAsync( 'models/gltf/duck/duck.gltf' );
scene.add( gltf.scene );
const clips = gltf.animations;
```

```swift
let gltf = try await loader.loadAsync("models/gltf/duck/duck.gltf")
scene.add(gltf.scene)
let clips = gltf.animations
```

## Properties

### scene

```swift title="Declaration"
public let scene: Group
```

The default scene selected by the asset, or an empty group when none is defined.

### scenes

```swift title="Declaration"
public let scenes: [Group]
```

All scenes defined by the asset.

### cameras

```swift title="Declaration"
public let cameras: [Camera]
```

All cameras defined by the asset.

### animations

```swift title="Declaration"
public let animations: [AnimationClip]
```

All animation clips defined by the asset.

### asset

```swift title="Declaration"
public let asset: [String: Any]
```

The raw `asset` metadata object from the glTF JSON.

### parser

```swift title="Declaration"
public let parser: GLTFParser
```

The parser that produced this result.

### userData

```swift title="Declaration"
public var userData: [String: Any]
```

Additional data attached to the asset, including `extras` and unknown extensions.

Defined in `Sources/ThreeLoaders/Models/GLTFLoader.swift` and module `ThreeLoaders`.

