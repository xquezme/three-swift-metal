---
title: "ZstdError"
sidebar_label: "ZstdError"
description: "Errors thrown while decompressing Zstandard frames."
---

```swift title="Declaration"
public enum ZstdError: Error, LocalizedError, Equatable, Sendable
```

Errors thrown while decompressing Zstandard frames.

## Enumeration Cases

### malformed

```swift title="Declaration"
case malformed(String)
```

The frame is malformed or uses an unsupported feature.

## Properties

### message

```swift title="Declaration"
public var message: String
```

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeCodecs/Compression/Zstd.swift` and module `ThreeCodecs`.

