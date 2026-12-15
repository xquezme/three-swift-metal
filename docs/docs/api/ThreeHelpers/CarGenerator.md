---
title: "CarGenerator"
sidebar_label: "CarGenerator"
description: "Generates instanced city cars bucketed by body type."
---

```swift title="Declaration"
public final class CarGenerator
```

Generates instanced city cars bucketed by body type.

```js
const cars = new CarGenerator().build( cars );
```

```swift
let cars = CarGenerator().build(cars)
```

## Nested Types

### Car

```swift title="Declaration"
public struct Car: Sendable
```

A car placement and paint color.

#### Properties

##### color

```swift title="Declaration"
public var color: Color
```

##### matrix

```swift title="Declaration"
public var matrix: Matrix4
```

## Initializers

### init

```swift title="Declaration"
public init(parameters: [String: Any] = [:])
```

## Properties

### defaults

```swift title="Declaration"
public static let defaults: [String: Any] = [:]
```

### taxiColor

```swift title="Declaration"
public static let taxiColor: Int = 0xF5C518
```

### parameters

```swift title="Declaration"
public var parameters: [String: Any] = [:]
```

### geometries

```swift title="Declaration"
public var geometries: [String: BufferGeometry] = [:]
```

### materials

```swift title="Declaration"
public var materials: [String: Material] = [:]
```

### mesh

```swift title="Declaration"
public var mesh: Group?
```

## Methods

### build

```swift title="Declaration"
public func build(_ cars: [Car]) -> Group
```

Builds or updates one instanced mesh per car body type.

### dispose

```swift title="Declaration"
public func dispose()
```

Releases generated geometry, materials, and meshes.

Defined in `Sources/ThreeHelpers/Generators/CarGenerator.swift` and module `ThreeHelpers`.

