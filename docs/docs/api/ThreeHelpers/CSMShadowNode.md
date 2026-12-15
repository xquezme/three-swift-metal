---
title: "CSMShadowNode"
sidebar_label: "CSMShadowNode"
description: "Cascaded shadow map node data for directional lights."
---

```swift title="Declaration"
public final class CSMShadowNode
```

Cascaded shadow map node data for directional lights.

```js
const shadowNode = new CSMShadowNode( light, { cascades: 4 } );
```

```swift
let shadowNode = CSMShadowNode(light: light)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options
```

Construction options for the shadow node.

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### cascades

```swift title="Declaration"
public var cascades: Int = 3
```

##### maxFar

```swift title="Declaration"
public var maxFar: CGFloat = 100000
```

##### mode

```swift title="Declaration"
public var mode: String = "practical"
public var lightMargin: CGFloat = 200
```

##### customSplitsCallback

```swift title="Declaration"
public var customSplitsCallback: ((Int, CGFloat, CGFloat, inout [CGFloat]) -> Void)?
```

## Initializers

### init

```swift title="Declaration"
public init(light: DirectionalLight, data: Options = Options())
```

## Properties

### light

```swift title="Declaration"
public let light: DirectionalLight
```

### camera

```swift title="Declaration"
public var camera: PerspectiveCamera?
```

### cascades

```swift title="Declaration"
public let cascades: Int
```

### maxFar

```swift title="Declaration"
public let maxFar: CGFloat
```

### mode

```swift title="Declaration"
public let mode: String
```

### lightMargin

```swift title="Declaration"
public let lightMargin: CGFloat
```

### customSplitsCallback

```swift title="Declaration"
public let customSplitsCallback: ((Int, CGFloat, CGFloat, inout [CGFloat]) -> Void)?
```

### fade

```swift title="Declaration"
public var fade: Bool = false
```

### breaks

```swift title="Declaration"
public var breaks: [CGFloat] = []
```

### mainFrustum

```swift title="Declaration"
public var mainFrustum: CSMFrustum?
```

### frustums

```swift title="Declaration"
public var frustums: [CSMFrustum] = []
```

### lights

```swift title="Declaration"
public var lights: [DirectionalLight] = []
```

### cascadesVector

```swift title="Declaration"
public var cascadesVector: [Vector2] = []
```

## Methods

### setup

```swift title="Declaration"
public func setup(camera: PerspectiveCamera)
```

Initializes cascade lights, breaks, and frustums for the given camera.

### updateFrustums

```swift title="Declaration"
public func updateFrustums()
```

Recomputes cascade breaks, bounds, and light frustums.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases generated cascade lights and frustums.

Defined in `Sources/ThreeHelpers/Lights/CSMShadowNode.swift` and module `ThreeHelpers`.

