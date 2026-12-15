---
title: "CRC32"
sidebar_label: "CRC32"
description: "CRC-32 checksum (ISO 3309 / ITU-T V.42, reflected polynomial 0xEDB88320)."
---

```swift title="Declaration"
public enum CRC32: Sendable
```

CRC-32 checksum (ISO 3309 / ITU-T V.42, reflected polynomial `0xEDB88320`).

## Methods

### checksum

```swift title="Declaration"
public static func checksum(_ data: Data) -> UInt32
```

Returns the CRC-32 checksum of `data`.

Defined in `Sources/ThreeCodecs/Compression/Checksums.swift` and module `ThreeCodecs`.

