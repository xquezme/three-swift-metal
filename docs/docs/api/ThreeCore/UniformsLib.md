---
title: "UniformsLib"
sidebar_label: "UniformsLib"
description: "Shared uniform definitions used by Three.js built-in shader programs."
---

```swift title="Declaration"
public enum UniformsLib
```

Shared uniform definitions used by Three.js built-in shader programs.

The values mirror the GLSL uniform library names. ThreeSwift's Metal shader
pipeline packs the same data into typed uniform structs, and these groups are
available for custom material translation and tooling.

```js
const uniforms = THREE.UniformsUtils.clone( THREE.UniformsLib.common );
```

```swift
let uniforms = UniformsUtils.cloneUniforms(UniformsLib.common)
```

## Properties

### common

```swift title="Declaration"
public static let common: [String: Uniform] = [
    "diffuse": Uniform(Color(0xffffff)),
    "opacity": Uniform(CGFloat(1)),
    "map": Uniform(NSNull()),
    "mapTransform": Uniform(Matrix3()),
    "alphaMap": Uniform(NSNull()),
    "alphaMapTransform": Uniform(Matrix3()),
    "alphaTest": Uniform(CGFloat(0)),
]
```

### specularmap

```swift title="Declaration"
public static let specularmap: [String: Uniform] = [
    "specularMap": Uniform(NSNull()),
    "specularMapTransform": Uniform(Matrix3()),
]
```

### envmap

```swift title="Declaration"
public static let envmap: [String: Uniform] = [
    "envMap": Uniform(NSNull()),
    "envMapRotation": Uniform(Matrix3()),
    "reflectivity": Uniform(CGFloat(1)),
    "ior": Uniform(CGFloat(1.5)),
    "refractionRatio": Uniform(CGFloat(0.98)),
    "dfgLUT": Uniform(NSNull()),
]
```

### aomap

```swift title="Declaration"
public static let aomap: [String: Uniform] = [
    "aoMap": Uniform(NSNull()),
    "aoMapIntensity": Uniform(CGFloat(1)),
    "aoMapTransform": Uniform(Matrix3()),
]
```

### lightmap

```swift title="Declaration"
public static let lightmap: [String: Uniform] = [
    "lightMap": Uniform(NSNull()),
    "lightMapIntensity": Uniform(CGFloat(1)),
    "lightMapTransform": Uniform(Matrix3()),
]
```

### bumpmap

```swift title="Declaration"
public static let bumpmap: [String: Uniform] = [
    "bumpMap": Uniform(NSNull()),
    "bumpMapTransform": Uniform(Matrix3()),
    "bumpScale": Uniform(CGFloat(1)),
]
```

### normalmap

```swift title="Declaration"
public static let normalmap: [String: Uniform] = [
    "normalMap": Uniform(NSNull()),
    "normalMapTransform": Uniform(Matrix3()),
    "normalScale": Uniform(Vector2(1, 1)),
]
```

### displacementmap

```swift title="Declaration"
public static let displacementmap: [String: Uniform] = [
    "displacementMap": Uniform(NSNull()),
    "displacementMapTransform": Uniform(Matrix3()),
    "displacementScale": Uniform(CGFloat(1)),
    "displacementBias": Uniform(CGFloat(0)),
]
```

### roughnessmap

```swift title="Declaration"
public static let roughnessmap: [String: Uniform] = [
    "roughnessMap": Uniform(NSNull()),
    "roughnessMapTransform": Uniform(Matrix3()),
]
```

### metalnessmap

```swift title="Declaration"
public static let metalnessmap: [String: Uniform] = [
    "metalnessMap": Uniform(NSNull()),
    "metalnessMapTransform": Uniform(Matrix3()),
]
```

### emissivemap

```swift title="Declaration"
public static let emissivemap: [String: Uniform] = [
    "emissiveMap": Uniform(NSNull()),
    "emissiveMapIntensity": Uniform(CGFloat(1)),
    "emissiveMapTransform": Uniform(Matrix3()),
]
```

### gradientmap

```swift title="Declaration"
public static let gradientmap: [String: Uniform] = [
    "gradientMap": Uniform(NSNull())
]
```

### fog

```swift title="Declaration"
public static let fog: [String: Uniform] = [
    "fogDensity": Uniform(CGFloat(0.00025)),
    "fogNear": Uniform(CGFloat(1)),
    "fogFar": Uniform(CGFloat(2000)),
    "fogColor": Uniform(Color(0xffffff)),
]
```

### lights

```swift title="Declaration"
public static let lights: [String: Uniform] = [
    "ambientLightColor": Uniform([Color]()),
    "directionalLights": Uniform([Any]()),
    "directionalLightShadows": Uniform([Any]()),
    "pointLights": Uniform([Any]()),
    "pointLightShadows": Uniform([Any]()),
    "spotLights": Uniform([Any]()),
    "spotLightShadows": Uniform([Any]()),
    "hemisphereLights": Uniform([Any]()),
    "lightProbe": Uniform([Any]()),
]
```

Defined in `Sources/ThreeCore/Uniforms/UniformsLib.swift` and module `ThreeCore`.

