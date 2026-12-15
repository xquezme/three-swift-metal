---
title: "SunLightShadow"
sidebar_label: "SunLightShadow"
description: "Two-cascade shadow configuration with an atlas layout for SunLight."
---

```swift title="Declaration"
public final class SunLightShadow: DirectionalLightShadow
```

Two-cascade shadow configuration with an atlas layout for `SunLight`.

```js
const shadow = new SunLightShadow();
shadow.updateMatrices( light, viewCamera );
```

```swift
let shadow = SunLightShadow()
shadow.updateMatrices(light: sun, viewCamera: camera)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### isSunLightShadow

```swift title="Declaration"
public let isSunLightShadow = true
```

### cascadeCount

```swift title="Declaration"
public static let cascadeCount = 2
```

### cascadeFade

```swift title="Declaration"
public static let cascadeFade: CGFloat = 0.1
```

### cameras

```swift title="Declaration"
public private(set) var cameras: [OrthographicCamera] = []
```

### matrices

```swift title="Declaration"
public private(set) var matrices: [Matrix4] = []
```

### frustums

```swift title="Declaration"
public private(set) var frustums: [Frustum] = []
```

### cascadeSplits

```swift title="Declaration"
public private(set) var cascadeSplits: [CGFloat] = [0, 0, 0]
```

### cascadeData

```swift title="Declaration"
public private(set) var cascadeData: [Vector4] = []
```

### viewports

```swift title="Declaration"
public private(set) var viewports: [Vector4] = []
```

## Methods

### getCamera

```swift title="Declaration"
public override func getCamera(_ viewportIndex: Int = 0) -> Camera
```

### getMatrix

```swift title="Declaration"
public func getMatrix(_ cascadeIndex: Int = 0) -> Matrix4
```

### getFrustum

```swift title="Declaration"
public func getFrustum(_ cascadeIndex: Int = 0) -> Frustum
```

### getViewportCount

```swift title="Declaration"
public override func getViewportCount() -> Int
```

### getFrameExtents

```swift title="Declaration"
public override func getFrameExtents() -> Vector2
```

### getViewport

```swift title="Declaration"
public override func getViewport(_ viewportIndex: Int) -> Vector4?
```

### updateMatrices

```swift title="Declaration"
public override func updateMatrices(_ light: Light)
```

### updateMatrices (2)

```swift title="Declaration"
public func updateMatrices(light: SunLight, viewCamera: Camera)
```

Fits both cascade cameras to the view frustum and updates atlas viewports.

Defined in `Sources/ThreeObjects/Lights/SunLightShadow.swift` and module `ThreeObjects`.

