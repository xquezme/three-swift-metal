---
title: "BokehDepthShader"
sidebar_label: "BokehDepthShader"
description: "Depth-pass shader used by the bokeh depth of field effect."
---

```swift title="Declaration"
public struct BokehDepthShader: Sendable
```

Depth-pass shader used by the bokeh depth of field effect.

```js
const depthMaterial = new ShaderMaterial( BokehDepthShader );
```

```swift
let depthMaterial = ShaderMaterial(parameters: .init(vertexShader: BokehDepthShader().vertexShader, fragmentShader: BokehDepthShader().fragmentShader, uniforms: BokehDepthShader().uniforms))
```

## Initializers

### init

```swift title="Declaration"
public init(
    name: String = "BokehDepthShader",
    uniforms: [String: Uniform]? = nil,
    vertexShader: String = BokehDepthShader.defaultVertexShader,
    fragmentShader: String = BokehDepthShader.defaultFragmentShader,
)
```

Creates the bokeh depth shader definition.

## Properties

### name

```swift title="Declaration"
public var name: String
```

The shader name.

### uniforms

```swift title="Declaration"
public var uniforms: [String: Uniform]
```

The shader uniforms.

### vertexShader

```swift title="Declaration"
public var vertexShader: String
```

The vertex shader source.

### fragmentShader

```swift title="Declaration"
public var fragmentShader: String
```

The fragment shader source.

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    varying float vViewZDepth;
```

The default vertex shader source.

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform float mNear;
```

The default fragment shader source.

### shader

```swift title="Declaration"
public var shader: ShaderPass.Shader
```

The shader definition wrapped for `ShaderPass`.

Defined in `Sources/ThreePostprocessing/Shaders/BokehDepthShader.swift` and module `ThreePostprocessing`.

