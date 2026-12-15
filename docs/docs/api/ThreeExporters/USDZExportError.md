---
title: "USDZExportError"
sidebar_label: "USDZExportError"
description: "Errors thrown by USDZExporter."
---

```swift title="Declaration"
public enum USDZExportError: Error, Equatable, Sendable, CustomStringConvertible
```

Errors thrown by `USDZExporter`.

## Enumeration Cases

### compressedTextureRequiresTextureUtils

```swift title="Declaration"
case compressedTextureRequiresTextureUtils
```

A compressed texture was encountered and no texture utils were set.

### invalidDecompressedTexture

```swift title="Declaration"
case invalidDecompressedTexture
```

Texture utils returned an object that is not a readable texture.

### invalidImageData

```swift title="Declaration"
case invalidImageData
```

A texture has no image data.

### unsupportedTextureImage

```swift title="Declaration"
case unsupportedTextureImage
```

The image source of a texture cannot be converted to an image.

### unsupportedTextureFormat

```swift title="Declaration"
case unsupportedTextureFormat
```

The image uses a data texture layout that is not RGBA unsigned byte data.

### imageEncodingFailed

```swift title="Declaration"
case imageEncodingFailed(String)
```

Image encoding failed for the requested MIME type.

### archiveTooLarge

```swift title="Declaration"
case archiveTooLarge
```

The generated archive exceeds the limits of the ZIP writer.

## Properties

### description

```swift title="Declaration"
public var description: String
```

Defined in `Sources/ThreeExporters/Formats/USDZExporter.swift` and module `ThreeExporters`.

