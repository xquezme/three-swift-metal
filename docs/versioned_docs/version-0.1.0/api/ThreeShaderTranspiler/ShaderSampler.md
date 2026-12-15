---
title: "ShaderSampler"
sidebar_label: "ShaderSampler"
description: "A sampler declared at the top of a GLSL shader."
---

```swift title="Declaration"
public struct ShaderSampler: Equatable, Sendable
```

A sampler declared at the top of a GLSL shader.

## Initializers

### init

```swift title="Declaration"
public init(name: String)
```

Creates sampler metadata.

- Parameter name: The GLSL identifier of the sampler.

## Properties

### name

```swift title="Declaration"
public let name: String
```

The GLSL identifier of the sampler.

Defined in `Sources/ThreeShaderTranspiler/ShaderInterface.swift` and module `ThreeShaderTranspiler`.

