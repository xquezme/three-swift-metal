---
title: "MaterialXUtils"
sidebar_label: "MaterialXUtils"
description: "Utility helpers shared by MaterialX node translation."
---

```swift title="Declaration"
public enum MaterialXUtils: Sendable
```

Utility helpers shared by MaterialX node translation.

```js
normalizeSpaceName( ' WORLD ' );
```

```swift
MaterialXUtils.normalizeSpaceName(" WORLD ")
```

## Properties

### TEXTURE_ADDRESS_MODE_WRAPPING

```swift title="Declaration"
public static let TEXTURE_ADDRESS_MODE_WRAPPING: [String: TextureWrapping] = [
    "constant": ClampToEdgeWrapping,
    "clamp": ClampToEdgeWrapping,
    "periodic": RepeatWrapping,
    "mirror": MirroredRepeatWrapping,
]
```

Texture wrapping modes keyed by MaterialX address mode name.

## Methods

### normalizeSpaceName

```swift title="Declaration"
public static func normalizeSpaceName(_ value: String?, fallback: String = "world") -> String
```

Normalizes a MaterialX space name to `world` or `object`.

### isBooleanNode

```swift title="Declaration"
public static func isBooleanNode(_ nodeType: String?, isOperatorNode: Bool = false, op: String = "") -> Bool
```

Returns whether a node type or operator produces a boolean value.

### toBooleanNode

```swift title="Declaration"
public static func toBooleanNode(_ value: CGFloat?) -> Bool
```

Converts a value to a boolean using MaterialX node semantics.

### getComponentCountForType

```swift title="Declaration"
public static func getComponentCountForType(_ type: String) -> Int
```

Returns the component count for a MaterialX type name.

### toVec3Channels

```swift title="Declaration"
public static func toVec3Channels(_ input: Vector4) -> Vector3
```

Returns the first three channels of a vector input.

### resolveTextureAddressMode

```swift title="Declaration"
public static func resolveTextureAddressMode(_ value: String?) -> String?
```

Normalizes a raw texture address mode attribute, defaulting to `periodic`.

Defined in `Sources/ThreeLoaders/MaterialX/MaterialXUtils.swift` and module `ThreeLoaders`.

