---
title: "TranspiledShader"
sidebar_label: "TranspiledShader"
description: "The result of translating a GLSL shader into Metal Shading Language."
---

```swift title="Declaration"
public struct TranspiledShader: Equatable, Sendable
```

The result of translating a GLSL shader into Metal Shading Language.

## Initializers

### init

```swift title="Declaration"
public init(
    msl: String,
    uniforms: [ShaderUniform],
    attributes: [ShaderAttribute],
    varyings: [ShaderVarying],
    functionName: String,
    samplers: [ShaderSampler] = [],
)
```

Creates the result of translating a shader.

- Parameters:
  - msl: The generated Metal Shading Language source.
  - uniforms: The uniforms declared by the shader.
  - attributes: The vertex attributes declared by the shader.
  - varyings: The varyings declared by the shader.
  - functionName: The name of the generated Metal entry point.
  - samplers: The sampler uniforms declared by the shader.

## Properties

### msl

```swift title="Declaration"
public let msl: String
```

The generated Metal Shading Language source.

### uniforms

```swift title="Declaration"
public let uniforms: [ShaderUniform]
```

The uniforms declared by the shader, in source order.

### attributes

```swift title="Declaration"
public let attributes: [ShaderAttribute]
```

The vertex attributes declared by the shader, in source order.

### varyings

```swift title="Declaration"
public let varyings: [ShaderVarying]
```

The varyings declared by the shader, in source order.

### samplers

```swift title="Declaration"
public let samplers: [ShaderSampler]
```

The sampler uniforms declared by the shader, in source order.

### functionName

```swift title="Declaration"
public let functionName: String
```

The name of the generated Metal entry point.

Defined in `Sources/ThreeShaderTranspiler/Backend/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

