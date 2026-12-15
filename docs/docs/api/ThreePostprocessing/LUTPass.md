---
title: "LUTPass"
sidebar_label: "LUTPass"
description: "Applies color grading through a 3D lookup table."
---

```swift title="Declaration"
public final class LUTPass: ShaderPass
```

Applies color grading through a 3D lookup table.

```js
const lutPass = new LUTPass( { lut: lut.texture3D } );
composer.addPass( lutPass );
```

```swift
let lutPass = LUTPass(lut: lut.texture3D)
composer.addPass(lutPass)
```

## Initializers

### init

```swift title="Declaration"
public init(lut: Data3DTexture? = nil, intensity: CGFloat = 1)
```

### init (2)

```swift title="Declaration"
public override init(shader: ShaderPass.Shader, textureID: String = "tDiffuse")
```

### init (3)

```swift title="Declaration"
public required init()
```

## Properties

### lut

```swift title="Declaration"
public var lut: Data3DTexture?
```

### intensity

```swift title="Declaration"
public var intensity: CGFloat
```

Defined in `Sources/ThreePostprocessing/Passes/LUTPass.swift` and module `ThreePostprocessing`.

