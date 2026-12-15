---
title: "ImportedCubeInfo"
sidebar_label: "ImportedCubeInfo"
description: "An imported 3D LUT cube definition."
---

```swift title="Declaration"
public struct ImportedCubeInfo: Sendable, Equatable, Codable
```

An imported 3D LUT cube definition.

## Initializers

### init

```swift title="Declaration"
public init(
    title: String = "Imported LUT",
    size: Int = 32,
    dataLines: [[Double]] = [],
    weight: Double = 1.0,
)
```

Creates an imported cube. The default values match the extension defaults.

### init (2)

```swift title="Declaration"
public init(from decoder: Decoder) throws
```

Decodes a cube definition and accepts the legacy `data` key.

## Properties

### title

```swift title="Declaration"
public var title: String
```

The cube title.

### size

```swift title="Declaration"
public var size: Int
```

The cube grid size.

### dataLines

```swift title="Declaration"
public var dataLines: [[Double]]
```

The RGB samples in blue-major, green, red order.

### weight

```swift title="Declaration"
public var weight: Double
```

The mix weight in the range 0 to 1.

## Methods

### encode

```swift title="Declaration"
public func encode(to encoder: Encoder) throws
```

Encodes the cube definition.

Defined in `Sources/ThreeHelpers/Inspector/InspectorColorGrading.swift` and module `ThreeHelpers`.

