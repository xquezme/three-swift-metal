---
title: "ShaderAttribute"
sidebar_label: "ShaderAttribute"
description: "A vertex attribute declared at the top of a GLSL shader."
---

```swift title="Declaration"
public struct ShaderAttribute: Equatable, Sendable
```

A vertex attribute declared at the top of a GLSL shader.

## Initializers

### init

```swift title="Declaration"
public init(name: String, type: ShaderValueType, arrayCount: Int = 1)
```

Creates attribute metadata.

- Parameters:
  - name: The GLSL identifier of the attribute.
  - type: The GLSL type of the attribute.
  - arrayCount: The array length, or `1` for a non-array attribute.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The GLSL identifier of the attribute.

### type

```swift title="Declaration"
public let type: ShaderValueType
```

The GLSL type of the attribute.

### arrayCount

```swift title="Declaration"
public let arrayCount: Int
```

The array length of the attribute declaration, or `1` for non-array attributes.

Defined in `Sources/ThreeShaderTranspiler/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

