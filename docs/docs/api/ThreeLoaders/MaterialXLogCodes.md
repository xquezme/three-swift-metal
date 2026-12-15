---
title: "MaterialXLogCodes"
sidebar_label: "MaterialXLogCodes"
description: "Standard MaterialX diagnostic codes."
---

```swift title="Declaration"
public enum MaterialXLogCodes: Sendable
```

Standard MaterialX diagnostic codes.

## Properties

### unsupportedNode

```swift title="Declaration"
public static let unsupportedNode = MaterialXLogCode(
    name: "UNSUPPORTED_NODE",
    label: "unsupported-node",
    severity: "error",
)
```

### ignoredSurfaceInput

```swift title="Declaration"
public static let ignoredSurfaceInput = MaterialXLogCode(
    name: "IGNORED_SURFACE_INPUT",
    label: "ignored-surface-input",
    severity: "warning",
)
```

### missingReference

```swift title="Declaration"
public static let missingReference = MaterialXLogCode(
    name: "MISSING_REFERENCE",
    label: "missing-reference",
    severity: "error",
)
```

### missingMaterial

```swift title="Declaration"
public static let missingMaterial = MaterialXLogCode(
    name: "MISSING_MATERIAL",
    label: "missing-material",
    severity: "error",
)
```

### invalidValue

```swift title="Declaration"
public static let invalidValue = MaterialXLogCode(name: "INVALID_VALUE", label: "invalid-value", severity: "error")
```

### textureLoadFailed

```swift title="Declaration"
public static let textureLoadFailed = MaterialXLogCode(
    name: "TEXTURE_LOAD_FAILED",
    label: "texture-load-failed",
    severity: "warning",
)
```

### unknownInput

```swift title="Declaration"
public static let unknownInput = MaterialXLogCode(name: "UNKNOWN_INPUT", label: "unknown-input", severity: "error")
```

### invalidOutputConnection

```swift title="Declaration"
public static let invalidOutputConnection = MaterialXLogCode(
    name: "INVALID_OUTPUT_CONNECTION",
    label: "invalid-output-connection",
    severity: "error",
)
```

### typeMismatch

```swift title="Declaration"
public static let typeMismatch = MaterialXLogCode(name: "TYPE_MISMATCH", label: "type-mismatch", severity: "error")
```

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXLog.swift` and module `ThreeLoaders`.

