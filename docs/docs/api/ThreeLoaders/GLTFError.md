---
title: "GLTFError"
sidebar_label: "GLTFError"
description: "An error raised while parsing a glTF or GLB asset."
---

```swift title="Declaration"
public enum GLTFError: Error, LocalizedError, Sendable, Equatable
```

An error raised while parsing a glTF or GLB asset.

```js
try {
  const gltf = await loader.parseAsync( data, path );
} catch ( error ) {
  console.error( error.message );
}
```

```swift
do {
    let gltf = try await loader.parseAsync(data, path)
} catch {
    print(error.localizedDescription)
}
```

## Enumeration Cases

### invalidContainer

```swift title="Declaration"
case invalidContainer(String)
```

The container header, version, length, or chunk layout is invalid.

### unsupportedVersion

```swift title="Declaration"
case unsupportedVersion(String)
```

The asset declares an unsupported glTF or GLB version.

### malformedJSON

```swift title="Declaration"
case malformedJSON(String)
```

The JSON payload could not be decoded or parsed.

### missingResource

```swift title="Declaration"
case missingResource(String)
```

A referenced external resource could not be loaded.

### invalidData

```swift title="Declaration"
case invalidData(String)
```

A glTF structure or numeric range is malformed or incomplete.

### unsupportedExtension

```swift title="Declaration"
case unsupportedExtension(String)
```

An extension is required but not supported by this loader.

### unsupportedFeature

```swift title="Declaration"
case unsupportedFeature(String)
```

A feature is present in the asset but not implemented by this loader.

### imageDecodingFailed

```swift title="Declaration"
case imageDecodingFailed(String)
```

Image bytes could not be decoded into an image source.

## Properties

### message

```swift title="Declaration"
public var message: String
```

A human-readable description of the error.

### errorDescription

```swift title="Declaration"
public var errorDescription: String?
```

The localized description of the error.

Defined in `Sources/ThreeLoaders/Models/GLTFLoader.swift` and module `ThreeLoaders`.

