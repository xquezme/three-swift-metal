---
title: "USDComposer"
sidebar_label: "USDComposer"
description: "Composes a scene graph from parsed USD data."
---

```swift title="Declaration"
public final class USDComposer
```

Composes a scene graph from parsed USD data.

Handles reference and payload resolution, variant selection, transforms,
geometry, materials, textures, cameras, lights, skeletons, and animation.

```js
const composer = new USDComposer( manager );
const group = composer.compose( parsedData );
```

```swift
let composer = USDComposer(manager)
let group = composer.compose(parsedData)
```

## Initializers

### init

```swift title="Declaration"
public init(_ manager: LoadingManager? = nil)
```

Creates a composer with an optional loading manager.

## Properties

### manager

```swift title="Declaration"
public let manager: LoadingManager?
```

The loading manager used for texture requests.

### imageLoader

```swift title="Declaration"
public let imageLoader: ImageLoader
```

The image loader used to load texture assets.

### textureCache

```swift title="Declaration"
public var textureCache: [String: Texture] = [:]
```

Cached textures keyed by file path or connection cache key.

### texturePromises

```swift title="Declaration"
public private(set) var texturePromises: [Task<Void, Never>] = []
```

Texture loading tasks started by composition.

### specsByPath

```swift title="Declaration"
public var specsByPath: [String: USDASpec] = [:]
```

Specs keyed by absolute prim or property path.

### assets

```swift title="Declaration"
public var assets: [String: Any] = [:]
```

Referenced asset data keyed by path.

### externalVariantSelections

```swift title="Declaration"
public var externalVariantSelections: [String: String] = [:]
```

External variant selections keyed by variant set name.

### basePath

```swift title="Declaration"
public var basePath: String = ""
```

Base path used to resolve relative references.

## Methods

### compose

```swift title="Declaration"
public func compose(
    _ parsedData: USDAParsedData,
    _ assets: [String: Any] = [:],
    _ variantSelections: [String: String] = [:],
    _ basePath: String = "",
) -> Group
```

Composes a scene graph from parsed USD data.

- Parameters:
  - parsedData: Specs produced by `USDAParser` or `USDCParser`.
  - assets: Referenced parsed data or texture data keyed by path.
  - variantSelections: External variant selections keyed by set name.
  - basePath: Base path for relative references.
- Returns: A group that contains the composed scene graph.

### compose (2)

```swift title="Declaration"
public func compose(
    _ parsedData: USDAParsedData,
    assets: [String: Any],
    variantSelections: [String: String] = [:],
    basePath: String = "",
) -> Group
```

Composes a scene graph using labeled arguments.

### applyTransform

```swift title="Declaration"
public func applyTransform(
    _ object: Object3D,
    _ fields: USDASpecFields,
    _ attrs: [String: USDAFieldValue] = [:],
)
```

Applies USD transform operations to an object.

- Parameters:
  - object: The object to transform.
  - fields: The prim fields that contain the transform op order.
  - attrs: The resolved attribute values that contain transform ops.

### applyTransform (2)

```swift title="Declaration"
public func applyTransform(
    _ object: Object3D,
    fields: USDASpecFields,
    attrs: [String: USDAFieldValue] = [:],
)
```

Applies USD transform operations using labeled arguments.

### _resolveAttributeValue

```swift title="Declaration"
public func _resolveAttributeValue(
    _ path: String,
    _ visited: Set<String> = [],
) -> USDAFieldValue?
```

Resolves an attribute value by following connections before fallback values.

### _getAttributes

```swift title="Declaration"
public func _getAttributes(_ path: String) -> [String: USDAFieldValue]
```

Returns resolved attributes for a prim path.

### _getMaterialBindingSpec

```swift title="Declaration"
public func _getMaterialBindingSpec(_ primPath: String) -> USDASpec?
```

Returns the material binding relationship spec for a prim.

### _getMaterialBindingTarget

```swift title="Declaration"
public func _getMaterialBindingTarget(_ primPath: String) -> String?
```

Returns the resolved material binding target for a prim.

### _createTextureFromData

```swift title="Declaration"
public func _createTextureFromData(
    _ data: Any,
    _ textureAttrs: [String: USDAFieldValue]? = nil,
    _ transformAttrs: [String: USDAFieldValue]? = nil,
) -> Texture?
```

Creates a texture from raw data or a URL string.

Defined in `Sources/ThreeLoaders/Models/USDComposer.swift` and module `ThreeLoaders`.

