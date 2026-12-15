---
title: "VTKLoaderError"
sidebar_label: "VTKLoaderError"
description: "Errors thrown by VTKLoader."
---

```swift title="Declaration"
public enum VTKLoaderError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown by `VTKLoader`.

## Enumeration Cases

### invalidHeader

```swift title="Declaration"
case invalidHeader
```

### missingField

```swift title="Declaration"
case missingField(String)
```

### invalidData

```swift title="Declaration"
case invalidData
```

### unsupportedFormat

```swift title="Declaration"
case unsupportedFormat
```

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeLoaders/Models/VTKLoader.swift` and module `ThreeLoaders`.

