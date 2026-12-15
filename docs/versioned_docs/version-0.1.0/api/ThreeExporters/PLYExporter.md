---
title: "PLYExporter"
sidebar_label: "PLYExporter"
description: "An exporter for PLY."
---

```swift title="Declaration"
public final class PLYExporter
```

An exporter for PLY.

PLY (Polygon or Stanford Triangle Format) is a file format for efficient delivery and
loading of simple, static 3D content in a dense format. Both binary and ASCII formats
are supported. PLY can store vertex positions, colors, normals and UV coordinates.
No textures or texture references are saved. Quantized attributes must be normalized.

```js
const exporter = new PLYExporter();
const data = exporter.parse( scene, options );
```

```swift
let exporter = PLYExporter()
let data = exporter.parse(scene, nil, PLYExporter.Options(binary: true))
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable, Equatable
```

Export options of `PLYExporter`.

```js
const options = { binary: true, excludeAttributes: [ 'normal' ] };
```

```swift
var options = PLYExporter.Options(binary: true)
options.excludeAttributes = ["normal"]
```

#### Initializers

##### init

```swift title="Declaration"
public init(
    binary: Bool = false,
    excludeAttributes: [String] = [],
    littleEndian: Bool = false,
    customPropertyMapping: [String: [String]] = [:]
)
```

Creates export options for `PLYExporter`.

#### Properties

##### binary

```swift title="Declaration"
public var binary: Bool
```

Whether to export in binary format or ASCII.

##### excludeAttributes

```swift title="Declaration"
public var excludeAttributes: [String]
```

Properties to exclude: `"color"`, `"normal"`, `"uv"`, and `"index"`.

##### littleEndian

```swift title="Declaration"
public var littleEndian: Bool
```

Whether the binary export uses little-endian byte order.

##### customPropertyMapping

```swift title="Declaration"
public var customPropertyMapping: [String: [String]]
```

Maps custom buffer attribute names to PLY property names.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a new PLY exporter.

## Methods

### parse

```swift title="Declaration"
public func parse(
    _ object: Object3D,
    _ onDone: ((PLYExportResult?) -> Void)? = nil,
    _ options: Options = Options()
) -> PLYExportResult?
```

Parses the given 3D object and generates the PLY output.

If the 3D object is composed of multiple children and geometry, they are merged into
a single mesh in the file.

```js
const exporter = new PLYExporter();
const data = exporter.parse( scene, ( result ) => console.log( result ), options );
```

```swift
let exporter = PLYExporter()
let data = exporter.parse(scene, { result in print(result) }, PLYExporter.Options())
```

### parse (2)

```swift title="Declaration"
public func parse(_ object: Object3D, options: Options) -> PLYExportResult?
```

Parses the given 3D object and generates the PLY output.

```js
const exporter = new PLYExporter();
const data = exporter.parse( scene, options );
```

```swift
let exporter = PLYExporter()
let data = exporter.parse(scene, options: PLYExporter.Options(binary: true))
```

### parseAsync

```swift title="Declaration"
public func parseAsync(_ object: Object3D, _ options: Options = Options()) async -> PLYExportResult?
```

Asynchronously parses the given 3D object and returns the PLY output.

```js
const exporter = new PLYExporter();
const data = exporter.parse( scene, options );
```

```swift
let exporter = PLYExporter()
let data = exporter.parse(scene, options: PLYExporter.Options(binary: true))
```

Defined in `Sources/ThreeExporters/PLYExporter.swift` and module `ThreeExporters`.

