---
title: "MeshoptDecoderError"
sidebar_label: "MeshoptDecoderError"
description: "Errors thrown while decoding meshoptimizer buffers."
---

```swift title="Declaration"
public enum MeshoptDecoderError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown while decoding meshoptimizer buffers.

## Enumeration Cases

### decoderUnavailable

```swift title="Declaration"
case decoderUnavailable
```

The meshoptimizer decoder is not available in this build.

### unsupportedMode

```swift title="Declaration"
case unsupportedMode(String)
```

The decode mode is not recognized.

### malformedData

```swift title="Declaration"
case malformedData(String)
```

The compressed buffer data is malformed.

## Properties

### message

```swift title="Declaration"
public var message: String
```

A human-readable description of the error.

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

The localized description of the error.

Defined in `Sources/ThreeLoaders/Core/MeshoptDecoder.swift` and module `ThreeLoaders`.

