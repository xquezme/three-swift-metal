---
title: "LUTCubeResult"
sidebar_label: "LUTCubeResult"
description: "Result of parsing a .cube 3D LUT file."
---

```swift title="Declaration"
public struct LUTCubeResult
```

Result of parsing a `.cube` 3D LUT file.

## Initializers

### init

```swift title="Declaration"
public init(
    title: String?,
    size: Int,
    domainMin: Vector3,
    domainMax: Vector3,
    texture3D: Data3DTexture
)
```

## Properties

### title

```swift title="Declaration"
public var title: String?
```

The LUT title when present.

### size

```swift title="Declaration"
public var size: Int
```

The cube size along each axis.

### domainMin

```swift title="Declaration"
public var domainMin: Vector3
```

The minimum input domain.

### domainMax

```swift title="Declaration"
public var domainMax: Vector3
```

The maximum input domain.

### texture3D

```swift title="Declaration"
public var texture3D: Data3DTexture
```

The 3D data texture.

Defined in `Sources/ThreeLoaders/LUTCubeLoader.swift` and module `ThreeLoaders`.

