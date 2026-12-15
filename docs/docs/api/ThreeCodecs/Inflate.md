---
title: "Inflate"
sidebar_label: "Inflate"
description: "Pure-Swift decoder for DEFLATE streams and their zlib and gzip containers."
---

```swift title="Declaration"
public enum Inflate: Sendable
```

Pure-Swift decoder for DEFLATE streams and their zlib and gzip containers.

## Methods

### decompress

```swift title="Declaration"
public static func decompress(_ data: Data, format: CompressionFormat = .zlib) throws -> Data
```

Decompresses `data` in the given container `format`.

The default format is `CompressionFormat.zlib`. Raw DEFLATE and gzip
streams are supported by passing `.deflate` and `.gzip` respectively.
Throws an `InflateError` when the input is truncated, malformed, or fails
its container checksum.

Defined in `Sources/ThreeCodecs/Compression/Inflate.swift` and module `ThreeCodecs`.

