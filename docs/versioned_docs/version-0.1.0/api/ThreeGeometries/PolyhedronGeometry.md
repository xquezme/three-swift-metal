---
title: "PolyhedronGeometry"
sidebar_label: "PolyhedronGeometry"
description: "A polyhedron geometry built from a flat vertex array and index array,"
---

```swift title="Declaration"
open class PolyhedronGeometry: BufferGeometry
```

A polyhedron geometry built from a flat vertex array and index array,
projected onto a sphere and subdivided to the requested detail level.

## Nested Types

### Parameters

```swift title="Declaration"
public struct Parameters: Sendable, Equatable
```

The constructor parameters used to generate the geometry.

#### Initializers

##### init

```swift title="Declaration"
public init(
    vertices: [Float] = [],
    indices: [Int] = [],
    radius: Float = 1,
    detail: Int = 0
)
```

#### Properties

##### vertices

```swift title="Declaration"
public var vertices: [Float]
```

##### indices

```swift title="Declaration"
public var indices: [Int]
```

##### radius

```swift title="Declaration"
public var radius: Float
```

##### detail

```swift title="Declaration"
public var detail: Int
```

## Initializers

### init

```swift title="Declaration"
public init(
    _ vertices: [Float] = [],
    _ indices: [Int] = [],
    _ radius: Float = 1,
    _ detail: Int = 0
)
```

## Properties

### parameters

```swift title="Declaration"
public var parameters: Parameters
```

The constructor parameters used to generate the geometry.

## Methods

### copy

```swift title="Declaration"
public override func copy(_ source: BufferGeometry) -> Self
```

### clone

```swift title="Declaration"
public override func clone() -> PolyhedronGeometry
```

Defined in `Sources/ThreeGeometries/PolyhedronGeometry.swift` and module `ThreeGeometries`.

