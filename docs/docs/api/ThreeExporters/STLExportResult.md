---
title: "STLExportResult"
sidebar_label: "STLExportResult"
description: "The generated STL output."
---

```swift title="Declaration"
public enum STLExportResult: Sendable, Equatable
```

The generated STL output.

The Three.js exporter returns either a string or an `ArrayBuffer`; this
value carries both representations without type erasure.

```js
const data = exporter.parse( mesh, { binary: true } );
```

```swift
let result = STLExporter().parse(mesh, STLExporter.Options(binary: true))
let data = result.data
```

## Enumeration Cases

### ascii

```swift title="Declaration"
case ascii(String)
```

ASCII STL text.

### binary

```swift title="Declaration"
case binary(Data)
```

Binary STL bytes.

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

Defined in `Sources/ThreeExporters/Formats/STLExporter.swift` and module `ThreeExporters`.

