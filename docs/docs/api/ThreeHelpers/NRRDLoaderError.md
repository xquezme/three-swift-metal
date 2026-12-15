---
title: "NRRDLoaderError"
sidebar_label: "NRRDLoaderError"
description: "Errors thrown by NRRDLoader."
---

```swift title="Declaration"
public enum NRRDLoaderError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown by `NRRDLoader`.

## Enumeration Cases

### invalidHeader

```swift title="Declaration"
case invalidHeader
```

### missingField

```swift title="Declaration"
case missingField(String)
```

### invalidDimensions

```swift title="Declaration"
case invalidDimensions
```

### unsupportedEncoding

```swift title="Declaration"
case unsupportedEncoding(String)
```

### unsupportedType

```swift title="Declaration"
case unsupportedType(String)
```

### invalidData

```swift title="Declaration"
case invalidData
```

## Properties

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

Defined in `Sources/ThreeHelpers/Utilities/NRRDLoader.swift` and module `ThreeHelpers`.

