---
title: "ZipEntry"
sidebar_label: "ZipEntry"
description: "Metadata for one entry in a ZIP archive."
---

```swift title="Declaration"
public struct ZipEntry: Sendable, Equatable
```

Metadata for one entry in a ZIP archive.

## Properties

### path

```swift title="Declaration"
public let path: String
```

Entry path as recorded in the archive, decoded as UTF-8.

### uncompressedSize

```swift title="Declaration"
public let uncompressedSize: Int
```

Uncompressed size in bytes reported by the central directory.

### compressedSize

```swift title="Declaration"
public let compressedSize: Int
```

Compressed size in bytes reported by the central directory.

### crc32

```swift title="Declaration"
public let crc32: UInt32
```

CRC-32 checksum of the uncompressed entry data.

### compressionMethod

```swift title="Declaration"
public let compressionMethod: UInt16
```

ZIP compression method: 0 for stored data or 8 for deflate data.

Defined in `Sources/ThreeCodecs/Compression/Zip.swift` and module `ThreeCodecs`.

