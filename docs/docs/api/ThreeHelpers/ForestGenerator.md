---
title: "ForestGenerator"
sidebar_label: "ForestGenerator"
description: "A procedural forest generator that instances tree canopies over a terrain."
---

```swift title="Declaration"
public final class ForestGenerator
```

A procedural forest generator that instances tree canopies over a terrain.

```js
const forest = new ForestGenerator( { count: 5000 } ).build( terrain );
```

```swift
let forest = ForestGenerator(count: 5000).build(terrain: terrain)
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

##### count

```swift title="Declaration"
public var count: Int = 500000
```

##### detail

```swift title="Declaration"
public var detail: Int = 0
```

##### radius

```swift title="Declaration"
public var radius: CGFloat = 1.3
```

##### height

```swift title="Declaration"
public var height: CGFloat = 4
```

##### distortion

```swift title="Declaration"
public var distortion: CGFloat = 0.5
```

##### sink

```swift title="Declaration"
public var sink: CGFloat = 0.4
```

##### altitudeMin

```swift title="Declaration"
public var altitudeMin: CGFloat = 0.12
```

##### altitudeMax

```swift title="Declaration"
public var altitudeMax: CGFloat = 0.46
```

##### minSlope

```swift title="Declaration"
public var minSlope: CGFloat = 0.55
```

##### densityFrequency

```swift title="Declaration"
public var densityFrequency: CGFloat = 0.012
```

##### minScale

```swift title="Declaration"
public var minScale: CGFloat = 0.7
```

##### maxScale

```swift title="Declaration"
public var maxScale: CGFloat = 1.8
```

##### from

```swift title="Declaration"
public var from: CGFloat = 300
```

##### to

```swift title="Declaration"
public var to: CGFloat = 620
```

##### castShadow

```swift title="Declaration"
public var castShadow: Bool = false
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

### from

```swift title="Declaration"
public var from: CGFloat
```

### to

```swift title="Declaration"
public var to: CGFloat
```

### material

```swift title="Declaration"
public var material: Material
```

### mesh

```swift title="Declaration"
public var mesh: InstancedMesh?
```

### group

```swift title="Declaration"
public var group: Group?
```

## Methods

### setSeed

```swift title="Declaration"
@discardableResult public func setSeed(_ value: CGFloat) -> ForestGenerator
```

### setCount

```swift title="Declaration"
@discardableResult public func setCount(_ value: Int) -> ForestGenerator
```

### setDetail

```swift title="Declaration"
@discardableResult public func setDetail(_ value: Int) -> ForestGenerator
```

### setRadius

```swift title="Declaration"
@discardableResult public func setRadius(_ value: CGFloat) -> ForestGenerator
```

### setHeight

```swift title="Declaration"
@discardableResult public func setHeight(_ value: CGFloat) -> ForestGenerator
```

### setDistortion

```swift title="Declaration"
@discardableResult public func setDistortion(_ value: CGFloat) -> ForestGenerator
```

### setSink

```swift title="Declaration"
@discardableResult public func setSink(_ value: CGFloat) -> ForestGenerator
```

### setAltitudeMin

```swift title="Declaration"
@discardableResult public func setAltitudeMin(_ value: CGFloat) -> ForestGenerator
```

### setAltitudeMax

```swift title="Declaration"
@discardableResult public func setAltitudeMax(_ value: CGFloat) -> ForestGenerator
```

### setMinSlope

```swift title="Declaration"
@discardableResult public func setMinSlope(_ value: CGFloat) -> ForestGenerator
```

### setDensityFrequency

```swift title="Declaration"
@discardableResult public func setDensityFrequency(_ value: CGFloat) -> ForestGenerator
```

### setMinScale

```swift title="Declaration"
@discardableResult public func setMinScale(_ value: CGFloat) -> ForestGenerator
```

### setMaxScale

```swift title="Declaration"
@discardableResult public func setMaxScale(_ value: CGFloat) -> ForestGenerator
```

### setFrom

```swift title="Declaration"
@discardableResult public func setFrom(_ value: CGFloat) -> ForestGenerator
```

### setTo

```swift title="Declaration"
@discardableResult public func setTo(_ value: CGFloat) -> ForestGenerator
```

### setCastShadow

```swift title="Declaration"
@discardableResult public func setCastShadow(_ value: Bool) -> ForestGenerator
```

### build

```swift title="Declaration"
public func build(terrain: TerrainGenerator) -> Group
```

Rebuilds the forest on the given terrain and returns its group.

### setCameraPosition

```swift title="Declaration"
public func setCameraPosition(_ position: Vector3)
```

Updates the camera position used for distance-aware foliage shading.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases the generated instance mesh and geometry.

Defined in `Sources/ThreeHelpers/Generators/ForestGenerator.swift` and module `ThreeHelpers`.

