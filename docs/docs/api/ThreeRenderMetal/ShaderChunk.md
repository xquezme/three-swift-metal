---
title: "ShaderChunk"
sidebar_label: "ShaderChunk"
description: "Registry of shader chunks matching the Three.js ShaderChunk namespace."
---

```swift title="Declaration"
public enum ShaderChunk: Sendable
```

Registry of shader chunks matching the Three.js `ShaderChunk` namespace.

ThreeSwift stores Metal Shading Language chunks rather than GLSL source. Chunk names
mirror the Three.js keys used by built-in shader templates.

```js
const chunk = THREE.ShaderChunk.common;
```

```swift
let chunk = ShaderChunk["common"]
```

## Properties

### chunks

```swift title="Declaration"
public static let chunks: [String: String] = ShaderChunks.chunks
```

All registered MSL chunks.

## Subscripts

### subscript

```swift title="Declaration"
public static subscript(name: String) -> String?
```

Reads a named shader chunk.

Defined in `Sources/ThreeRenderMetal/Shaders/ShaderRegistries.swift` and module `ThreeRenderMetal`.

