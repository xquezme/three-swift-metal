---
title: "ColladaEffectParameterTexture"
sidebar_label: "ColladaEffectParameterTexture"
description: "A parsed texture extra block."
---

```swift title="Declaration"
public struct ColladaEffectParameterTexture: Sendable, Equatable
```

A parsed texture extra block.

## Properties

### technique

```swift title="Declaration"
public var technique: ColladaEffectTextureTechnique = ColladaEffectTextureTechnique()
```

The texture transform technique values.

### bump

```swift title="Declaration"
public var bump: ColladaEffectExtraTechniqueBump?
```

The bump texture data.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

