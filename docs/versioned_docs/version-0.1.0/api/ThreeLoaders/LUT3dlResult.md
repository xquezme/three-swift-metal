---
title: "LUT3dlResult"
sidebar_label: "LUT3dlResult"
description: "Result of parsing a 3DL LUT file."
---

```swift title="Declaration"
public struct LUT3dlResult
```

Result of parsing a 3DL LUT file.

## Initializers

### init

```swift title="Declaration"
public init(size: Int, texture3D: Data3DTexture)
```

## Properties

### size

```swift title="Declaration"
public var size: Int
```

The grid size.

### texture3D

```swift title="Declaration"
public var texture3D: Data3DTexture
```

The 3D data texture.

Defined in `Sources/ThreeLoaders/LUT3dlLoader.swift` and module `ThreeLoaders`.

