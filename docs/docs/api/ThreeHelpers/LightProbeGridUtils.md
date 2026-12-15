---
title: "LightProbeGridUtils"
sidebar_label: "LightProbeGridUtils"
description: "Helpers for replacing sun lights with directional lights during light probing."
---

```swift title="Declaration"
public enum LightProbeGridUtils
```

Helpers for replacing sun lights with directional lights during light probing.

```js
const replacements = LightProbeGridUtils.replaceSunLights( scene );
LightProbeGridUtils.restoreSunLights( scene, replacements );
```

```swift
let replacements = LightProbeGridUtils.replaceSunLights(scene)
LightProbeGridUtils.restoreSunLights(scene, replacements)
```

## Nested Types

### Replacement

```swift title="Declaration"
public struct Replacement
```

A replaced sun light and its directional bake light.

#### Properties

##### sunLight

```swift title="Declaration"
public let sunLight: SunLight
```

The original sun light.

##### bakeLight

```swift title="Declaration"
public let bakeLight: DirectionalLight
```

The directional light used during baking.

## Methods

### replaceSunLights

```swift title="Declaration"
public static func replaceSunLights(_ scene: Scene) -> [Replacement]?
```

Replaces visible shadow-casting sun lights with fitted directional lights.

### restoreSunLights

```swift title="Declaration"
public static func restoreSunLights(_ scene: Scene, _ replacements: [Replacement])
```

Restores sun lights replaced by `replaceSunLights(_:)`.

Defined in `Sources/ThreeHelpers/Lights/LightProbeGridUtils.swift` and module `ThreeHelpers`.

