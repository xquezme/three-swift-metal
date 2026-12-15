---
title: "SkyscraperGenerator"
sidebar_label: "SkyscraperGenerator"
description: "A procedural masonry skyscraper generator."
---

```swift title="Declaration"
public final class SkyscraperGenerator
```

A procedural masonry skyscraper generator.

```js
const tower = new SkyscraperGenerator( { seed: 35 } ).build();
```

```swift
let tower = SkyscraperGenerator(parameters: options).build()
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
public var seed: CGFloat = 35
```

##### totalHeight

```swift title="Declaration"
public var totalHeight: CGFloat = 140
```

##### floorHeight

```swift title="Declaration"
public var floorHeight: CGFloat = 4
```

##### bayWidth

```swift title="Declaration"
public var bayWidth: CGFloat = 2.6
```

##### stringCourseEvery

```swift title="Declaration"
public var stringCourseEvery: Int = 6
```

##### chamferWidth

```swift title="Declaration"
public var chamferWidth: CGFloat = 4
```

##### chamferCornerX

```swift title="Declaration"
public var chamferCornerX: CGFloat = 1
```

##### chamferCornerZ

```swift title="Declaration"
public var chamferCornerZ: CGFloat = 1
```

##### setbackDepth

```swift title="Declaration"
public var setbackDepth: CGFloat = 1.5
```

##### acChance

```swift title="Declaration"
public var acChance: CGFloat = 0.12
```

##### width

```swift title="Declaration"
public var width: CGFloat = 24
```

##### depth

```swift title="Declaration"
public var depth: CGFloat = 24
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: Options = Options(), material: Material? = nil)
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults = Options()
```

### parameters

```swift title="Declaration"
public var parameters: Options
```

### material

```swift title="Declaration"
public var material: Material?
```

### mesh

```swift title="Declaration"
public var mesh: Mesh?
```

## Methods

### setParameters

```swift title="Declaration"
public func setParameters(_ update: (inout Options) -> Void) -> SkyscraperGenerator
```

### build

```swift title="Declaration"
public func build() -> Mesh
```

Builds a tower mesh from the current parameters.

### rebuild

```swift title="Declaration"
public func rebuild() -> Mesh
```

Rebuilds the tower mesh.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases generated geometry and mesh resources.

Defined in `Sources/ThreeHelpers/Generators/SkyscraperGenerator.swift` and module `ThreeHelpers`.

