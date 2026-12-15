---
title: "EXRExportError"
sidebar_label: "EXRExportError"
description: "Errors thrown by EXRExporter."
---

```swift title="Declaration"
public enum EXRExportError: Error, Equatable, Sendable, CustomStringConvertible
```

Errors thrown by `EXRExporter`.

## Enumeration Cases

### unsupportedInput

```swift title="Declaration"
case unsupportedInput
```

The input is not a `DataTexture`.

### unsupportedTextureType

```swift title="Declaration"
case unsupportedTextureType
```

The input texture type must be `FloatType` or `HalfFloatType`.

### unsupportedTextureFormat

```swift title="Declaration"
case unsupportedTextureFormat
```

The input texture format must be `RGBAFormat`.

### invalidImageData

```swift title="Declaration"
case invalidImageData
```

The data texture has no pixel data or too few values for its dimensions.

### dataTypeMismatch

```swift title="Declaration"
case dataTypeMismatch
```

The pixel array kind does not match the texture type.

### invalidDimensions

```swift title="Declaration"
case invalidDimensions
```

The texture has zero width or height, or a depth greater than one.

### unsupportedOutputType

```swift title="Declaration"
case unsupportedOutputType
```

The requested output type must be `FloatType` or `HalfFloatType`.

### unsupportedCompression

```swift title="Declaration"
case unsupportedCompression(EXRCompression)
```

The requested compression method is not implemented.

## Properties

### description

```swift title="Declaration"
public var description: String
```

Defined in `Sources/ThreeExporters/Formats/EXRExporter.swift` and module `ThreeExporters`.

