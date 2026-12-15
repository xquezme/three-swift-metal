---
title: "CSM"
sidebar_label: "CSM"
description: "Cascaded Shadow Maps helper for directional lights."
---

```swift title="Declaration"
public final class CSM
```

Cascaded Shadow Maps helper for directional lights.

```js
const csm = new CSM( { camera, parent, cascades: 3 } );
csm.update();
```

```swift
let csm = CSM(parameters: CSM.Options(camera: camera, parent: scene))
csm.update()
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options
```

Construction parameters for cascaded shadow maps.

#### Initializers

##### init

```swift title="Declaration"
public init(camera: Camera, parent: Object3D)
```

#### Properties

##### camera

```swift title="Declaration"
public var camera: Camera
```

##### parent

```swift title="Declaration"
public var parent: Object3D
```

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
public var shadowMapSize: Int = 2048
```

##### shadowBias

```swift title="Declaration"
public var shadowBias: CGFloat = 0.000001
```

##### lightDirection

```swift title="Declaration"
public var lightDirection = Vector3(0.57735027, -0.57735027, 0.57735027)
```

##### lightIntensity

```swift title="Declaration"
public var lightIntensity: CGFloat = 3
```

##### lightNear

```swift title="Declaration"
public var lightNear: CGFloat = 1
```

##### lightFar

```swift title="Declaration"
public var lightFar: CGFloat = 2000
```

##### lightMargin

```swift title="Declaration"
public var lightMargin: CGFloat = 200
```

##### customSplitsCallback

```swift title="Declaration"
public var customSplitsCallback: ((Int, CGFloat, CGFloat, inout [CGFloat]) -> Void)?
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: Options)
```

### init (2)

```swift title="Declaration"
public convenience init(camera: Camera, parent: Object3D, cascades: Int = 3)
```

## Properties

### camera

```swift title="Declaration"
public let camera: Camera
```

### parent

```swift title="Declaration"
public let parent: Object3D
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

### shadowMapSize

```swift title="Declaration"
public let shadowMapSize: Int
```

### shadowBias

```swift title="Declaration"
public let shadowBias: CGFloat
```

### lightDirection

```swift title="Declaration"
public var lightDirection: Vector3
```

### lightIntensity

```swift title="Declaration"
public let lightIntensity: CGFloat
```

### lightNear

```swift title="Declaration"
public let lightNear: CGFloat
```

### lightFar

```swift title="Declaration"
public let lightFar: CGFloat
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

### mainFrustum

```swift title="Declaration"
public let mainFrustum = CSMFrustum(data: .init(webGL: true))
```

### frustums

```swift title="Declaration"
public var frustums: [CSMFrustum] = []
```

### breaks

```swift title="Declaration"
public var breaks: [CGFloat] = []
```

### lights

```swift title="Declaration"
public var lights: [DirectionalLight] = []
```

### materials

```swift title="Declaration"
public var materials: [Material] = []
```

### shaders

```swift title="Declaration"
public var shaders: [ObjectIdentifier: Any] = [:]
```

## Methods

### update

```swift title="Declaration"
public func update()
```

Updates the split breaks and shadow camera frustums from the current camera.

### updateFrustums

```swift title="Declaration"
public func updateFrustums()
```

Rebuilds cascade shadow frustums and light transforms.

### setupMaterial

```swift title="Declaration"
public func setupMaterial(_ material: Material)
```

Registers a material for cascade shadow shader support.

### remove

```swift title="Declaration"
public func remove()
```

Removes generated lights and targets from the parent.

### dispose

```swift title="Declaration"
public func dispose()
```

Disposes generated lights and material references.

Defined in `Sources/ThreeHelpers/Lights/CSM.swift` and module `ThreeHelpers`.

