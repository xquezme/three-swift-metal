---
title: "SkyMesh"
sidebar_label: "SkyMesh"
description: "A node-style sky dome backed by the Sky shader and cloud uniforms."
---

```swift title="Declaration"
public final class SkyMesh: Mesh
```

A node-style sky dome backed by the `Sky` shader and cloud uniforms.

```js
const sky = new SkyMesh();
scene.add( sky );
```

```swift
let sky = SkyMesh()
scene.add(sky)
```

## Initializers

### init

```swift title="Declaration"
public required init()
```

## Properties

### isSky

```swift title="Declaration"
public let isSky: Bool = true
```

Whether this object is a sky dome.

### isSkyMesh

```swift title="Declaration"
public let isSkyMesh: Bool = true
```

Whether this object is the node-style sky mesh.

### turbidity

```swift title="Declaration"
public var turbidity: CGFloat
```

The atmospheric turbidity.

### rayleigh

```swift title="Declaration"
public var rayleigh: CGFloat
```

The Rayleigh scattering coefficient.

### mieCoefficient

```swift title="Declaration"
public var mieCoefficient: CGFloat
```

The Mie scattering coefficient.

### mieDirectionalG

```swift title="Declaration"
public var mieDirectionalG: CGFloat
```

The Mie directional scattering factor.

### sunPosition

```swift title="Declaration"
public var sunPosition: Vector3
```

The sun direction position.

### cloudScale

```swift title="Declaration"
public var cloudScale: CGFloat
```

The cloud noise scale.

### cloudSpeed

```swift title="Declaration"
public var cloudSpeed: CGFloat
```

The cloud animation speed.

### cloudCoverage

```swift title="Declaration"
public var cloudCoverage: CGFloat
```

The cloud coverage threshold.

### cloudDensity

```swift title="Declaration"
public var cloudDensity: CGFloat
```

The cloud density.

### cloudElevation

```swift title="Declaration"
public var cloudElevation: CGFloat
```

The cloud elevation level.

### showSunDisc

```swift title="Declaration"
public var showSunDisc: CGFloat
```

Whether the sun disc is visible.

Defined in `Sources/ThreeObjects/Lights/SkyMesh.swift` and module `ThreeObjects`.

