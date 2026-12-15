---
title: "HalftonePass"
sidebar_label: "HalftonePass"
description: "A post-processing pass that applies an RGB halftone effect."
---

```swift title="Declaration"
public final class HalftonePass: ShaderPass
```

A post-processing pass that applies an RGB halftone effect.

```js
const params = {
  shape: 1,
  radius: 4,
  rotateR: Math.PI / 12,
  rotateG: Math.PI / 12 * 2,
  rotateB: Math.PI / 12 * 3,
  scatter: 0,
  blending: 1,
  blendingMode: 1,
  greyscale: false,
  disable: false
};
const halftonePass = new HalftonePass( params );
composer.addPass( halftonePass );
```

```swift
let halftonePass = HalftonePass(params: .init(shape: 1, radius: 4))
composer.addPass(halftonePass)
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable
```

The constructor parameters accepted by `HalftonePass`.

#### Initializers

##### init

```swift title="Declaration"
public init(
    shape: Int = 1,
    radius: Float = 4,
    rotateR: Float = Float.pi / 12.0,
    rotateG: Float = Float.pi / 12.0 * 2.0,
    rotateB: Float = Float.pi / 12.0 * 3.0,
    scatter: Float = 0,
    width: Float = 1,
    height: Float = 1,
    blending: Float = 1,
    blendingMode: Int = 1,
    greyscale: Bool = false,
    disable: Bool = false
)
```

Creates parameters with Three.js defaults.

#### Properties

##### shape

```swift title="Declaration"
public var shape: Int
```

The dot shape code: dot `1`, ellipse `2`, line `3`, square `4`, or diamond `5`.

##### radius

```swift title="Declaration"
public var radius: Float
```

The dot radius in pixels.

##### rotateR

```swift title="Declaration"
public var rotateR: Float
```

The red channel pattern rotation in radians.

##### rotateG

```swift title="Declaration"
public var rotateG: Float
```

The green channel pattern rotation in radians.

##### rotateB

```swift title="Declaration"
public var rotateB: Float
```

The blue channel pattern rotation in radians.

##### scatter

```swift title="Declaration"
public var scatter: Float
```

The per-cell scatter amount.

##### width

```swift title="Declaration"
public var width: Float
```

The buffer width in pixels.

##### height

```swift title="Declaration"
public var height: Float
```

The buffer height in pixels.

##### blending

```swift title="Declaration"
public var blending: Float
```

The blend factor with the source colour.

##### blendingMode

```swift title="Declaration"
public var blendingMode: Int
```

The blending mode code: linear `1`, multiply `2`, add `3`, lighter `4`, or darker `5`.

##### greyscale

```swift title="Declaration"
public var greyscale: Bool
```

Whether to convert the result to grayscale.

##### disable

```swift title="Declaration"
public var disable: Bool
```

Whether to bypass the halftone effect.

## Initializers

### init

```swift title="Declaration"
public init(params: Parameters = Parameters())
```

Creates a halftone pass.

- Parameter params: The halftone parameters. Defaults to Three.js defaults.

## Methods

### setSize

```swift title="Declaration"
public override func setSize(width: Int, height: Int)
```

Sets the width and height uniforms from the buffer size.

- Parameters:
  - width: The effective width in pixels.
  - height: The effective height in pixels.

Defined in `Sources/ThreePostprocessing/HalftoneShader.swift` and module `ThreePostprocessing`.

