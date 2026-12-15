---
title: "KTX2File"
sidebar_label: "KTX2File"
description: "Parsed KTX2 texture container."
---

```swift title="Declaration"
public struct KTX2File: Sendable
```

Parsed KTX2 texture container.

## Initializers

### init

```swift title="Declaration"
public init(data: Data) throws
```

Parses a KTX2 container from `data`.

Validates the identifier, reads the header, checks the level index and
data sections against the input bounds, and copies each level's bytes.
Throws `KTX2Error` when the identifier is wrong, the header or level
index is truncated, the header is invalid, or a section or level lies
outside the input.

## Properties

### header

```swift title="Declaration"
public let header: KTX2Header
```

Parsed 80-byte KTX2 header.

### levels

```swift title="Declaration"
public let levels: [Data]
```

Level data slices in mip order, each copied from the bytes described by the level index.

### keyValueData

```swift title="Declaration"
public let keyValueData: Data
```

Raw key/value data bytes described by the header.

Defined in `Sources/ThreeCodecs/Packers/KTX2.swift` and module `ThreeCodecs`.

