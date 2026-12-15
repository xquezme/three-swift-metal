---
title: "ThreeShaderTranspiler"
sidebar_label: "ThreeShaderTranspiler"
description: "Public API reference for the ThreeShaderTranspiler module."
---

Public API reference for `ThreeShaderTranspiler`. GLSL ES 3.00 subset to Metal Shading Language translator.

## Types

- [`ShaderAttribute`](ShaderAttribute.md) — A vertex attribute declared at the top of a GLSL shader.
- [`ShaderSampler`](ShaderSampler.md) — A sampler declared at the top of a GLSL shader.
- [`ShaderStage`](ShaderStage.md) — The pipeline stage of a GLSL shader.
- [`ShaderTranspiler`](ShaderTranspiler.md) — Translates the supported GLSL ES 3.00 shader language into Metal Shading Language.
- [`ShaderTranspilerError`](ShaderTranspilerError.md) — A diagnostic produced while translating a GLSL shader to Metal Shading Language.
- [`ShaderUniform`](ShaderUniform.md) — A uniform declared at the top of a GLSL shader.
- [`ShaderValueType`](ShaderValueType.md) — The GLSL value types supported in shader interface declarations.
- [`ShaderVarying`](ShaderVarying.md) — A varying declared at the top of a GLSL shader.
- [`TranspiledShader`](TranspiledShader.md) — The result of translating a GLSL shader into Metal Shading Language.
