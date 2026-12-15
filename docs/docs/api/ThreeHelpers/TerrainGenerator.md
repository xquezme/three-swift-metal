---
title: "TerrainGenerator"
sidebar_label: "TerrainGenerator"
description: "A procedural fractal terrain generator with thermal erosion and height sampling."
---

```swift title="Declaration"
public final class TerrainGenerator
```

A procedural fractal terrain generator with thermal erosion and height sampling.

```js
const terrain = new TerrainGenerator().build();
scene.add( terrain );
```

```swift
let terrain = TerrainGenerator().build()
scene.add(terrain)
```

## Nested Types

### Options

```swift title="Declaration"
public struct Options: Sendable
```

Generator defaults matching the Three.js parameter set.

#### Initializers

##### init

```swift title="Declaration"
public init()
```

#### Properties

##### seed

```swift title="Declaration"
public var seed: CGFloat = 1
```

##### size

```swift title="Declaration"
public var size: CGFloat = 200
```

##### segments

```swift title="Declaration"
public var segments: Int = 192
```

##### heightScale

```swift title="Declaration"
public var heightScale: CGFloat = 65
```

##### frequency

```swift title="Declaration"
public var frequency: CGFloat = 0.01
```

##### octaves

```swift title="Declaration"
public var octaves: Int = 5
```

##### lacunarity

```swift title="Declaration"
public var lacunarity: CGFloat = 1.97
```

##### gain

```swift title="Declaration"
public var gain: CGFloat = 0.5
```

##### erosion

```swift title="Declaration"
public var erosion: CGFloat = 0.7
```

##### warp

```swift title="Declaration"
public var warp: CGFloat = 0.35
```

##### valleyBias

```swift title="Declaration"
public var valleyBias: CGFloat = 1.2
```

##### seaLevel

```swift title="Declaration"
public var seaLevel: CGFloat = 0.15
```

##### talus

```swift title="Declaration"
public var talus: CGFloat = 1
```

##### talusPasses

```swift title="Declaration"
public var talusPasses: Int = 12
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: Options = Options())
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults = Options()
```

### parameters

```swift title="Declaration"
public var parameters = Options()
```

### minHeight

```swift title="Declaration"
public var minHeight: CGFloat = 0
```

### maxHeight

```swift title="Declaration"
public var maxHeight: CGFloat = 1
```

### material

```swift title="Declaration"
public var material: Material
```

### geometry

```swift title="Declaration"
public var geometry: BufferGeometry?
```

### group

```swift title="Declaration"
public var group: Group?
```

### heights

```swift title="Declaration"
public var heights: [CGFloat] = []
```

### gridSize

```swift title="Declaration"
public var gridSize: Int = 0
```

### minY

```swift title="Declaration"
public var minY: CGFloat = 0
```

### maxY

```swift title="Declaration"
public var maxY: CGFloat = 0
```

## Methods

### setSeed

```swift title="Declaration"
@discardableResult public func setSeed(_ value: CGFloat) -> TerrainGenerator
```

### setSize

```swift title="Declaration"
@discardableResult public func setSize(_ value: CGFloat) -> TerrainGenerator
```

### setSegments

```swift title="Declaration"
@discardableResult public func setSegments(_ value: Int) -> TerrainGenerator
```

### setHeightScale

```swift title="Declaration"
@discardableResult public func setHeightScale(_ value: CGFloat) -> TerrainGenerator
```

### setFrequency

```swift title="Declaration"
@discardableResult public func setFrequency(_ value: CGFloat) -> TerrainGenerator
```

### setOctaves

```swift title="Declaration"
@discardableResult public func setOctaves(_ value: Int) -> TerrainGenerator
```

### setLacunarity

```swift title="Declaration"
@discardableResult public func setLacunarity(_ value: CGFloat) -> TerrainGenerator
```

### setGain

```swift title="Declaration"
@discardableResult public func setGain(_ value: CGFloat) -> TerrainGenerator
```

### setErosion

```swift title="Declaration"
@discardableResult public func setErosion(_ value: CGFloat) -> TerrainGenerator
```

### setWarp

```swift title="Declaration"
@discardableResult public func setWarp(_ value: CGFloat) -> TerrainGenerator
```

### setValleyBias

```swift title="Declaration"
@discardableResult public func setValleyBias(_ value: CGFloat) -> TerrainGenerator
```

### setSeaLevel

```swift title="Declaration"
@discardableResult public func setSeaLevel(_ value: CGFloat) -> TerrainGenerator
```

### setTalus

```swift title="Declaration"
@discardableResult public func setTalus(_ value: CGFloat) -> TerrainGenerator
```

### setTalusPasses

```swift title="Declaration"
@discardableResult public func setTalusPasses(_ value: Int) -> TerrainGenerator
```

### build

```swift title="Declaration"
public func build() -> Group
```

Builds the terrain mesh group and bakes the height grid.

### sampleHeight

```swift title="Declaration"
public func sampleHeight(_ x: CGFloat, _ z: CGFloat) -> CGFloat
```

Returns the bilinearly interpolated world-space height at a point.

### sampleSlope

```swift title="Declaration"
public func sampleSlope(_ x: CGFloat, _ z: CGFloat) -> CGFloat
```

Returns the surface flatness at a point; 1 is flat and approaches 0 on cliffs.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the baked geometry.

Defined in `Sources/ThreeHelpers/Generators/TerrainGenerator.swift` and module `ThreeHelpers`.

