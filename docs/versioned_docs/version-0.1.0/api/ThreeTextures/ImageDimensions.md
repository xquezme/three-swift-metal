---
title: "ImageDimensions"
sidebar_label: "ImageDimensions"
description: "The pixel dimensions of an image source."
---

```swift title="Declaration"
public struct ImageDimensions: Sendable, Equatable, Hashable
```

The pixel dimensions of an image source.

```js
const image = { width: 256, height: 128 };
```

```swift
let image = ImageDimensions(width: 256, height: 128)
```

## Initializers

### init

```swift title="Declaration"
public init(width: Int = 0, height: Int = 0, depth: Int = 0)
```

## Properties

### width

```swift title="Declaration"
public var width: Int
```

The width in pixels.

### height

```swift title="Declaration"
public var height: Int
```

The height in pixels.

### depth

```swift title="Declaration"
public var depth: Int
```

The depth in pixels. A value of `0` represents a non-array image.

Defined in `Sources/ThreeTextures/ImageSource.swift` and module `ThreeTextures`.

