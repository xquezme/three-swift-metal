---
title: "EXRExporter"
sidebar_label: "EXRExporter"
description: "An exporter for EXR."
---

```swift title="Declaration"
public final class EXRExporter
```

An exporter for EXR.

The exporter writes scanline OpenEXR files with A, B, G, and R channels from
`DataTexture` inputs holding `FloatType` or `HalfFloatType` RGBA data.
Output may be half or full precision. Uncompressed, RLE, ZIPS, and ZIP
compression are implemented; PIZ throws `EXRExportError.unsupportedCompression`.

```js
const exporter = new EXRExporter();
const result = await exporter.parse( dataTexture, { type: FloatType } );
```

```swift
let exporter = EXRExporter()
let result = try await exporter.parse(dataTexture, EXRExporter.Options(type: FloatType))
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable, Equatable
```

Export options of `EXRExporter`.

```js
const options = { type: FloatType, compression: ZIP_COMPRESSION, textureIndex: 0 };
```

```swift
var options = EXRExporter.Options(type: FloatType, compression: ZIP_COMPRESSION)
options.textureIndex = 0
```

#### Initializers

##### init

```swift title="Declaration"
public init(
    type: TextureDataType = HalfFloatType,
    compression: EXRCompression = ZIP_COMPRESSION,
    textureIndex: Int = 0
)
```

Creates export options for `EXRExporter`.

#### Properties

##### type

```swift title="Declaration"
public var type: TextureDataType
```

Output sample type: `HalfFloatType` (default) or `FloatType`.

##### compression

```swift title="Declaration"
public var compression: EXRCompression
```

Compression method. The default is `ZIP_COMPRESSION`.

##### textureIndex

```swift title="Declaration"
public var textureIndex: Int
```

Texture index for multi-texture render targets. Kept for API parity;
data texture exports always use the supplied texture.

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a new EXR exporter.

## Methods

### parse

```swift title="Declaration"
public func parse(_ texture: Texture, _ options: Options = Options()) async throws -> Data
```

Parses the given data texture and generates the EXR output.

```js
const exporter = new EXRExporter();
const result = await exporter.parse( dataTexture, { type: FloatType } );
```

```swift
let exporter = EXRExporter()
let result = try await exporter.parse(dataTexture, EXRExporter.Options(type: FloatType))
```

### parse (2)

```swift title="Declaration"
public func parse(texture: Texture, options: Options = Options()) async throws -> Data
```

Parses the given data texture and generates the EXR output.

```js
const exporter = new EXRExporter();
const result = await exporter.parse( dataTexture, options );
```

```swift
let exporter = EXRExporter()
let result = try await exporter.parse(texture: dataTexture, options: options)
```

### parseAsync

```swift title="Declaration"
public func parseAsync(_ texture: Texture, _ options: Options = Options()) async throws -> Data
```

Asynchronously parses the given data texture and returns the EXR bytes.

```js
const exporter = new EXRExporter();
const result = await exporter.parse( dataTexture, options );
```

```swift
let exporter = EXRExporter()
let result = try await exporter.parseAsync(dataTexture, options)
```

### parseAsync (2)

```swift title="Declaration"
public func parseAsync(texture: Texture, options: Options = Options()) async throws -> Data
```

Asynchronously parses the given data texture and returns the EXR bytes.

```js
const exporter = new EXRExporter();
const result = await exporter.parse( dataTexture, options );
```

```swift
let exporter = EXRExporter()
let result = try await exporter.parseAsync(texture: dataTexture, options: options)
```

Defined in `Sources/ThreeExporters/EXRExporter.swift` and module `ThreeExporters`.

