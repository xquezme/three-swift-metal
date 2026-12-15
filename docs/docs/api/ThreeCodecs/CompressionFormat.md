---
title: "CompressionFormat"
sidebar_label: "CompressionFormat"
description: "Compression container formats supported by Inflate."
---

```swift title="Declaration"
public enum CompressionFormat: Sendable
```

Compression container formats supported by `Inflate`.

## Enumeration Cases

### deflate

```swift title="Declaration"
case deflate
```

Raw DEFLATE data as defined by RFC 1951, with no container or checksum.

### zlib

```swift title="Declaration"
case zlib
```

zlib data as defined by RFC 1950, with a two-byte header and Adler-32 trailer.

### gzip

```swift title="Declaration"
case gzip
```

gzip data as defined by RFC 1952, with a variable header and CRC-32/ISIZE trailer.

Defined in `Sources/ThreeCodecs/Compression/Inflate.swift` and module `ThreeCodecs`.

