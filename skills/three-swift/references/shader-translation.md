# Shader translation

ThreeSwift's renderer is Metal-only. Shaders are Metal Shading Language (MSL) compiled at runtime by `MetalRenderer`.

## Built-in materials first

If the input uses `MeshBasicMaterial`, `MeshLambertMaterial`, `MeshPhongMaterial`, `MeshStandardMaterial`, `MeshPhysicalMaterial`, `MeshNormalMaterial`, `MeshToonMaterial`, or `PointsMaterial`, do not translate GLSL. Construct the material with the matching parameters; the renderer selects the built-in MSL shader variant.

## ShaderMaterial

`ShaderMaterial` and `RawShaderMaterial` accept the same GLSL uniforms/defines as Three.js. The package includes a pure-Swift GLSL-to-MSL translator covering the GLSL ES 3.00 language used by Three.js ShaderLib chunks and postprocessing shaders.

Supported language:

- Preprocessing: object-like and function-like `#define` (including argument substitution and nested macro expansion), `#undef`, nested `#ifdef`/`#ifndef`/`#if`/`#elif`/`#else` with integer expressions and `defined(...)`, and predefined macros through `ShaderTranspiler(defines:)`. `#include`, `#version`, `#extension`, and `#pragma` remain unsupported; assemble chunks before translating.
- Declarations: `uniform`, vertex `attribute`, `varying`, GLSL ES 3.00 top-level `in`/`out`, arrays, global and local `const`, precision qualifiers (ignored), `struct` definitions with fields and constructors, and `sampler2D`, `samplerCube`, `sampler3D`, and `sampler2DArray` uniform types.
- Types: `float`, `int`, `uint`, `bool`, `vec2`-`vec4`, `ivec2`-`ivec4`, `uvec2`-`uvec4`, `bvec2`-`bvec4`, `mat2`/`mat3`/`mat4`, non-square `mat2x3`-`mat4x3`, arrays, and user structs. `mat2x2`, `mat3x3`, and `mat4x4` are accepted as aliases.
- Expressions: arithmetic, comparison, logical, bitwise, shift, modulo, compound assignments (`+=`, `-=`, `*=`, `/=`, `%=`, shifts, bitwise), prefix/postfix increment/decrement, ternary `?:`, comma expressions, vector/matrix/struct constructors, array constructors and initializer lists, vector/matrix/array indexing, struct fields, and swizzles as rvalues and lvalues (including compound swizzle assignments such as `v.xy += ...`). Integer literals may use hexadecimal or `u` suffixes; float literals accept `f` suffixes and exponents.
- Statements: `if`/`else if`/`else`, block scopes, `for`, `while`, `do`-`while`, `switch`/`case`/`default`, `break`, `continue`, `return`, and fragment `discard`.
- Functions: prototypes and definitions, overloading by parameter types, `in`/`out`/`inout` and `const in` parameters, struct and array parameters, and return values. Recursive calls (direct or indirect) are rejected with a diagnostic because MSL functions cannot recurse. Functions that reference uniforms, stage inputs, varyings, outputs, or samplers receive the interface values through generated context parameters.
- GLSL ES 3.00 `in`/`out`: vertex `in` maps to attributes and vertex `out` to varyings; fragment `in` maps to varyings and a single `vec4` fragment `out` maps to the fragment return output. The `#version 300 es` directive and `ShaderMaterial` `glslVersion = GLSL3` remain rejected by the transpiler/material path with a diagnostic.
- Implicit conversions: integer to float promotion and scalar-to-vector broadcast in arithmetic, constructor, argument, return, and ternary conversions are made explicit in MSL.

Built-in functions:

