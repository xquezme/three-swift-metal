---
title: "VOXMesh"
sidebar_label: "VOXMesh"
description: "A deprecated mesh wrapper around VOXLoader/buildMesh(_:)."
---

```swift title="Declaration"
public final class VOXMesh: Mesh
```

A deprecated mesh wrapper around `VOXLoader/buildMesh(_:)`.

```js
const mesh = new VOXMesh( chunk );
```

```swift
let mesh = VOXMesh(chunk: chunk)
```

## Initializers

### init

```swift title="Declaration"
public init(chunk: VOXChunk)
```

Creates a voxel mesh from a model chunk.

### init (2)

```swift title="Declaration"
public required init()
```

Defined in `Sources/ThreeLoaders/Models/VOXTypes.swift` and module `ThreeLoaders`.

