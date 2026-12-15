---
title: "Adler32"
sidebar_label: "Adler32"
description: "Adler-32 checksum (RFC 1950, moduli 65521)."
---

```swift title="Declaration"
public enum Adler32: Sendable
```

Adler-32 checksum (RFC 1950, moduli 65521).

## Methods

### checksum

```swift title="Declaration"
public static func checksum(_ data: Data) -> UInt32
```

Returns the Adler-32 checksum of `data`.

Defined in `Sources/ThreeCodecs/Compression/Checksums.swift` and module `ThreeCodecs`.

