---
title: "LightProbeGenerator"
sidebar_label: "LightProbeGenerator"
description: "Generates spherical-harmonic light probes from cube environments."
---

```swift title="Declaration"
public enum LightProbeGenerator
```

Generates spherical-harmonic light probes from cube environments.

```js
const probe = LightProbeGenerator.fromCubeTexture( cubeTexture );
```

```swift
let probe = try LightProbeGenerator.fromCubeTexture(cubeTexture)
```

## Methods

### fromCubeTexture

```swift title="Declaration"
public static func fromCubeTexture(_ cubeTexture: CubeTexture) throws -> LightProbe
```

### fromCubeRenderTarget

```swift title="Declaration"
public static func fromCubeRenderTarget(
    _ renderer: MetalRenderer,
    _ cubeRenderTarget: MetalCubeRenderTarget,
) async throws -> LightProbe
```

Defined in `Sources/ThreeHelpers/Generators/LightProbeGenerator.swift` and module `ThreeHelpers`.

