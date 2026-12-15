---
title: "ShaderUniform"
sidebar_label: "ShaderUniform"
description: "A uniform declared at the top of a GLSL shader."
---

```swift title="Declaration"
public struct ShaderUniform: Equatable, Sendable
```

A uniform declared at the top of a GLSL shader.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The GLSL identifier of the uniform.

### type

```swift title="Declaration"
public let type: ShaderValueType
```

The GLSL type of the uniform.

### arrayCount

```swift title="Declaration"
public let arrayCount: Int
```

The array length of the uniform declaration, or `1` for non-array uniforms.

Defined in `Sources/ThreeShaderTranspiler/Backend/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

