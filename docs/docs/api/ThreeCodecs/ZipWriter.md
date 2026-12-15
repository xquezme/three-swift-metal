---
title: "ZipWriter"
sidebar_label: "ZipWriter"
description: "Writer for uncompressed ZIP archives."
---

```swift title="Declaration"
public struct ZipWriter: Sendable
```

Writer for uncompressed ZIP archives.

Entries are stored without compression. Each entry may request an alignment
for the start of its file data; the writer uses a `0x1986` extra field with
zero padding in the local file header, matching the alignment scheme used by
USDZ packages. Timestamps are fixed so identical inputs produce identical
archives.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates an empty ZIP writer.

## Properties

### entryCount

```swift title="Declaration"
public var entryCount: Int
```

Number of entries added to the archive.

## Methods

### addEntry

```swift title="Declaration"
public mutating func addEntry(_ path: String, _ data: Data, alignment: Int = 1) throws
```

Adds an uncompressed entry.

- Parameters:
  - path: Entry path recorded in the archive. Must be non-empty.
  - data: File contents.
  - alignment: Required alignment of the first byte of `data` within the
    final archive. Must be positive; `1` disables padding.

### finalize

```swift title="Declaration"
public func finalize() throws -> Data
```

Builds the archive from the added entries, in insertion order.

Defined in `Sources/ThreeCodecs/Compression/ZipWriter.swift` and module `ThreeCodecs`.

