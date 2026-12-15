---
title: "KTX2Header"
sidebar_label: "KTX2Header"
description: "Header fields of a KTX2 texture container."
---

```swift title="Declaration"
public struct KTX2Header: Sendable, Equatable
```

Header fields of a KTX2 texture container.

## Properties

### vkFormat

```swift title="Declaration"
public let vkFormat: UInt32
```

Vulkan format identifier stored in the header.

### typeSize

```swift title="Declaration"
public let typeSize: UInt32
```

Size in bytes of a single texel block for the format.

### pixelWidth

```swift title="Declaration"
public let pixelWidth: UInt32
```

Texture width in pixels.

### pixelHeight

```swift title="Declaration"
public let pixelHeight: UInt32
```

Texture height in pixels, or zero for one-dimensional textures.

### pixelDepth

```swift title="Declaration"
public let pixelDepth: UInt32
```

Texture depth in pixels, or zero for one- and two-dimensional textures.

### layerCount

```swift title="Declaration"
public let layerCount: UInt32
```

Number of array layers, or zero for non-array textures.

### faceCount

```swift title="Declaration"
public let faceCount: UInt32
```

Number of faces per layer, such as six for cube maps.

### levelCount

```swift title="Declaration"
public let levelCount: UInt32
```

Number of mip levels described by the level index.

### supercompressionScheme

```swift title="Declaration"
public let supercompressionScheme: UInt32
```

Supercompression scheme applied to level data.

### dfdByteOffset

```swift title="Declaration"
public let dfdByteOffset: UInt32
```

Byte offset from the start of the file to the data format descriptor.

### dfdByteLength

```swift title="Declaration"
public let dfdByteLength: UInt32
```

Length in bytes of the data format descriptor.

### kvdByteOffset

```swift title="Declaration"
public let kvdByteOffset: UInt32
```

Byte offset from the start of the file to the key/value data.

### kvdByteLength

```swift title="Declaration"
public let kvdByteLength: UInt32
```

Length in bytes of the key/value data.

### sgdByteOffset

```swift title="Declaration"
public let sgdByteOffset: UInt64
```

Byte offset from the start of the file to supercompression global data.

### sgdByteLength

```swift title="Declaration"
public let sgdByteLength: UInt64
```

Length in bytes of the supercompression global data.

Defined in `Sources/ThreeCodecs/Packers/KTX2.swift` and module `ThreeCodecs`.

