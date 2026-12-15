---
title: "ShaderUniform"
sidebar_label: "ShaderUniform"
description: "A uniform declared at the top of a GLSL shader."
---

```swift title="Declaration"
public struct ShaderUniform: Equatable, Sendable
```

A uniform declared at the top of a GLSL shader.

## Initializers

### init

```swift title="Declaration"
public init(name: String, type: ShaderValueType, arrayCount: Int = 1)
```

Creates uniform metadata.

- Parameters:
  - name: The GLSL identifier of the uniform.
  - type: The GLSL type of the uniform.
  - arrayCount: The array length, or `1` for a non-array uniform.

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

Defined in `Sources/ThreeShaderTranspiler/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

