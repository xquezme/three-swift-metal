---
title: "Zstd"
sidebar_label: "Zstd"
description: "Pure-Swift RFC 8878 Zstandard frame decoder."
---

```swift title="Declaration"
public enum Zstd: Sendable
```

Pure-Swift RFC 8878 Zstandard frame decoder.

Decodes raw, RLE, and compressed blocks with Huffman literals, FSE sequence
tables, repeat offsets, multi-block frames, and optional XXH64 checksum.

```js
const bytes = zstdDecompress( frame );
```

```swift
let bytes = try Zstd.decompress(frame)
```

## Properties

### defaultMaxOutputSize

```swift title="Declaration"
public static let defaultMaxOutputSize = ZstdDecoder.maxOutputSize
```

The maximum output size accepted by default.

## Methods

### decompress

```swift title="Declaration"
public static func decompress(
    _ data: Data,
    expectedSize: Int? = nil,
    maxOutputSize: Int = Zstd.defaultMaxOutputSize,
) throws -> Data
```

Decompresses a single Zstandard frame.

Defined in `Sources/ThreeCodecs/Compression/Zstd.swift` and module `ThreeCodecs`.

