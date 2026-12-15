---
title: "Water2Mesh"
sidebar_label: "Water2Mesh"
description: "A node-style dual-flow water mesh with two animated normal maps."
---

```swift title="Declaration"
public final class Water2Mesh: Mesh
```

A node-style dual-flow water mesh with two animated normal maps.

```js
const water = new WaterMesh( geometry, { normalMap0, normalMap1, flowSpeed: 0.03 } );
scene.add( water );
```

```swift
let water = Water2Mesh(geometry: PlaneGeometry(10, 10), options: .init(flowSpeed: 0.03))
scene.add(water)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Configuration options for the dual-flow water mesh.

#### Properties

##### normalMap0

```swift title="Declaration"
public var normalMap0: Texture?
```

##### normalMap1

```swift title="Declaration"
public var normalMap1: Texture?
```

##### flowMap

```swift title="Declaration"
public var flowMap: Texture?
```

##### color

```swift title="Declaration"
public var color: Color
```

##### flowDirection

```swift title="Declaration"
public var flowDirection: Vector2
```

##### flowSpeed

```swift title="Declaration"
public var flowSpeed: CGFloat
```

##### reflectivity

```swift title="Declaration"
public var reflectivity: CGFloat
```

##### scale

```swift title="Declaration"
public var scale: CGFloat
```

## Initializers

### init

```swift title="Declaration"
public init(geometry: BufferGeometry, options: Options = Options())
```

### init (2)

```swift title="Declaration"
public required init()
```

## Properties

### isWater

```swift title="Declaration"
public let isWater: Bool = true
```

Whether this object is a water mesh.

### normalMap0

```swift title="Declaration"
public var normalMap0: Texture
```

The first normal map.

### normalMap1

```swift title="Declaration"
public var normalMap1: Texture
```

The second normal map.

### flowMap

```swift title="Declaration"
public var flowMap: Texture?
```

The optional flow map.

### flowSpeed

```swift title="Declaration"
public var flowSpeed: CGFloat
```

The flow speed.

### color

```swift title="Declaration"
public var color: Color
```

The water color.

### flowDirection

```swift title="Declaration"
public var flowDirection: Vector2
```

The flow direction.

### reflectivity

```swift title="Declaration"
public var reflectivity: CGFloat
```

The reflection mixing factor.

### normalScale

```swift title="Declaration"
public var normalScale: CGFloat
```

The normal map scale.

### defaultVertexShader

```swift title="Declaration"
public static let defaultVertexShader = """
    varying vec2 vUv;
```

### defaultFragmentShader

```swift title="Declaration"
public static let defaultFragmentShader = """
    uniform vec3 color;
```

Defined in `Sources/ThreeObjects/Lights/Water2Mesh.swift` and module `ThreeObjects`.

