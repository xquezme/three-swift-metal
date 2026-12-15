---
title: "Skeleton"
sidebar_label: "Skeleton"
description: "A hierarchy of bones used to animate a SkinnedMesh."
---

```swift title="Declaration"
open class Skeleton
```

A hierarchy of bones used to animate a `SkinnedMesh`.

```js
const bones = [];
const shoulder = new THREE.Bone();
const elbow = new THREE.Bone();
shoulder.add( elbow );
shoulder.position.y = -5;
elbow.position.y = 0;
bones.push( shoulder, elbow );
const armSkeleton = new THREE.Skeleton( bones );
```

```swift
var bones: [Bone] = []
let shoulder = Bone()
let elbow = Bone()
shoulder.add(elbow)
shoulder.position.y = -5
elbow.position.y = 0
bones.append(contentsOf: [shoulder, elbow])
let armSkeleton = Skeleton(bones)
```

## Initializers

### init

```swift title="Declaration"
public init(_ bones: [Bone] = [], _ boneInverses: [Matrix4] = [])
```

Creates a skeleton from the given bones and optional inverse bind matrices.

## Properties

### uuid

```swift title="Declaration"
public var uuid: String
```

The UUID of the skeleton.

### bones

```swift title="Declaration"
public var bones: [Bone]
```

The bones defining the skeleton.

### boneInverses

```swift title="Declaration"
public var boneInverses: [Matrix4]
```

The inverse bind matrices of the bones.

### boneMatrices

```swift title="Declaration"
public var boneMatrices: [CGFloat]
```

Flattened bone matrices uploaded to the GPU.

### previousBoneMatrices

```swift title="Declaration"
public var previousBoneMatrices: [CGFloat]?
```

Flattened bone matrices from the previous frame.

### boneTexture

```swift title="Declaration"
public var boneTexture: DataTexture?
```

A texture holding the bone matrices for vertex skinning.

### previousBoneTexture

```swift title="Declaration"
public var previousBoneTexture: DataTexture?
```

A texture holding the previous frame's bone matrices.

## Methods

### calculateInverses

```swift title="Declaration"
public func calculateInverses()
```

Recomputes the inverse bind matrices from the current bone world matrices.

### pose

```swift title="Declaration"
public func pose()
```

Resets the skeleton to the bind pose.

### update

```swift title="Declaration"
public func update()
```

Flattens the current bone transforms into `boneMatrices`.

### clone

```swift title="Declaration"
public func clone() -> Skeleton
```

Returns a new skeleton with copied bones and inverse bind matrices.

### computeBoneTexture

```swift title="Declaration"
public func computeBoneTexture() -> Self
```

Creates a data texture for passing bone matrices to a shader.

### getBoneByName

```swift title="Declaration"
public func getBoneByName(_ name: String) -> Bone?
```

Returns the first bone with the given name.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the skeleton's bone textures.

### fromJSON

```swift title="Declaration"
public func fromJSON(_ json: [String: Any], _ bones: [String: Bone]) -> Self
```

Restores skeleton values from serialized JSON and a bone lookup table.

### toJSON

```swift title="Declaration"
public func toJSON() -> [String: Any]
```

Serializes the skeleton into a JSON-compatible dictionary.

Defined in `Sources/ThreeObjects/Meshes/Skeleton.swift` and module `ThreeObjects`.

