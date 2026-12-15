---
title: "STLExporter"
sidebar_label: "STLExporter"
description: "An exporter for STL."
---

```swift title="Declaration"
public final class STLExporter
```

An exporter for STL.

STL files describe only the surface geometry of a three-dimensional object without
any representation of color, texture or other common model attributes. The STL format
specifies both ASCII and binary representations, with binary being more compact.
STL files contain no scale information or indexes, and the units are arbitrary.

```js
const exporter = new STLExporter();
const data = exporter.parse( mesh, { binary: true } );
```

```swift
let exporter = STLExporter()
let data = exporter.parse(mesh, STLExporter.Options(binary: true))
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable, Equatable
```

Export options of `STLExporter`.

```js
const options = { binary: true };
```

```swift
let options = STLExporter.Options(binary: true)
```

#### Initializers

##### init

```swift title="Declaration"
public init(binary: Bool = false)
```

Creates export options for `STLExporter`.

#### Properties

##### binary

```swift title="Declaration"
public var binary: Bool
```

Whether to export in binary format or ASCII.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a new STL exporter.

## Methods

### parse

```swift title="Declaration"
public func parse(_ scene: Object3D, _ options: Options = Options()) -> STLExportResult
```

Parses the given 3D object and generates the STL output.

If the 3D object is composed of multiple children and geometry, they are merged into
a single mesh in the file.

```js
const exporter = new STLExporter();
const data = exporter.parse( mesh, { binary: true } );
```

```swift
let exporter = STLExporter()
let data = exporter.parse(mesh, STLExporter.Options(binary: true))
```

Defined in `Sources/ThreeExporters/STLExporter.swift` and module `ThreeExporters`.

