---
title: "ShaderVarying"
sidebar_label: "ShaderVarying"
description: "A varying declared at the top of a GLSL shader."
---

```swift title="Declaration"
public struct ShaderVarying: Equatable, Sendable
```

A varying declared at the top of a GLSL shader.

## Initializers

### init

```swift title="Declaration"
public init(name: String, type: ShaderValueType, arrayCount: Int = 1)
```

Creates varying metadata.

- Parameters:
  - name: The GLSL identifier of the varying.
  - type: The GLSL type of the varying.
  - arrayCount: The array length, or `1` for a non-array varying.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The GLSL identifier of the varying.

### type

```swift title="Declaration"
public let type: ShaderValueType
```

The GLSL type of the varying.

### arrayCount

```swift title="Declaration"
public let arrayCount: Int
```

The array length of the varying declaration, or `1` for non-array varyings.

Defined in `Sources/ThreeShaderTranspiler/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

