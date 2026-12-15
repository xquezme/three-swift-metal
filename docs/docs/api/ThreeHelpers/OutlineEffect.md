---
title: "OutlineEffect"
sidebar_label: "OutlineEffect"
description: "Renders a scene with optional outline overdraw."
---

```swift title="Declaration"
public final class OutlineEffect
```

Renders a scene with optional outline overdraw.

```js
const effect = new OutlineEffect( renderer, { defaultThickness: 0.003 } );
effect.render( scene, camera );
```

```swift
let effect = OutlineEffect(renderer: renderer)
effect.render(scene: scene, camera: camera)
```

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable
```

Outline rendering parameters.

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### defaultThickness

```swift title="Declaration"
public var defaultThickness: CGFloat = 0.003
```

##### defaultColor

```swift title="Declaration"
public var defaultColor: Color = Color(0, 0, 0)
```

##### defaultAlpha

```swift title="Declaration"
public var defaultAlpha: CGFloat = 1
```

##### defaultKeepAlive

```swift title="Declaration"
public var defaultKeepAlive: Bool = false
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer, parameters: Parameters = Parameters())
```

## Properties

### renderer

```swift title="Declaration"
public let renderer: MetalRenderer
```

### enabled

```swift title="Declaration"
public var enabled = true
```

### autoClear

```swift title="Declaration"
public var autoClear = true
```

### parameters

```swift title="Declaration"
public var parameters: Parameters
```

## Methods

### render

```swift title="Declaration"
public func render(scene: Scene, camera: Camera)
```

Renders the scene, with an outline overdraw pass when enabled.

### renderOutline

```swift title="Declaration"
public func renderOutline(scene: Scene, camera: Camera)
```

Renders the outline overdraw path.

### setSize

```swift title="Declaration"
public func setSize(_ width: Int, _ height: Int)
```

Resizes the renderer canvas.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases internal outline state.

Defined in `Sources/ThreeHelpers/Effects/OutlineEffect.swift` and module `ThreeHelpers`.

