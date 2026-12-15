---
title: "Transpiler"
sidebar_label: "Transpiler"
description: "Transpiles GLSL shader source into Metal Shading Language."
---

```swift title="Declaration"
public struct Transpiler: Sendable
```

Transpiles GLSL shader source into Metal Shading Language.

```js
const transpiler = new Transpiler( decoder, encoder );
const output = transpiler.parse( glslSource );
```

```swift
let transpiler = Transpiler()
let output = try transpiler.parse(glslSource)
```

## Initializers

### init

```swift title="Declaration"
public init()
```

## Methods

### parse

```swift title="Declaration"
public func parse(_ source: String, stage: ShaderStage = .fragment) throws -> String
```

Parses shader source and returns Metal Shading Language source.

Defined in `Sources/ThreeShaderTranspiler/Backend/Transpiler.swift` and module `ThreeShaderTranspiler`.

