---
title: "TextureMipmap"
sidebar_label: "TextureMipmap"
description: "A single mip level of a texture."
---

```swift title="Declaration"
public struct TextureMipmap: Sendable, Equatable
```

A single mip level of a texture.

```js
const mipmap = { data: pixels, width: 64, height: 64 };
```

```swift
let mipmap = TextureMipmap(data: pixels, width: 64, height: 64)
```

## Initializers

### init

```swift title="Declaration"
public init(data: TypedArray? = nil, width: Int = 0, height: Int = 0, depth: Int = 0)
```

## Properties

### data

```swift title="Declaration"
public var data: TypedArray?
```

The typed data of the mip level.

### width

```swift title="Declaration"
public var width: Int
```

The width of the mip level in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The height of the mip level in pixels.

### depth

```swift title="Declaration"
public var depth: Int
```

The depth of the mip level in pixels.

Defined in `Sources/ThreeTextures/Texture.swift` and module `ThreeTextures`.

