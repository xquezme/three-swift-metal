---
title: "TextureSource"
sidebar_label: "TextureSource"
description: "The data source of a texture."
---

```swift title="Declaration"
open class TextureSource
```

The data source of a texture.

The source decouples the image data from the texture settings so one source can be shared by
multiple textures.

```js
const source = new THREE.TextureSource( image );
const size = source.getSize( new THREE.Vector3() );
```

```swift
let source = TextureSource(.cgImage(cgImage))
var size = Vector3()
source.getSize(&size)
```

## Initializers

### init

```swift title="Declaration"
public init(_ data: ImageSource? = nil)
```

## Properties

### id

```swift title="Declaration"
public let id: Int
```

The ID of the source.

### uuid

```swift title="Declaration"
public var uuid: String
```

The UUID of the source.

### data

```swift title="Declaration"
public var data: ImageSource?
```

The image data of the source.

### dataReady

```swift title="Declaration"
public var dataReady: Bool = true
```

Whether the data is ready to be transferred to the GPU.

### version

```swift title="Declaration"
public private(set) var version: Int = 0
```

Incremented whenever `needsUpdate` is set to `true`.

### needsUpdate

```swift title="Declaration"
public var needsUpdate: Bool
```

Indicates that the source data must be uploaded again.

## Methods

### getSize

```swift title="Declaration"
public func getSize(_ target: inout Vector3) -> Vector3
```

Writes the dimensions of the source into the given target vector.

```js
const target = new THREE.Vector3();
source.getSize( target );
```

```swift
var target = Vector3()
source.getSize(&target)
```

Defined in `Sources/ThreeTextures/Sources/TextureSource.swift` and module `ThreeTextures`.

