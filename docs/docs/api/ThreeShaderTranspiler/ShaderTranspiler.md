---
title: "ShaderTranspiler"
sidebar_label: "ShaderTranspiler"
description: "Translates the supported GLSL ES 3.00 shader language into Metal Shading Language."
---

```swift title="Declaration"
public struct ShaderTranspiler: Sendable
```

Translates the supported GLSL ES 3.00 shader language into Metal Shading Language.

The translator covers the shader language used by Three.js ShaderLib chunks and
postprocessing shaders: object-like and function-like `#define`/`#undef` with
nested `#ifdef`/`#ifndef`/`#if`/`#elif`/`#else` conditionals, top-level `uniform`,
vertex `attribute`, `varying`, and GLSL ES 3.00 `in`/`out` declarations, arrays,
structs, global and local `const`, full scalar/vector/matrix and sampler types,
user functions with prototypes and `in`/`out`/`inout` parameters, `if`/`else`,
`for`/`while`/`do`-`while`, `switch`, `break`/`continue`, `return`, fragment
`discard`, ternary and comma expressions, compound assignments, swizzle and index
lvalues, and GLSL built-in math, vector, texture, and derivative functions mapped
to Metal. Unsupported constructs fail with a source location in
`ShaderTranspilerError`; recursive functions are reported with a diagnostic.

## Initializers

### init

```swift title="Declaration"
public init(defines: [String: String] = [:])
```

Creates a transpiler with optional predefined object-like macros.

Predefined macros are active before the shader source is processed and can be
overridden with `#define` or removed with `#undef`.

- Parameter defines: Macro names and replacement text available at the start of
  translation. Defaults to an empty dictionary.

## Methods

### translateFragment

```swift title="Declaration"
public func translateFragment(_ source: String) throws -> String
```

Translates a GLSL ES 3.00 fragment shader into Metal Shading Language.

The source may use object-like and function-like `#define`/`#undef` and nested
`#ifdef`/`#ifndef`/`#if`/`#elif`/`#else` directives, and must define `void main()`
and assign a `vec4` to `gl_FragColor`, `gl_FragData[0]`, or a declared fragment
`out` variable. The emitted source includes the Metal standard library and
`using namespace metal;`, defines `fragment float4 fragment_main()`, and emits
user functions and struct definitions before the entry point.

- Parameter source: GLSL ES 3.00 fragment shader source.
- Returns: Metal Shading Language source defining `fragment_main`.
- Throws: `ShaderTranspilerError` describing a lexer, parser, type, or
  unsupported-construct failure with a 1-based source location.

### transpileFragment

```swift title="Declaration"
public func transpileFragment(_ source: String) throws -> TranspiledShader
```

Translates a GLSL ES 3.00 fragment shader and returns its interface metadata.

Global `uniform` and `varying` declarations are parsed into named Metal structs:
non-sampler uniforms are passed through `ThreeUniforms` at buffer 0, and varyings
are read from `ThreeVaryings` through the stage input. Declared sampler uniforms
(`sampler2D`, `samplerCube`, `sampler3D`, and `sampler2DArray`) are reported in
`samplers` and `uniforms`; function parameters are emitted only for samplers
referenced by texture calls, with texture and sampler indices following
declaration order among all sampler uniforms. Array declarations include their
`arrayCount`. Fragment `attribute` declarations are rejected.

- Parameter source: GLSL ES 3.00 fragment shader source.
- Returns: The generated Metal source and the declared uniform, varying, and
  sampler metadata.
- Throws: `ShaderTranspilerError` describing a lexer, parser, type, or
  unsupported-construct failure with a 1-based source location.

### translateVertex

```swift title="Declaration"
public func translateVertex(_ source: String) throws -> String
```

Translates a GLSL ES 3.00 vertex shader into Metal Shading Language.

The source may use object-like and function-like `#define`/`#undef` and nested
`#ifdef`/`#ifndef`/`#if`/`#elif`/`#else` directives, and must define `void main()`
and assign a `vec4` to `gl_Position`. The emitted source includes the Metal
standard library and `using namespace metal;`, and defines
`vertex float4 vertex_main()`. When the shader declares varyings (including
GLSL ES 3.00 `out` declarations), it defines
`vertex ThreeVertexOutput vertex_main(...)` with `position [[position]]` and the
varying fields.

- Parameter source: GLSL ES 3.00 vertex shader source.
- Returns: Metal Shading Language source defining `vertex_main`.
- Throws: `ShaderTranspilerError` describing a lexer, parser, type, or
  unsupported-construct failure with a 1-based source location.

### transpileVertex

```swift title="Declaration"
public func transpileVertex(_ source: String) throws -> TranspiledShader
```

Translates a GLSL ES 3.00 vertex shader and returns its interface metadata.

Global `uniform`, `attribute`, and `varying` declarations (and GLSL ES 3.00
top-level `in`/`out` declarations) are parsed into named Metal structs:
attributes are passed through `ThreeAttributes` with stage input, non-sampler
uniforms through `ThreeUniforms` at buffer 0, and varyings are written to
`ThreeVertexOutput` alongside `position [[position]]`. Declared sampler uniforms
are reported in `samplers` and `uniforms`; function parameters are emitted only
for samplers referenced by texture calls, with texture and sampler indices
following declaration order among all sampler uniforms. Array declarations
include their `arrayCount`.

- Parameter source: GLSL ES 3.00 vertex shader source.
- Returns: The generated Metal source and the declared uniform, attribute,
  varying, and sampler metadata.
- Throws: `ShaderTranspilerError` describing a lexer, parser, type, or
  unsupported-construct failure with a 1-based source location.

Defined in `Sources/ThreeShaderTranspiler/Core/ShaderTranspiler.swift` and module `ThreeShaderTranspiler`.

