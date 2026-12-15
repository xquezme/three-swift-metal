---
title: "EXRHeader"
sidebar_label: "EXRHeader"
description: "Metadata parsed from an OpenEXR file header."
---

```swift title="Declaration"
public struct EXRHeader: Sendable, Equatable
```

Metadata parsed from an OpenEXR file header.

## Nested Types

### Channel

```swift title="Declaration"
public struct Channel: Sendable, Equatable
```

One channel declaration from the channel list attribute.

#### Initializers

##### init

```swift title="Declaration"
public init(
    name: String,
    pixelType: Int,
    pLinear: Bool = false,
    xSampling: Int = 1,
    ySampling: Int = 1
)
```

#### Properties

##### name

```swift title="Declaration"
public var name: String
```

The channel name, such as `R`, `G`, `B`, `A`, or `Y`.

##### pixelType

```swift title="Declaration"
public var pixelType: Int
```

The pixel type code: `0` for unsigned integer, `1` for half, `2` for float.

##### pLinear

```swift title="Declaration"
public var pLinear: Bool
```

Whether the channel is perceptually linear.

##### xSampling

```swift title="Declaration"
public var xSampling: Int
```

Horizontal sampling factor.

##### ySampling

```swift title="Declaration"
public var ySampling: Int
```

Vertical sampling factor.

### Box

```swift title="Declaration"
public struct Box: Sendable, Equatable
```

An integer rectangular window attribute.

#### Initializers

##### init

```swift title="Declaration"
public init(xMin: Int = 0, yMin: Int = 0, xMax: Int = 0, yMax: Int = 0)
```

#### Properties

##### xMin

```swift title="Declaration"
public var xMin: Int
```

##### yMin

```swift title="Declaration"
public var yMin: Int
```

##### xMax

```swift title="Declaration"
public var xMax: Int
```

##### yMax

```swift title="Declaration"
public var yMax: Int
```

## Initializers

### init

```swift title="Declaration"
public init(
    compression: String = "NO_COMPRESSION",
    dataWindow: Box = Box(),
    displayWindow: Box = Box(),
    channels: [Channel] = [],
    lineOrder: String = "INCREASING_Y",
    pixelAspectRatio: Float = 1,
    version: Int = 2,
    spec: Int = 0
)
```

## Properties

### compression

```swift title="Declaration"
public var compression: String
```

The compression attribute name, for example `ZIP_COMPRESSION`.

### dataWindow

```swift title="Declaration"
public var dataWindow: Box
```

The data window defining the image bounds.

### displayWindow

```swift title="Declaration"
public var displayWindow: Box
```

The display window attribute.

### channels

```swift title="Declaration"
public var channels: [Channel]
```

The channel declarations in file order.

### lineOrder

```swift title="Declaration"
public var lineOrder: String
```

The line order attribute name.

### pixelAspectRatio

```swift title="Declaration"
public var pixelAspectRatio: Float
```

The pixel aspect ratio attribute.

### version

```swift title="Declaration"
public var version: Int
```

The file format version byte.

### spec

```swift title="Declaration"
public var spec: Int
```

The file format flag byte.

Defined in `Sources/ThreeLoaders/EXRLoader.swift` and module `ThreeLoaders`.

