---
title: "ColladaEffectProfileCommon"
sidebar_label: "ColladaEffectProfileCommon"
description: "A parsed profile_COMMON effect definition."
---

```swift title="Declaration"
public struct ColladaEffectProfileCommon: Sendable, Equatable
```

A parsed `profile_COMMON` effect definition.

## Properties

### surfaces

```swift title="Declaration"
public var surfaces: [String: ColladaEffectSurface] = [:]
```

Surfaces keyed by side identifier.

### samplers

```swift title="Declaration"
public var samplers: [String: ColladaEffectSampler] = [:]
```

Samplers keyed by side identifier.

### technique

```swift title="Declaration"
public var technique: ColladaEffectTechnique?
```

The effect technique.

### extra

```swift title="Declaration"
public var extra: ColladaEffectExtra?
```

The extra effect data.

Defined in `Sources/ThreeLoaders/Models/ColladaParser.swift` and module `ThreeLoaders`.

