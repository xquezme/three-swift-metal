---
title: "DRACOLoaderError"
sidebar_label: "DRACOLoaderError"
description: "Errors thrown while decoding Draco-compressed geometry."
---

```swift title="Declaration"
public enum DRACOLoaderError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown while decoding Draco-compressed geometry.

## Enumeration Cases

### decoderUnavailable

```swift title="Declaration"
case decoderUnavailable
```

The Draco decoder is not available in this build.

### invalidData

```swift title="Declaration"
case invalidData(String)
```

The input data is not a readable Draco buffer.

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

Defined in `Sources/ThreeLoaders/Core/DRACOLoader.swift` and module `ThreeLoaders`.

