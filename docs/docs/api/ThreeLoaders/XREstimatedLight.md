---
title: "XREstimatedLight"
sidebar_label: "XREstimatedLight"
description: "Environmental lighting estimated from an XR session."
---

```swift title="Declaration"
public final class XREstimatedLight: Group
```

Environmental lighting estimated from an XR session.

```js
const light = new XREstimatedLight( renderer );
scene.add( light );
```

```swift
let light = XREstimatedLight()
scene.add(light)
```

## Initializers

### init

```swift title="Declaration"
public init(renderer: MetalRenderer? = nil, environmentEstimation: Bool = true)
```

Creates an estimated light group.

- Parameters:
  - renderer: An optional renderer for API compatibility.
  - environmentEstimation: Whether environment textures are requested. Defaults to `true`.

### init (2)

```swift title="Declaration"
public required convenience init()
```

Creates an estimated light group with defaults.

## Properties

### lightProbe

```swift title="Declaration"
public var lightProbe: LightProbe?
```

The light probe representing spherical harmonics.

### directionalLight

```swift title="Declaration"
public var directionalLight: DirectionalLight?
```

The primary directional light.

### environment

```swift title="Declaration"
public var environment: Texture?
```

The optional estimated reflection environment.

### estimationStarted

```swift title="Declaration"
public private(set) var estimationStarted = false
```

Whether the light estimate has started updating.

### environmentEstimation

```swift title="Declaration"
public let environmentEstimation: Bool
```

Whether environment estimation was requested.

## Methods

### updateEstimate

```swift title="Declaration"
public func updateEstimate(
    sphericalHarmonics: [CGFloat],
    primaryLightIntensity: Vector3,
    primaryLightDirection: Vector3,
) -> Bool
```

Applies spherical harmonics and primary light values from an XR light estimate.

- Parameters:
  - sphericalHarmonics: Twenty-seven spherical harmonic coefficients in RGB order.
  - primaryLightIntensity: The estimated primary light color and intensity.
  - primaryLightDirection: The estimated primary light direction.
- Returns: Whether the estimate was applied to an active light probe and light.

### endEstimation

```swift title="Declaration"
public func endEstimation()
```

Ends an active lighting estimation sequence and dispatches `estimationend`.

### dispose

```swift title="Declaration"
public override func dispose()
```

Stops estimation and releases the light probe and directional light.

Defined in `Sources/ThreeLoaders/XR/XREstimatedLight.swift` and module `ThreeLoaders`.

