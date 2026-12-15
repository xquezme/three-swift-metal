---
title: "GLTFLoaderExtension"
sidebar_label: "GLTFLoaderExtension"
description: "The parser used by GLTFLoader to convert glTF JSON and binary data into"
---

```swift title="Declaration"
public protocol GLTFLoaderExtension: AnyObject
```

The parser used by `GLTFLoader` to convert glTF JSON and binary data into
ThreeSwift objects.

The parser is exposed on the `GLTF` result and carries the decoded JSON
document in `json`.

```js
const gltf = await loader.loadAsync( 'models/scene.gltf' );
console.log( gltf.parser.json.asset.version );
```

```swift
let gltf = try await loader.loadAsync("models/scene.gltf")
print(gltf.parser.json["asset"] ?? "")
```
A glTF loader extension plugin.

## Properties

### name

```swift title="Declaration"
var name: String
```

The extension name.

## Methods

### loadMesh

```swift title="Declaration"
func loadMesh(_ meshIndex: Int) throws -> Object3D?
```

Loads a mesh implemented by the extension, or returns `nil` to use the default loader.

Defined in `Sources/ThreeLoaders/Models/GLTFLoaderParser.swift` and module `ThreeLoaders`.

