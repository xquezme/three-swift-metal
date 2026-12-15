---
title: "PLYExportResult"
sidebar_label: "PLYExportResult"
description: "The generated PLY output."
---

```swift title="Declaration"
public enum PLYExportResult: Sendable, Equatable
```

The generated PLY output.

The Three.js exporter returns either a string or an `ArrayBuffer`; this
value carries both representations without type erasure.

```js
const data = exporter.parse( scene, options );
```

```swift
let result = PLYExporter().parse(scene, PLYExporter.Options(binary: true))
let data = result?.data
```

## Enumeration Cases

### ascii

```swift title="Declaration"
case ascii(String)
```

ASCII PLY text.

### binary

```swift title="Declaration"
case binary(Data)
```

Binary PLY bytes, in the endianness selected by the export options.

## Properties

### string

```swift title="Declaration"
public var string: String?
```

The ASCII text when the result is `.ascii`, otherwise `nil`.

### data

```swift title="Declaration"
public var data: Data?
```

The binary data when the result is `.binary`, otherwise `nil`.

Defined in `Sources/ThreeExporters/Formats/PLYExporter.swift` and module `ThreeExporters`.

