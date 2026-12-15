---
title: "SidewalkGenerator"
sidebar_label: "SidewalkGenerator"
description: "Generates instanced sidewalk slabs and curb rings from extruded rounded rectangles."
---

```swift title="Declaration"
public final class SidewalkGenerator
```

Generates instanced sidewalk slabs and curb rings from extruded rounded rectangles.

```js
const sidewalks = new SidewalkGenerator( { width: 90, depth: 60 } );
const mesh = sidewalks.build( placements );
```

```swift
let sidewalks = SidewalkGenerator(parameters: ["width": CGFloat(90), "depth": CGFloat(60)])
let mesh = sidewalks.build(placements)
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: [String: Any] = [:])
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults: [String: CGFloat] = [
    "width": 90, "depth": 60, "height": 0.5, "radius": 5, "curbWidth": 0.13, "curbLip": 0.01,
]
```

Default sidewalk dimensions.

### parameters

```swift title="Declaration"
public var parameters: [String: Any]
```

The active parameters.

### material

```swift title="Declaration"
public var material: Material?
```

The slab material.

### curbMaterial

```swift title="Declaration"
public var curbMaterial: Material?
```

The curb material.

### mesh

```swift title="Declaration"
public var mesh: Group?
```

The group containing slab and curb instanced meshes.

## Methods

### build

```swift title="Declaration"
public func build(_ placements: [Matrix4]) -> Group
```

Builds or updates sidewalk and curb instances.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases generated meshes and materials.

Defined in `Sources/ThreeHelpers/Generators/CityGenerators.swift` and module `ThreeHelpers`.

