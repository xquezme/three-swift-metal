---
title: "TechnicolorPass"
sidebar_label: "TechnicolorPass"
description: "A post-processing pass that applies the two-strip technicolor look."
---

```swift title="Declaration"
public final class TechnicolorPass: ShaderPass
```

A post-processing pass that applies the two-strip technicolor look.

```js
composer.addPass( new ShaderPass( TechnicolorShader ) );
```

```swift
composer.addPass(TechnicolorPass())
```

## Initializers

### init

```swift title="Declaration"
public init()
```

Creates a technicolor pass.

Defined in `Sources/ThreePostprocessing/Shaders/TechnicolorShader.swift` and module `ThreePostprocessing`.

