---
title: "DRACOExporterError"
sidebar_label: "DRACOExporterError"
description: "Errors thrown while exporting Draco-compressed geometry."
---

```swift title="Declaration"
public enum DRACOExporterError: Error, LocalizedError, Sendable, Equatable
```

Errors thrown while exporting Draco-compressed geometry.

```js
try {
  await exporter.parseAsync( object, options );
} catch ( error ) {
  console.error( error.message );
}
```

```swift
do {
    _ = try await exporter.parseAsync(object, options)
} catch {
    print(error.localizedDescription)
}
```

## Enumeration Cases

### unsupportedObject

```swift title="Declaration"
case unsupportedObject
```

The object is not a mesh or a point cloud.

### encodingFailed

```swift title="Declaration"
case encodingFailed
```

The geometry cannot be encoded.

### deprecatedParse

```swift title="Declaration"
case deprecatedParse
```

The deprecated synchronous entry point was called.

## Properties

### message

```swift title="Declaration"
public var message: String
```

The human-readable error message.

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

The localized description of the error.

Defined in `Sources/ThreeLoaders/Core/DRACOExporter.swift` and module `ThreeLoaders`.