- Math: `mix`, `clamp`, `saturate`, `step`, `smoothstep`, `min`, `max`, `abs`, `sign`, `floor`, `ceil`, `fract`, `round`, `trunc`, `mod`, `sqrt`, `inversesqrt`, `pow`, `exp`, `exp2`, `log`, `log2`, `sin`, `cos`, `tan`, `asin`, `acos`, `atan`/`atan2`, hyperbolic functions, `length`, `distance`, `dot`, `cross`, `normalize`, `reflect`, `refract`, `faceforward`, `modf`, `transpose`, `determinant`, and `inverse`.
- Vector predicates and helpers: `isnan`, `isinf`, `any`, `all`, `not`, `lessThan`, `lessThanEqual`, `greaterThan`, `greaterThanEqual`, `equal`, and `notEqual`. Boolean `mix` selectors emit MSL `select`.
- Texture and derivatives: `texture2D`, `texture`, `textureLod`, `texture2DLod`, `textureCube`, `textureCubeLod`, `textureGrad`, `textureSize`, `texelFetch`, `dFdx`, `dFdy`, and `fwidth`. Derivative functions are fragment-only. Samplers are emitted as Metal texture and sampler parameters using declaration-order indices among all sampler uniforms; only referenced samplers are emitted as function parameters.
- MSL lacks direct equivalents for a few GLSL operations: `mod` emits a generated `three_mod` helper, `inverse` emits generated `three_inverse` helpers for square matrices, `inversesqrt` maps to `rsqrt`, `atan(y, x)` maps to `atan2`, and `dFdx`/`dFdy` map to `dfdx`/`dfdy`. Helper definitions are emitted only when used.

Translation rules:

- `uniform <type> <name>;` declarations are emitted into a `ThreeUniforms` struct passed at `[[buffer(0)]]` and exposed through `TranspiledShader.uniforms`; array uniforms include their `arrayCount`, and `ThreeUniforms` uses `array<T, N>` fields. Sampler uniforms are omitted from `ThreeUniforms` and exposed through `TranspiledShader.samplers`.
- Vertex `attribute <type> <name>;` declarations are emitted into a `ThreeAttributes` struct passed with `[[stage_in]]` and exposed through `TranspiledShader.attributes`.
- `varying <type> <name>;` declarations are emitted into `ThreeVaryings`; vertex shaders write them through `ThreeVertexOutput` alongside `position [[position]]`, and fragment shaders read them from `ThreeVaryings` with `[[stage_in]]`. They are exposed through `TranspiledShader.varyings`.
- `transpileVertex` / `transpileFragment` return `TranspiledShader` metadata (MSL, uniforms, attributes, varyings, samplers, function name); `translateVertex` / `translateFragment` return the MSL string.
- `gl_FragColor` / `gl_FragData[0]` and declared fragment `out` variables are translated to the fragment `float4` output; vertex shaders without varyings keep `vertex float4 vertex_main()`, and vertex shaders with varyings return `ThreeVertexOutput`.
- `ShaderValueType` metadata covers all built-in scalar, vector, matrix, and sampler types; `ShaderUniform`, `ShaderAttribute`, and `ShaderVarying` carry `arrayCount` for array declarations.

Remaining unsupported constructs produce a diagnostic with source location: `gl_FragCoord`, `gl_FrontFacing`, `gl_PointCoord`, `gl_FragDepth`, `gl_VertexID`, and `gl_InstanceID` built-in variables; `#include`/`#version`/`#extension`/`#pragma`; struct uniforms and struct interface variables; sampler arrays and sampler function parameters; multidimensional arrays; array return types; `gl_FragData` indices above `0`; multiple fragment outputs; global non-const variable declarations; multiple declarators per statement; and double-precision types.

When a shader cannot be translated, migrate it manually to MSL using `MetalShaderMaterial`, which accepts MSL source plus the same uniform dictionary.

## onBeforeCompile

`material.onBeforeCompile` receives a shader source object. The closure mutates the vertex/fragment GLSL string exactly as in Three.js; the modified source is then translated. `customProgramCacheKey` still controls program caching.

## Color management and output

- Uniform colors are linear-sRGB working space, matching Three.js `ColorManagement`.
- Tone mapping (`toneMapping`) and output color space (`outputColorSpace`) are applied in the fragment shader epilogue like Three.js, so custom shaders get them for free unless `toneMapped = false`.
- sRGB textures are marked with `colorSpace = SRGBColorSpace`; the sampler state handles sRGB decode.

## Shader compiling errors

Shader compile failures throw `ThreeError.shaderCompilation(material:defines:message:)` with the MSL source location mapped back to the translated file and defines. Include the material name, defines JSON, and generated MSL when reporting a bug.
