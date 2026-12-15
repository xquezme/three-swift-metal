---
title: "NodeMaterialObserver"
sidebar_label: "NodeMaterialObserver"
description: "Monitors node material and render state for render object refreshes."
---

```swift title="Declaration"
public final class NodeMaterialObserver
```

Monitors node material and render state for render object refreshes.

```js
const observer = new NodeMaterialObserver( builder );
const hasNode = observer.containsNode( builder );
```

```swift
let observer = NodeMaterialObserver(builder: builder)
let hasNode = observer.containsNode(builder)
```

## Initializers

### init

```swift title="Declaration"
public init(builder: NodeBuilder)
```

Creates an observer for a node builder.

## Properties

### defaultRefreshUniforms

```swift title="Declaration"
public static let defaultRefreshUniforms: [String] = [
    "alphaMap", "alphaTest", "anisotropy", "anisotropyMap", "anisotropyRotation",
    "aoMap", "aoMapIntensity", "attenuationColor", "attenuationDistance", "bumpMap",
    "bumpScale", "clearcoat", "clearcoatMap", "clearcoatNormalMap", "clearcoatNormalScale",
    "clearcoatRoughness", "clearcoatRoughnessMap", "color", "dashOffset", "dashSize",
    "diffuseRoughness", "diffuseRoughnessMap", "dispersion", "displacementBias",
    "displacementMap", "displacementScale", "emissive", "emissiveIntensity", "emissiveMap",
    "envMap", "envMapIntensity", "envMapRotation", "gapSize", "gradientMap", "ior",
    "iridescence", "iridescenceIOR", "iridescenceMap", "iridescenceThicknessMap",
    "iridescenceThicknessMaximum", "iridescenceThicknessMinimum", "lightMap",
    "lightMapIntensity", "linewidth", "map", "matcap", "metalness", "metalnessMap",
    "normalMap", "normalScale", "opacity", "reflectivity", "refractionRatio",
    "retroreflectivity", "rotation", "roughness", "roughnessMap", "scale", "sheen",
    "sheenColor", "sheenColorMap", "sheenRoughness", "sheenRoughnessMap", "shininess",
    "size", "specular", "specularColor", "specularColorMap", "specularIntensity",
    "specularIntensityMap", "specularMap", "steps", "thickness", "thicknessMap",
    "transmission", "transmissionMap", "wireframe",
]
```

Material properties whose changes refresh render object uniforms.

### hasNode

```swift title="Declaration"
public let hasNode: Bool
```

Whether the material uses node properties or the context supplies node data.

### hasAnimation

```swift title="Declaration"
public let hasAnimation: Bool
```

Whether the render object is animated.

### refreshUniforms

```swift title="Declaration"
public var refreshUniforms: [String]
```

Material properties whose changes refresh render object uniforms.

### renderId

```swift title="Declaration"
public var renderId: Int = 0
```

The current render identifier.

## Methods

### containsNode

```swift title="Declaration"
public func containsNode(_ builder: NodeBuilder) -> Bool
```

Returns whether the given builder material or context uses node properties.

### containsNode (2)

```swift title="Declaration"
public static func containsNode(_ builder: NodeBuilder) -> Bool
```

Returns whether the given builder material or context uses node properties.

The check inspects node material properties, including read-only properties that
`NodeMaterialInstance` delegates to its node material, and builder context overrides.

Defined in `Sources/ThreeNodes/Materials/NodeMaterialObserver.swift` and module `ThreeNodes`.

