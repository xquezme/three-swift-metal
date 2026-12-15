---
title: "KTX2LoaderError"
sidebar_label: "KTX2LoaderError"
description: "Errors thrown while decoding a KTX2 texture."
---

```swift title="Declaration"
public enum KTX2LoaderError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown while decoding a KTX2 texture.

## Enumeration Cases

### invalidContainer

```swift title="Declaration"
case invalidContainer(String)
```

The KTX2 container header, level index, or level data is invalid.

### unsupportedSupercompression

```swift title="Declaration"
case unsupportedSupercompression(UInt32)
```

The container uses a supercompression scheme that is not available.

### basisTranscodingUnavailable

```swift title="Declaration"
case basisTranscodingUnavailable
```

Basis Universal transcoding is not available in this build.

### unsupportedFormat

```swift title="Declaration"
case unsupportedFormat(UInt32)
```

The container uses a Vulkan format that is not supported.

### unsupportedLayout

```swift title="Declaration"
case unsupportedLayout(String)
```

The container layout, such as a 3D or layered texture, is not supported.

### noTextureLoaded

```swift title="Declaration"
case noTextureLoaded
```

No texture could be produced while loading a URL.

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

Defined in `Sources/ThreeLoaders/Textures/KTX2Loader.swift` and module `ThreeLoaders`.

