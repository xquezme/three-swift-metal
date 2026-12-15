---
title: "Deflate"
sidebar_label: "Deflate"
description: "Pure-Swift encoder for DEFLATE streams and their zlib and gzip containers."
---

```swift title="Declaration"
public enum Deflate: Sendable
```

Pure-Swift encoder for DEFLATE streams and their zlib and gzip containers.

The encoder emits a single fixed-Huffman block with hash-chain LZ77 matching
and produces deterministic output with zero timestamps.

## Methods

### compress

```swift title="Declaration"
public static func compress(_ data: Data, format: CompressionFormat = .zlib) -> Data
```

Compresses `data` in the given container `format`.

The default format is `CompressionFormat.zlib`. Pass `.deflate` for a raw
DEFLATE stream or `.gzip` for a deterministic gzip stream with zero
modification time.

Defined in `Sources/ThreeCodecs/Compression/Deflate.swift` and module `ThreeCodecs`.

