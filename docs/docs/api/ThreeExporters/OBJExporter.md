---
title: "OBJExporter"
sidebar_label: "OBJExporter"
description: "An exporter for OBJ."
---

```swift title="Declaration"
public final class OBJExporter
```

An exporter for OBJ.

`OBJExporter` exports geometry data only. Materials are referenced by name with
`usemtl`, but no MTL file is written.

```js
const exporter = new OBJExporter();
const data = exporter.parse( scene );
```

```swift
let exporter = OBJExporter()
let data = exporter.parse(scene)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a new OBJ exporter.

## Methods

### parse

```swift title="Declaration"
public func parse(_ object: Object3D) -> String
```

Parses the given 3D object and generates the OBJ output.

If the 3D object is composed of multiple children and geometry, they are merged into
a single mesh in the file. The object's world matrices are read as-is, matching the
Three.js exporter.

```js
const exporter = new OBJExporter();
const data = exporter.parse( scene );
```

```swift
let exporter = OBJExporter()
let data = exporter.parse(scene)
```

Defined in `Sources/ThreeExporters/Formats/OBJExporter.swift` and module `ThreeExporters`.

