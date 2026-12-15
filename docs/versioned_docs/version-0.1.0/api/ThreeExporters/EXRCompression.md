---
title: "EXRCompression"
sidebar_label: "EXRCompression"
description: "Compression methods supported by EXRExporter."
---

```swift title="Declaration"
public enum EXRCompression: Int, Sendable, Hashable, CaseIterable
```

Compression methods supported by `EXRExporter`.

Raw values match the OpenEXR `compression` attribute so the selected method
is written directly into the file header.

## Enumeration Cases

### none

```swift title="Declaration"
case none = 0
```

Scanlines stored without compression.

### rle

```swift title="Declaration"
case rle = 1
```

Per-scanline run-length encoding.

### zips

```swift title="Declaration"
case zips = 2
```

Per-scanline zlib compressed blocks.

### zip

```swift title="Declaration"
case zip = 3
```

16-scanline zlib compressed blocks.

### piz

```swift title="Declaration"
case piz = 4
```

32-scanline wavelet and Huffman compressed blocks (not implemented).

Defined in `Sources/ThreeExporters/EXRExporter.swift` and module `ThreeExporters`.

