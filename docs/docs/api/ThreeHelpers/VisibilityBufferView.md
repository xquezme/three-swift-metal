---
title: "VisibilityBufferView"
sidebar_label: "VisibilityBufferView"
description: "The visibility buffer of a view."
---

```swift title="Declaration"
public final class VisibilityBufferView
```

The visibility buffer of a view.

```js
const { screenTriAtomic, screenInstAtomic } = createView( width, height );
```

```swift
let view = pipeline.createView(width: 128, height: 128)
```

## Properties

### TRIANGLE_INDEX_BITS

```swift title="Declaration"
public static let TRIANGLE_INDEX_BITS = 16
```

The number of bits used by the triangle index payload.

### INSTANCE_INDEX_BITS

```swift title="Declaration"
public static let INSTANCE_INDEX_BITS = 17
```

The number of bits used by the instance index payload.

### TRIANGLE_INDEX_MASK

```swift title="Declaration"
public static let TRIANGLE_INDEX_MASK: UInt32 = (1 << 16) - 1
```

The triangle index mask.

### INSTANCE_INDEX_MASK

```swift title="Declaration"
public static let INSTANCE_INDEX_MASK: UInt32 = (1 << 17) - 1
```

The instance index mask.

### DEPTH_TRI_MAX

```swift title="Declaration"
public static let DEPTH_TRI_MAX: UInt32 = (1 << 16) - 1
```

The maximum packed triangle depth.

### DEPTH_INST_MAX

```swift title="Declaration"
public static let DEPTH_INST_MAX: UInt32 = (1 << 15) - 1
```

The maximum packed instance depth.

### MAX_TRIANGLES

```swift title="Declaration"
public static let MAX_TRIANGLES = 1 << 16
```

The maximum number of triangles in a visibility buffer.

### MAX_INSTANCES

```swift title="Declaration"
public static let MAX_INSTANCES = 1 << 17
```

The maximum number of instances in a visibility buffer.

### width

```swift title="Declaration"
public let width: Int
```

The width of the view in pixels.

### height

```swift title="Declaration"
public let height: Int
```

The height of the view in pixels.

### screenTri

```swift title="Declaration"
public internal(set) var screenTri: [UInt32]
```

The packed triangle words, indexed bottom-up.

### screenInst

```swift title="Declaration"
public internal(set) var screenInst: [UInt32]
```

The packed instance words, indexed bottom-up.

### screenTriTexture

```swift title="Declaration"
public private(set) var screenTriTexture: (any MTLTexture)?
```

The Metal texture holding the packed triangle words.

### screenInstTexture

```swift title="Declaration"
public private(set) var screenInstTexture: (any MTLTexture)?
```

The Metal texture holding the packed instance words.

### occlusion

```swift title="Declaration"
public var occlusion: MeshletOcclusion?
```

The occlusion data of the view.

### computeNodes

```swift title="Declaration"
public let computeNodes: [String] = ["VisibilityBufferDrawingPipeline Clear"]
```

The names of the compute nodes of the view.

## Methods

### unpackDepth

```swift title="Declaration"
public static func unpackDepth(_ bits: UInt32, maxValue: UInt32) -> CGFloat
```

Decodes normalized depth from a packed payload.

### packDepth

```swift title="Declaration"
public static func packDepth(_ depth: CGFloat, maxValue: UInt32) -> UInt32
```

Encodes normalized depth into a packed payload.

### clear

```swift title="Declaration"
public func clear()
```

Clears both visibility buffers.

### write

```swift title="Declaration"
public func write(
    x: Int,
    y: Int,
    triangleIndex: UInt32,
    instanceIndex: UInt32,
    depth: CGFloat,
)
```

Stores a visible triangle and instance at a bottom-left pixel coordinate.

The write keeps the nearest depth, like the atomic maximum of the GPU path.

### packedTriangle

```swift title="Declaration"
public func packedTriangle(x: Int, y: Int) -> UInt32
```

Returns the packed triangle word at a bottom-left pixel coordinate.

### packedInstance

```swift title="Declaration"
public func packedInstance(x: Int, y: Int) -> UInt32
```

Returns the packed instance word at a bottom-left pixel coordinate.

### triangleIndex

```swift title="Declaration"
public func triangleIndex(x: Int, y: Int) -> UInt32?
```

Returns the triangle index at a bottom-left pixel coordinate.

### instanceIndex

```swift title="Declaration"
public func instanceIndex(x: Int, y: Int) -> UInt32?
```

Returns the instance index at a bottom-left pixel coordinate.

### depth

```swift title="Declaration"
public func depth(x: Int, y: Int) -> CGFloat?
```

Returns the decoded normalized depth at a bottom-left pixel coordinate.

### uploadTextures

```swift title="Declaration"
public func uploadTextures()
```

Uploads the packed arrays to the Metal textures.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the Metal textures.

Defined in `Sources/ThreeHelpers/Pipeline/MeshletPipeline.swift` and module `ThreeHelpers`.

