---
title: "Compatibility"
sidebar_label: "Compatibility"
description: "Compatibility capabilities queried through WebGLNodesHandler.hasCompatibility(_:)."
---

```swift title="Declaration"
public enum Compatibility: Sendable
```

Compatibility capabilities queried through `WebGLNodesHandler.hasCompatibility(_:)`.

```js
const supported = renderer.hasCompatibility( THREE.Compatibility.TEXTURE_COMPARE );
```

```swift
let supported = handler.hasCompatibility(Compatibility.TEXTURE_COMPARE)
```

## Properties

### TEXTURE_COMPARE

```swift title="Declaration"
public static let TEXTURE_COMPARE = "depthTextureCompare"
/// Swift-style alias for `TEXTURE_COMPARE`.
```

Depth texture comparison sampling.

### textureCompare

```swift title="Declaration"
public static let textureCompare = "depthTextureCompare"
}
```

Defined in `Sources/ThreeNodes/Nodes/WebGLNodesHandler.swift` and module `ThreeNodes`.

