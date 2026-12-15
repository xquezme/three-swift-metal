---
title: "ToneMapping"
sidebar_label: "ToneMapping"
description: "The tone mapping operator applied to rendered output."
---

```swift title="Declaration"
public enum ToneMapping: Int, Sendable, Hashable, CaseIterable
```

The tone mapping operator applied to rendered output.

Raw values match the Three.js `ToneMapping` constants. Assign a value to
`MetalRenderer.toneMapping` and set `MetalRenderer.toneMappingExposure` to
scale scene radiance before tone mapping. Materials with `toneMapped = false`
bypass the operator.

```js
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.0;
```

```swift
renderer.toneMapping = ACESFilmicToneMapping
renderer.toneMappingExposure = 1.0
```

## Enumeration Cases

### noToneMapping

```swift title="Declaration"
case noToneMapping = 0
```

No tone mapping; linear radiance is written directly.

### linear

```swift title="Declaration"
case linear = 1
```

Exposure-only tone mapping that saturates linear radiance to `0...1`.

### reinhard

```swift title="Declaration"
case reinhard = 2
```

The Reinhard operator, `color / (1 + color)`, after exposure.

### cineon

```swift title="Declaration"
case cineon = 3
```

The Hejl and Burgess-Dawson filmic operator.

### acesFilmic

```swift title="Declaration"
case acesFilmic = 4
```

The ACES Filmic fit with the Three.js exposure scale.

### custom

```swift title="Declaration"
case custom = 5
```

Custom operator identity; returns exposed color unchanged.

### agx

```swift title="Declaration"
case agx = 6
```

The AgX display transform with the Three.js look.

### neutral

```swift title="Declaration"
case neutral = 7
```

The Khronos PBR Neutral operator.

Defined in `Sources/ThreeRenderMetal/Shaders/ToneMapping.swift` and module `ThreeRenderMetal`.

