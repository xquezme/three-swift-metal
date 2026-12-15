---
title: "ShadowMapViewer"
sidebar_label: "ShadowMapViewer"
description: "Displays a shadow map as a screen-space HUD panel."
---

```swift title="Declaration"
public final class ShadowMapViewer
```

Displays a shadow map as a screen-space HUD panel.

```js
const viewer = new ShadowMapViewer( light );
viewer.update();
```

```swift
let viewer = ShadowMapViewer(light: light)
viewer.update(viewportWidth: 1024, viewportHeight: 768)
```

## Initializers

### init

```swift title="Declaration"
public init(light: Light, viewportWidth: CGFloat = 1024, viewportHeight: CGFloat = 768)
```

## Properties

### light

```swift title="Declaration"
public let light: Light
```

### enabled

```swift title="Declaration"
public var enabled = true
```

### size

```swift title="Declaration"
public var size = CGSize(width: 256, height: 256)
```

### position

```swift title="Declaration"
public var position = CGPoint(x: 10, y: 10)
```

### scene

```swift title="Declaration"
public let scene = Scene()
```

### camera

```swift title="Declaration"
public let camera: OrthographicCamera
```

### mesh

```swift title="Declaration"
public let mesh: Mesh
```

### material

```swift title="Declaration"
public let material: ShaderMaterial
```

### viewportWidth

```swift title="Declaration"
public var viewportWidth: CGFloat
```

### viewportHeight

```swift title="Declaration"
public var viewportHeight: CGFloat
```

## Methods

### setSize

```swift title="Declaration"
public func setSize(width: CGFloat, height: CGFloat)
```

### setPosition

```swift title="Declaration"
public func setPosition(x: CGFloat, y: CGFloat)
```

### update

```swift title="Declaration"
public func update()
```

### updateForWindowResize

```swift title="Declaration"
public func updateForWindowResize(width: CGFloat, height: CGFloat)
```

### render

```swift title="Declaration"
public func render(_ renderer: MetalRenderer)
```

## Type Aliases

### Size

```swift title="Declaration"
public typealias Size = CGSize
```

The viewer panel size in points.

### Position

```swift title="Declaration"
public typealias Position = CGPoint
```

The viewer panel origin in points.

Defined in `Sources/ThreeHelpers/Lights/ShadowMapViewer.swift` and module `ThreeHelpers`.

