---
title: "DRACOExporter"
sidebar_label: "DRACOExporter"
description: "An exporter to compress geometry with the Draco library."
---

```swift title="Declaration"
public final class DRACOExporter
```

An exporter to compress geometry with the Draco library.

Standalone files contain vertex positions, normals, tex coords, and colors.
They do not contain materials, textures, animation, or node hierarchies.

The native encoder writes sequential Draco bitstreams for triangular meshes
and point clouds. The `encoderMethod` option is accepted for parity, but the
bitstream declares sequential encoding because edgebreaker encoding is not
implemented. Attributes use quantization, delta prediction, and rANS symbol
coding. The speed options tune the symbol compression level.

```js
const exporter = new DRACOExporter();
const data = await exporter.parseAsync( mesh, options );
```

```swift
let exporter = DRACOExporter()
let data = try await exporter.parseAsync(mesh, options)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable, Equatable
```

Export options of `DRACOExporter`.

```js
const options = {
  encodeSpeed: 5,
  decodeSpeed: 5,
  encoderMethod: DRACOExporter.MESH_EDGEBREAKER_ENCODING,
  quantization: [ 16, 8, 8, 8, 8 ],
  exportUvs: true,
  exportNormals: true,
  exportColor: false
};
```

```swift
var options = DRACOExporter.Options()
options.quantization = [16, 8, 8, 8, 8]
options.exportColor = true
```

#### Properties

##### decodeSpeed

```swift title="Declaration"
public var decodeSpeed: Int
```

Decode speed setting from 0 (slowest compression) to 10 (fast).

The encoder uses the larger of the encode and decode speeds.

##### encodeSpeed

```swift title="Declaration"
public var encodeSpeed: Int
```

Encode speed setting from 0 (slowest compression) to 10 (fast).

The encoder uses the larger of the encode and decode speeds.

##### encoderMethod

```swift title="Declaration"
public var encoderMethod: Int
```

Encoding method identifier.

The native encoder writes sequential bitstreams for both method
values.

##### quantization

```swift title="Declaration"
public var quantization: [Int]
```

Quantization bit counts in attribute type order.

The order is position, normal, color, tex coord, generic. A missing
entry or a value of zero encodes the float attribute without
quantization.

##### exportUvs

```swift title="Declaration"
public var exportUvs: Bool
```

Whether to export texture coordinates.

##### exportNormals

```swift title="Declaration"
public var exportNormals: Bool
```

Whether to export normals.

##### exportColor

```swift title="Declaration"
public var exportColor: Bool
```

Whether to export colors.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a new Draco exporter.

## Properties

### MESH_EDGEBREAKER_ENCODING

```swift title="Declaration"
nonisolated public static let MESH_EDGEBREAKER_ENCODING = 1
```

Edgebreaker encoding identifier.

The native encoder currently writes sequential bitstreams for both
values. The bitstream header declares sequential encoding.

### MESH_SEQUENTIAL_ENCODING

```swift title="Declaration"
nonisolated public static let MESH_SEQUENTIAL_ENCODING = 0
```

Sequential encoding identifier.

### POINT_CLOUD

```swift title="Declaration"
nonisolated public static let POINT_CLOUD = 0
```

Point cloud geometry type identifier.

### TRIANGULAR_MESH

```swift title="Declaration"
nonisolated public static let TRIANGULAR_MESH = 1
```

Triangular mesh geometry type identifier.

### POINT_CLOUD_ENCODING

```swift title="Declaration"
nonisolated public static let POINT_CLOUD_ENCODING = 0
```

Point cloud encoding identifier.

This value equals `POINT_CLOUD`, and the sequential encoder uses it for
point cloud bitstreams.

### INVALID

```swift title="Declaration"
nonisolated public static let INVALID = -1
```

Invalid attribute type identifier.

### POSITION

```swift title="Declaration"
nonisolated public static let POSITION = 0
```

Position attribute identifier.

### NORMAL

```swift title="Declaration"
nonisolated public static let NORMAL = 1
```

Normal attribute identifier.

### COLOR

```swift title="Declaration"
nonisolated public static let COLOR = 2
```

Color attribute identifier.

### TEX_COORD

```swift title="Declaration"
nonisolated public static let TEX_COORD = 3
```

Texture coordinate attribute identifier.

### GENERIC

```swift title="Declaration"
nonisolated public static let GENERIC = 4
```

Generic attribute identifier.

## Methods

### parseAsync

```swift title="Declaration"
public func parseAsync(_ object: Object3D, _ options: Options = Options()) async throws -> Data
```

Parses the given mesh or point cloud and generates the Draco output.

```js
const exporter = new DRACOExporter();
const data = await exporter.parseAsync( mesh, options );
```

```swift
let exporter = DRACOExporter()
let data = try await exporter.parseAsync(mesh, options)
```

### parseAsync (2)

```swift title="Declaration"
public func parseAsync(object: Object3D, options: Options = Options()) async throws -> Data
```

Parses the given mesh or point cloud and generates the Draco output.

```js
const exporter = new DRACOExporter();
const data = await exporter.parseAsync( mesh, options );
```

```swift
let exporter = DRACOExporter()
let data = try await exporter.parseAsync(object: mesh, options: options)
```

### parse

```swift title="Declaration"
public func parse() throws -> Data
```

Defined in `Sources/ThreeLoaders/Core/DRACOExporter.swift` and module `ThreeLoaders`.

