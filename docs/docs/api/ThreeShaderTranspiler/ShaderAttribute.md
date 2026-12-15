---
title: "ShaderAttribute"
sidebar_label: "ShaderAttribute"
description: "A vertex attribute declared at the top of a GLSL shader."
---

```swift title="Declaration"
public struct ShaderAttribute: Equatable, Sendable
```

A vertex attribute declared at the top of a GLSL shader.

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

Defined in `Sources/ThreeShaderTranspiler/Backend/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

