---
title: "MeshoptDecoder"
sidebar_label: "MeshoptDecoder"
description: "Decoder for meshoptimizer-compressed glTF buffers."
---

```swift title="Declaration"
public final class MeshoptDecoder
```

Decoder for meshoptimizer-compressed glTF buffers.

`EXT_meshopt_compression` buffer views are decoded through this decoder when
one is supplied to `GLTFLoader`. The current codec module does not include a
meshoptimizer decoder, so `supported` is `false` and decode calls report
`MeshoptDecoderError.decoderUnavailable`.

```js
loader.setMeshoptDecoder( MeshoptDecoder );
```

```swift
loader.setMeshoptDecoder(MeshoptDecoder.shared)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a new decoder.

## Properties

### shared

```swift title="Declaration"
public static let shared = MeshoptDecoder()
```

The shared decoder instance.

### supported

```swift title="Declaration"
public var supported: Bool
```

Whether meshoptimizer decoding is supported.

## Methods

### ready

```swift title="Declaration"
public func ready() async throws
```

Resolves when the decoder is ready.

```js
await MeshoptDecoder.ready;
```

```swift
try await MeshoptDecoder().ready()
```

### decodeVertexBuffer

```swift title="Declaration"
public func decodeVertexBuffer(
    target: inout [UInt8],
    count: Int,
    size: Int,
    source: Data,
    filter: String = "NONE"
) throws
```

Decodes a vertex attribute buffer.

```js
MeshoptDecoder.decodeVertexBuffer( target, count, size, source, filter );
```

```swift
try decoder.decodeVertexBuffer(target: &target, count: count, size: size, source: source, filter: "NONE")
```

### decodeIndexBuffer

```swift title="Declaration"
public func decodeIndexBuffer(
    target: inout [UInt8],
    count: Int,
    size: Int,
    source: Data
) throws
```

Decodes an index buffer.

```js
MeshoptDecoder.decodeIndexBuffer( target, count, size, source );
```

```swift
try decoder.decodeIndexBuffer(target: &target, count: count, size: size, source: source)
```

### decodeIndexSequence

```swift title="Declaration"
public func decodeIndexSequence(
    target: inout [UInt8],
    count: Int,
    size: Int,
    source: Data
) throws
```

Decodes an index sequence.

```js
MeshoptDecoder.decodeIndexSequence( target, count, size, source );
```

```swift
try decoder.decodeIndexSequence(target: &target, count: count, size: size, source: source)
```

### decodeGltfBuffer

```swift title="Declaration"
public func decodeGltfBuffer(
    target: inout [UInt8],
    count: Int,
    size: Int,
    source: Data,
    mode: String,
    filter: String = "NONE"
) throws
```

Decodes a glTF buffer using a mode name and optional filter.

```js
MeshoptDecoder.decodeGltfBuffer( target, count, size, source, mode, filter );
```

```swift
try decoder.decodeGltfBuffer(target: &target, count: count, size: size, source: source, mode: "ATTRIBUTES", filter: "NONE")
```

### decodeGltfBuffer (2)

```swift title="Declaration"
public func decodeGltfBuffer(
    count: Int,
    size: Int,
    source: Data,
    mode: String,
    filter: String = "NONE"
) throws -> [UInt8]
```

Decodes a glTF buffer and returns the decoded bytes.

```js
const bytes = await MeshoptDecoder.decodeGltfBufferAsync( count, size, source, mode, filter );
```

```swift
let bytes = try decoder.decodeGltfBuffer(count: count, size: size, source: source, mode: "ATTRIBUTES")
```

Defined in `Sources/ThreeLoaders/MeshoptDecoder.swift` and module `ThreeLoaders`.

