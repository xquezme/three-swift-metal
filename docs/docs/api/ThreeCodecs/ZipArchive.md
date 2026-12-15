---
title: "ZipArchive"
sidebar_label: "ZipArchive"
description: "Reader for ZIP archives containing stored and deflate-compressed entries."
---

```swift title="Declaration"
public struct ZipArchive: Sendable
```

Reader for ZIP archives containing stored and deflate-compressed entries.

## Initializers

### init

```swift title="Declaration"
public init(data: Data) throws
```

Parses a ZIP archive from `data`.

Reads the end of central directory record including its comment, every
central directory entry, and each local file header. Throws `ZipError`
when the archive is malformed, truncated, spans multiple disks, uses
ZIP64 extensions, uses an unsupported compression method, or encrypts an
entry.

## Properties

### entries

```swift title="Declaration"
public let entries: [ZipEntry]
```

Entries listed in the central directory, in archive order.

### comment

```swift title="Declaration"
public let comment: String
```

Archive comment decoded as UTF-8, replacing invalid byte sequences.

## Methods

### contains

```swift title="Declaration"
public func contains(_ path: String) -> Bool
```

Returns true when the archive contains an entry at `path`.

### data

```swift title="Declaration"
public func data(for path: String) throws -> Data
```

Returns the decompressed and checksum-verified contents of the entry at `path`.

Throws `ZipError.entryNotFound` when no matching entry exists. Throws
`ZipError.invalidCompressedData`, `ZipError.sizeMismatch`, or
`ZipError.checksumMismatch` when the entry cannot be decoded or fails
validation.

Defined in `Sources/ThreeCodecs/Compression/Zip.swift` and module `ThreeCodecs`.

